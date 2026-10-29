#!/usr/bin/env bash
# Regenerates research/evidence/gsc-input-pause-excerpts.txt.
# Guest = /tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf (aarch64, symbolized)
# PC    = $PLUTO/t6zm.exe (PE32 i386, stripped)
# No game, prefix or storage/t6 file is touched.
set -u
GUEST=${GUEST:-/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf}
PC=${PC:-/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe}

g() { # guest start stop label
  printf '\n### guest %s  %s..%s\n' "$3" "$1" "$2"
  llvm-objdump -d --start-address="$1" --stop-address="$2" "$GUEST" | sed -n '5,200p'
}
p() { # pc start stop label
  printf '\n### pc %s  %s..%s\n' "$3" "$1" "$2"
  objdump -d --start-address="$1" --stop-address="$2" -M intel "$PC" | sed -n '7,200p'
}

echo "guest sha256: $(sha256sum "$GUEST" | cut -d' ' -f1)"
echo "pc    sha256: $(sha256sum "$PC" | cut -d' ' -f1)"

printf '\n### guest stub 0x3941cc (handler body shared by every dead builtin)\n'
g 0x3941c8 0x3941d4 "Recorder_GotoTime_f"
printf '\n### pc stub 0xa30d90\n'
p 0xa30d8c 0xa30d94 "ret stub"

g 0xa15b3c 0xa15b60 "PlayerCmd_buttonPressedDEVONLY"
p 0x857ff0 0x858000 "buttonpressed handler"
g 0xa16694 0xa167d4 "PlayerCmd_gamepadUsedLast"
p 0x5caa00 0x5caa70 "gamepadusedlast handler"
g 0xa1bef4 0xa1c030 "PlayerCmd_useButtonPressed"
p 0x5db660 0x5db700 "usebuttonpressed handler"
g 0x7827fc 0x782864 "GScr_getEnterButton"
p 0x83c150 0x83c168 "getenterbutton handler"

g 0x874b80 0x874de8 "PlayerCmd_OpenMenu"
p 0x825210 0x825330 "openmenu handler"
g 0xa60444 0xa604f8 "GScr_GetScriptMenuIndex"
g 0x7942c0 0x794360 "GScr_PrecacheMenu head"
g 0x794360 0x7943f0 "GScr_PrecacheMenu tail"
p 0x84c680 0x84c720 "precachemenu handler"
g 0x878500 0x878524 "PlayerCmd_SetClientScriptMainMenu"
p 0x826a10 0x826a25 "setclientscriptmainmenu handler"
g 0x6130d0 0x6131bc "CG_SetScriptMainMenu"

g 0x77ffe0 0x7800b4 "GScr_ExitLevel"
p 0x852f70 0x852fd2 "exitlevel handler"

g 0xf7cabc 0xf7cc50 "SV_RunFrame (pause gate + G_RunFrame call)"
g 0xa40438 0xa40630 "G_RunFrame head"
printf '\n### guest: G_RunFrame calls to the script VM, hud sync and client end frame\n'
tmp=$(mktemp)
llvm-objdump -d "$GUEST" > "$tmp"
s=$(grep -n '^00a40438 <' "$tmp" | cut -d: -f1)
e=$(awk -v s="$s" 'NR>s && /^[0-9a-f]{8} </{print NR; exit}' "$tmp")
sed -n "${s},${e}p" "$tmp" | grep -E '\bbl\b' | sed 's/^ *//' | sort -u | grep -E 'VM_Resume|G_UpdateHudElemsToClients|ClientEndFrame'
rm -f "$tmp"
printf '\n### guest: writes to #0x2fc (svs pause byte) and total reference count\n'
tmp2=$(mktemp)
llvm-objdump -d "$GUEST" > "$tmp2"
printf 'total non-stack references to #0x2fc: '
grep -E '#0x2fc\]' "$tmp2" | grep -vcE 'sp, #'
printf 'writes (str/strb) to #0x2fc, with enclosing symbol:\n'
grep -nE '#0x2fc\]' "$tmp2" | grep -vE 'sp, #' | grep -E '\s(str|strb)\s' | while IFS=: read -r n line; do
  hdr=$(awk -v n="$n" 'NR<=n && /^[0-9a-f]{8} </{last=$0} NR==n{print last}' "$tmp2")
  echo "  ${line%%$'\t'*}  <- ${hdr}"
done
rm -f "$tmp2"
g 0xf739c0 0xf73a00 "SV_Shutdown clears the pause byte"

g 0xf78fd0 0xf79050 "SV_CheckPaused head"
g 0x8b52ec 0x8b5440 "CL_ShouldAllowInGameMenu"
g 0x8eefc4 0x8ef000 "Com_SessionMode_CanPauseZombiesGame head"
g 0x1070188 0x10701f0 "LUI_CoD_LuaCall_CanPauseZombiesGame"
g 0x676900 0x676a40 "CScr_GetDebugDvar"

printf '\n### guest: strings used above\n'
strings -a -t x "$GUEST" | grep -ixE \
 ' *[0-9a-f]+ (open_ingame_menu|%c %i|%c %d 1 %d|Too many menus precached\. Max allowed menus is %i|Pause the server|Pause the client|Draw paused screen|sv_paused|cl_paused|cg_paused|cg_drawpaused|GScr_ExitLevel|exitlevel already called|map_restart already called)'
printf '\n### pc: same strings where present\n'
strings -a -t x "$PC" | grep -ixE \
 ' *[0-9a-f]+ (open_ingame_menu|%c %i|%c %d 1 %d|Too many menus precached\. Max allowed menus is %i|Pause the server|Pause the client|Draw paused screen|sv_paused|cl_paused|cg_paused|cg_drawpaused)'
