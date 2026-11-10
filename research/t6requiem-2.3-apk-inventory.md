# T6Requiem Beta 2.3 APK — factual inventory

Task `t_6e9ce4f1`. This file is a cited inventory of the installed T6Requiem
Beta 2.3 build. It answers none of the analysis questions of card `t_4a3775fa`
(uncompiled scripts, `/images/` textures, LUI menu, stability); it only
collects the facts those questions need, each with file + offset.

Every string below was extracted from the build 2.3 pulled during this run.
Nothing is carried over from a previous note. Where a claim is not proven by
this run's artifacts, it is in [Unverified](#7-unverified).

**First 3 commands for the analysis card (detail in §8):**

```bash
# 1 — script load/compile path anchors (Q1)
nm -nC /home/elo/.hermes/evidence/t6requiem-2.3-apk/extracted/assets/guest/t6zm_guest.elf \
  | sort > /home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/nm-zm.txt
grep -nE 'Scr_BeginLoadScripts|CScript_Compile|Content_Compile|AutoExec|Detour|ReplaceFunc' \
  /home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/nm-zm.txt

# 2 — image/material resolution anchors (Q2)
grep -nE 'image override|built from the mod|menu\.ff|images' \
  /home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/ctx-zm-images2.txt \
  /home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/ctx-zm-images-tool.txt

# 3 — LUI/Lua loader anchors (Q3)
grep -nE 'from the mod|ui_mp/\?\.lua|LuaFile|LUI' \
  /home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/ctx-zm-luapath.txt
```

## 0. Method and evidence paths

Commands used (and nothing else): `adb` (`pm path`, `dumpsys package`, `pull`,
read-only), `unzip -l` / `unzip -o`, `sha256sum`, `strings -t d`, `readelf -hW`,
`nm -D --defined-only`, `grep`, `awk`. No decompilation, no gameplay read, no
write to the phone, the game root, or `mod/`.

Extraction root (outside the repo, disposable):

```
/home/elo/.hermes/evidence/t6requiem-2.3-apk/
  base.apk                  pulled APK (do not commit)
  apk-sha256.txt            digest of base.apk
  apk-listing.txt           full `unzip -l` listing (100 files)
  so-sha256.txt             sha256 of every .so/.elf
  extracted/                unzipped APK (do not commit)
  strings/<key>.strings.txt full `strings -t d` dump per binary (21 dumps)
  greps/<category>.txt      per-category hits: "<file>:<offset> <string>"
  greps/ctx-zm-*.txt        quoted loader context windows (see §5)
  greps/nm-t6gsc.txt        `nm -D --defined-only` of libt6gsc.so (2392 symbols)
  greps/nm-t6host.txt       `nm -D --defined-only` of libt6host.so (4367 symbols)
  gen_tables.py             regenerates the tables below from the dumps
```

Offsets are decimal byte offsets into the extracted file (`strings -t d`). File
keys used in tables:

| key | file in `extracted/` |
|---|---|
| `zm` | `assets/guest/t6zm_guest.elf` |
| `mp` | `assets/guest/t6mp_guest.elf` |
| `t6gsc` | `lib/arm64-v8a/libt6gsc.so` |
| `t6host` | `lib/arm64-v8a/libt6host.so` |
| `t6android` | `lib/arm64-v8a/libt6android.so` |
| `sdl` | `lib/arm64-v8a/libSDL3.so` |
| `libcxx` | `lib/arm64-v8a/libc++_shared.so` |
| `hookimpl` | `lib/arm64-v8a/libhook_impl.so` |
| `dxvk-*` | `assets/dxvk/{legacy-1.9.2,upstream-3.1.1}/libdxvk_*.so` |
| `dex1` / `dex2` / `dex3` | `classes.dex` / `classes2.dex` / `classes3.dex` |
| `arsc` | `resources.arsc` |

Coverage rule for strings: the narrow categories (§4.1–4.2, §4.5–4.6) are
tabulated **per hit**. Four broad patterns (`compile`, `lua`, `material`,
`image` — 1000+ hits each, including DXVK/SDL engine noise) are given as
per-file counts plus loader-relevant subsets quoted in §5; their full per-hit
dumps stay on disk at `greps/<category>.txt` with the paths above.

Note on quoted strings from `dex*` and `arsc`: string pools prefix entries with
length bytes that `strings` glues to the text when printable (verified: the
string `update: launcher atualizado para Beta 2.3; reaberto` is exactly 51
bytes and appears as `3update: ...`, `3` = 0x33 = 51). Leading punctuation in
those quotes is an encoding artifact, not part of the string.

## 1. Binary identity

| field | value | command |
|---|---|---|
| device | `192.168.1.134:40805` | `adb devices` |
| package | `com.t6requiem.bo2arm` | `adb -s 192.168.1.134:40805 shell pm path com.t6requiem.bo2arm` |
| APK path | `/data/app/~~rDsHOkfQ6Et2qT5ye6W_iQ==/com.t6requiem.bo2arm-05JPiqfK8ORRD8qA56wFYw==/base.apk` | same |
| versionName | `Beta 2.3` | `adb ... shell dumpsys package com.t6requiem.bo2arm` |
| versionCode | `27` (minSdk 26, targetSdk 35) | same |
| lastUpdateTime | `2026-11-10 12:03:07` | same |
| firstInstallTime | `2026-10-26 14:05:47` | same |
| APK size | 38 460 943 bytes | `ls -la base.apk` |
| APK sha256 | `a434d2f6fe7c48ad57c5341689f797190cbb4edb6f8d0b3d86aa681db0e1f1b9` | `sha256sum base.apk` |
| zip content | 100 files, 106 656 180 bytes uncompressed | `unzip -l base.apk` |

## 2. Native libraries (sha256 + size)

`sha256sum` + `ls -la` over `extracted/`, full dump `so-sha256.txt`:

| file | size (B) | sha256 |
|---|---|---|
| `lib/arm64-v8a/libt6host.so` | 3 460 640 | `9dc5e0cc939769b0026163b3e49a1ad63ac9e9f75a6524b765cfe9e81617096c` |
| `lib/arm64-v8a/libt6gsc.so` | 1 610 656 | `67929578b4f05751383cddc692e4ce35017ffe55faa8d757ef2a3b137c7765f5` |
| `lib/arm64-v8a/libt6android.so` | 85 608 | `5b22762953360b91104904b67c9141097bd6d8d490c3fa6f8f744b40bf969333` |
| `lib/arm64-v8a/libhook_impl.so` | 55 736 | `3b1d7dbb5fe0d260e3f34d6785ae9fc5dba341a7cd9c09aa64385311e1c693ae` |
| `lib/arm64-v8a/libmain_hook.so` | 4 528 | `24295c202a2ba356b12cc3cb56d6ee64aab1174cd51ddfa49945da8c675b2ad2` |
| `lib/arm64-v8a/libfile_redirect_hook.so` | 4 248 | `3e73b378a4bd209e92153e113d3291184617f5aa1fd51f798bbcd5f8f201d154` |
| `lib/arm64-v8a/libgsl_alloc_hook.so` | 4 688 | `796c49b75802f199e8215a9ab00fba132f5a8470f57f8769334bcc84df5bf9e2` |
| `lib/arm64-v8a/libSDL3.so` | 3 666 072 | `59fc31aca505944118fc29a45675974723f2ee4b79c0727bdc65b76cb3d4dc16` |
| `lib/arm64-v8a/libdxvk_d3d11.so` | 6 875 544 | `7e5a7cf5ddd7019e48a007a099cf3c33fa08fb1eb0424b1dc42a783912659cb3` |
| `lib/arm64-v8a/libdxvk_dxgi.so` | 4 475 896 | `5e336abb74da90359ecbca60a02aff1e38997efb7e5506e3ee1e61625655ae9d` |
| `lib/arm64-v8a/libc++_shared.so` | 1 292 896 | `92ee8da641b969254cc8723f64aa115d36c8ffa87115e38bc9cb89e3eefee839` |
| `assets/dxvk/upstream-3.1.1/libdxvk_d3d11.so` | 7 910 200 | `fda07cff80705745b95be620bbc33847d30dc40a8944fbf5a8f6fd8d8d6ff18d` |
| `assets/dxvk/upstream-3.1.1/libdxvk_dxgi.so` | 5 110 168 | `be3fa6a313a929133e1f3b30a496148810e64281dd6e97e6575e2ce9f0367acd` |
| `assets/dxvk/legacy-1.9.2/libdxvk_d3d11.so` | 1 981 208 | `1f7aab23541d54c66d8358cdbc922351da69e16b5516519ae3821469a17106d6` |
| `assets/dxvk/legacy-1.9.2/libdxvk_dxgi.so` | 965 528 | `8997e0d3091368d08f0a279a478b2da3b710d3d8cda1c8867118955ae080f967` |
| `assets/guest/t6zm_guest.elf` | 32 592 620 | `ea0004e48e55d75da037fd951726faf648a9a595f61ae3a8b05a84447ed0eeba` |
| `assets/guest/t6mp_guest.elf` | 32 570 196 | `9df79c3f2ccd93d20ed6a16014546f23db4a0ef0575d60b82d9a07a5b7ebf3b4` |

All `.so` are ELF64 AArch64 (`readelf -hW` on the five small hook libs; the
same command was not re-run on the big ones this run).

### 2.1 Exported symbols (nm -D --defined-only)

- `libt6gsc.so` — 2392 defined dynamic symbols. JNI surface:
  `Java_org_wiiucoop_bo2android_T6Gsc_nativeCacheTrim`, `..._nativeCancel`,
  `..._nativeCompile`, `..._nativeDecompile`, `..._nativeFreeCancel`,
  `..._nativeNewCancel`, `..._nativeVersion`. C API: `t6gsc_cache_trim`,
  `t6gsc_compile`, `t6gsc_decompile`, `t6gsc_result_free`, `t6gsc_version`.
  2117 symbols are in the `xsk::` namespace (`xsk::arc::expr/stmt/decl::*`,
  `xsk::arc::decompiler::*`, `xsk::utils::reader/writer`) — the gsc-tool
  library code. Dump: `greps/nm-t6gsc.txt`.
- `libt6host.so` — 4367 defined dynamic symbols (full dump
  `greps/nm-t6host.txt`); contains `gsc_compile` related strings (§4.2).
- `libt6android.so` — `ANativeActivity_onCreate`, `t6_android_log`,
  `_ZN9t6android17resolve_game_pathERKNSt6__ndk112basic_stringIc...`,
  `t6android::InputState`, `t6android::HostState`.
- `libfile_redirect_hook.so` — exports `fopen`. `libmain_hook.so` —
  `android_dlopen_ext`, `android_load_sphal_library`. `libhook_impl.so` —
  `hook_fopen`, `hook_android_dlopen_ext`, `elf_soname_patch`,
  `linkernsbypass_*`, `init_gsl`. `libgsl_alloc_hook.so` —
  `gsl_memory_alloc_pure[_64]`, `gsl_memory_free_pure`.

## 3. Embedded doc/config files

From the full listing (`apk-listing.txt`, 100 files): there is **no** `res/raw`,
**no** `*.md`, `*.txt`, `*.json`, no changelog or readme file in the APK. The
only doc/config files are:

- `assets/guest/guest_images.properties` (226 B) — full content:

  ```
  # t6PackageGuestImages: <asset>=<size>,<sha256>
  t6zm_guest.elf=32592620,ea0004e48e55d75da037fd951726faf648a9a595f61ae3a8b05a84447ed0eeba
  t6mp_guest.elf=32570196,9df79c3f2ccd93d20ed6a16014546f23db4a0ef0575d60b82d9a07a5b7ebf3b4
  ```

  The size+sha256 pairs match the values computed in §2 (verified).
- `META-INF/com/android/build/gradle/app-metadata.properties` (56 B):

  ```
  appMetadataVersion=1.1
  androidGradlePluginVersion=8.7.3
  ```

## 4. String inventory

Produced with `strings -t d <file> > strings/<key>.strings.txt` (21 dumps),
then `grep -i -E -H '<pattern>' strings/*.strings.txt > greps/<category>.txt`.

### 4.1 Script folders (`scripts/`, `mods/`, `.gsc`, `gscbin`, `scriptdata`)

Pattern `scripts/` (substring, so it also catches `codescripts/`,
`clientscripts/`, `animscripts/`):

| file | offset | string |
|---|---|---|
| dex3 | 302830 | `#clientscripts/mp/t6gsc_selftest.csc` |
| mp | 18696184 | `codescripts/delete` |
| mp | 18696224 | `codescripts/struct` |
| mp | 18696296 | `clientscripts/mp/_callbacks` |
| mp | 18696672 | `clientscripts/mp/_dogs` |
| mp | 18696752 | `clientscripts/mp/_fx` |
| mp | 18697032 | `clientscripts/mp/_footsteps` |
| mp | 18697176 | `clientscripts/mp/zombies/_callbacks` |
| mp | 18703064 | `aitype/clientscripts/%s` |
| mp | 18801240 | `maps/mp/animscripts/%s` |
| mp | 18801472 | `clientscripts/mp/zombies/_callbacks` |
| mp | 18801512 | `clientscripts/mp/_callbacks` |
| mp | 18850104 | `maps/mp/animscripts/zm_scripted` |
| mp | 18850776 | `maps/mp/animscripts/%s` |
| mp | 18858152 | `maps/mp/animscripts/traverse/%s` |
| mp | 18948872 | `scripts/` |
| mp | 19048192 | `codescripts/delete` |
| mp | 19048304 | `codescripts/struct` |
| mp | 19888213 | `common_scripts/default` |
| mp | 19903183 | `aitype/clientscripts/%s` |
| mp | 20024865 | `maps/mp/animscripts/zm_scripted` |
| mp | 20027745 | `maps/mp/animscripts/traverse/%s` |
| mp | 24203119 | `aitype/clientscripts/%s` |
| mp | 24263913 | `common_scripts/default` |
| mp | 24375394 | `maps/mp/animscripts/traverse/%s` |
| mp | 24375426 | `maps/mp/animscripts/zm_scripted` |
| mp | 26547123 | `common_scripts/utility` |
| mp | 26596017 | `common_scripts/utility` |
| mp | 26652232 | `clientscripts/mp/` |
| mp | 26652256 | `clientscripts/mp/_callbacks` |
| mp | 26652288 | `clientscripts/mp/_dogs` |
| mp | 26652312 | `clientscripts/mp/_footsteps` |
| mp | 26652344 | `clientscripts/mp/_fx` |
| mp | 26652368 | `clientscripts/mp/zombies/_callbacks` |
| mp | 26652448 | `codescripts/delete` |
| mp | 26652472 | `codescripts/struct` |
| mp | 26656832 | `maps/mp/animscripts/%s` |
| zm | 18714680 | `codescripts/delete` |
| zm | 18714720 | `codescripts/struct` |
| zm | 18714792 | `clientscripts/mp/_callbacks` |
| zm | 18715168 | `clientscripts/mp/_dogs` |
| zm | 18715248 | `clientscripts/mp/_fx` |
| zm | 18715528 | `clientscripts/mp/_footsteps` |
| zm | 18715672 | `clientscripts/mp/zombies/_callbacks` |
| zm | 18721560 | `aitype/clientscripts/%s` |
| zm | 18819736 | `maps/mp/animscripts/%s` |
| zm | 18819968 | `clientscripts/mp/zombies/_callbacks` |
| zm | 18820008 | `clientscripts/mp/_callbacks` |
| zm | 18868600 | `maps/mp/animscripts/zm_scripted` |
| zm | 18869272 | `maps/mp/animscripts/%s` |
| zm | 18876648 | `maps/mp/animscripts/traverse/%s` |
| zm | 18967368 | `scripts/` |
| zm | 19066688 | `codescripts/delete` |
| zm | 19066800 | `codescripts/struct` |
| zm | 19906709 | `common_scripts/default` |
| zm | 19921679 | `aitype/clientscripts/%s` |
| zm | 20043361 | `maps/mp/animscripts/zm_scripted` |
| zm | 20046241 | `maps/mp/animscripts/traverse/%s` |
| zm | 24221615 | `aitype/clientscripts/%s` |
| zm | 24282409 | `common_scripts/default` |
| zm | 24393890 | `maps/mp/animscripts/traverse/%s` |
| zm | 24393922 | `maps/mp/animscripts/zm_scripted` |
| zm | 26566771 | `common_scripts/utility` |
| zm | 26615665 | `common_scripts/utility` |
| zm | 26671880 | `clientscripts/mp/` |
| zm | 26671904 | `clientscripts/mp/_callbacks` |
| zm | 26671936 | `clientscripts/mp/_dogs` |
| zm | 26671960 | `clientscripts/mp/_footsteps` |
| zm | 26671992 | `clientscripts/mp/_fx` |
| zm | 26672016 | `clientscripts/mp/zombies/_callbacks` |
| zm | 26672096 | `codescripts/delete` |
| zm | 26672120 | `codescripts/struct` |
| zm | 26676480 | `maps/mp/animscripts/%s` |

*73 hits. Source dump: `/home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/scripts_dir.txt`.*

Pattern `.gsc`:

| file | offset | string |
|---|---|---|
| arsc | 8502 | `Compila e descompila scripts .gsc (servidor) e .csc (cliente) para o PC do Black Ops II (gsc-tool, t6 pc). Pasta de scripts: compila todos, com os .gsh da pasta como cabe` |
| arsc | 21388 | `Compiles and decompiles .gsc (server) and .csc (client) scripts for Black Ops II PC (gsc-tool, t6 pc). Scripts folder: compiles all of them, with the .gsh files in it as headers, and writes them to compiled/ in the same folder. Compiling loads nothing into the game.` |
| arsc | 34248 | `&Mengompilasi dan mendekompilasi skrip .gsc (server) dan .csc (klien) untuk Black Ops II PC (gsc-tool, t6 pc). Folder skrip: mengompilasi semuanya, dengan file .gsh di dalamnya sebagai header, dan menyimpannya di compiled/ dalam folder yang sama. Mengompilasi tidak memuat apa pun ke dalam game.` |
| arsc | 42032 | `compile les scripts .gsc (serveur) et .csc (client) pour Black Ops II PC (gsc-tool, t6 pc). Dossier de scripts : les compile tous, avec ses fichiers .gsh comme en-t` |
| arsc | 52444 | `Compila y descompila scripts .gsc (servidor) y .csc (cliente) para Black Ops II PC (gsc-tool, t6 pc). Carpeta de scripts: los compila todos, con sus archivos .gsh como cabeceras, y los guarda en compiled/ en la misma carpeta. Compilar no carga nada en el juego.` |
| dex3 | 258964 | `.gsc` |
| dex3 | 300244 | `bad.gsc` |
| dex3 | 302045 | `cancelled.gsc` |
| dex3 | 307198 | `	empty.gsc` |
| dex3 | 307251 | `end.gsc` |
| dex3 | 312660 | `hdr.gsc` |
| dex3 | 326699 | `maps/mp/t6gsc_selftest.gsc` |
| dex3 | 336261 | `script.gsc` |
| mp | 18945544 | `maps/mp/gametypes/_globallogic.gsc` |
| mp | 18945584 | `maps/mp/gametypes_zm/_globallogic.gsc` |
| mp | 18947872 | `.gsc` |
| mp | 25239720 | `.gsc` |
| mp | 26583558 | `maps/mp/gametypes/_globallogic.gsc` |
| mp | 26625546 | `maps/mp/gametypes_zm/_globallogic.gsc` |
| t6gsc | 528302 | `.gsc` |
| t6host | 907012 | `.gsc` |
| zm | 18964040 | `maps/mp/gametypes/_globallogic.gsc` |
| zm | 18964080 | `maps/mp/gametypes_zm/_globallogic.gsc` |
| zm | 18966368 | `.gsc` |
| zm | 24837328 | `.gsc` |
| zm | 25260880 | `.gsc` |
| zm | 26603206 | `maps/mp/gametypes/_globallogic.gsc` |
| zm | 26645194 | `maps/mp/gametypes_zm/_globallogic.gsc` |

*28 hits. Source dump: `/home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/gsc_ext.txt`.*

Pattern `gscbin` and `.gscbin`: **0 hits** in all 21 dumps.

Pattern `scriptdata`: 78 hits (39 unique × `zm`/`mp`), **all** are mangled
symbol names containing `animScriptData` (e.g. the `_ZZ16BG_ParseCommandsPPcP16animScriptItem_tP16animScriptData_tENKUlvE*_clEv`
family, plus `ghidra_detail::reg_capture` variants). There is **no**
`scriptdata/` path string (pattern `scriptdata/`: 0 hits). Full dump:
`greps/scriptdata.txt`.

Pattern `mods/`:

| file | offset | string |
|---|---|---|
| dex3 | 259997 | `o encontrei zone/, main/, players/, mods/ nem os execut` |
| mp | 18829096 | `Game data directory. Must be "" or a sub directory of 'mods/'.` |
| mp | 18947880 | `[mods/csc]` |
| mp | 20282529 | `Game data directory. Must be "" or a sub directory of 'mods/'.` |
| mp | 24792816 | `+set fs_game mods/` |
| mp | 24816576 | `%s +set fs_game mods/%s` |
| mp | 25220688 | `[index] this lobby runs the mod %s; players without it download it from %smods/%s/` |
| mp | 25240120 | `GET %smods/%s/%s HTTP/1.1` |
| mp | 25240240 | `GET %smods/%s/%s HTTP/1.1` |
| zm | 18847592 | `Game data directory. Must be "" or a sub directory of 'mods/'.` |
| zm | 18966376 | `[mods/csc]` |
| zm | 20301025 | `Game data directory. Must be "" or a sub directory of 'mods/'.` |
| zm | 24811312 | `+set fs_game mods/` |
| zm | 24835512 | `%s +set fs_game mods/%s` |
| zm | 25241840 | `[index] this lobby runs the mod %s; players without it download it from %smods/%s/` |
| zm | 25261280 | `GET %smods/%s/%s HTTP/1.1` |
| zm | 25261400 | `GET %smods/%s/%s HTTP/1.1` |

*17 hits. Source dump: `/home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/mods_dir.txt`.*

Additional loader strings (paths/priorities, quoted in context §5.1 and §5.5):
`%sscripts\%s%s%s%s` (`zm` 18967032), `raw\` (`zm` 18966984), `usermaps\`
(`zm` 18967000), `scripts/` (`zm` 18967368), `modload.txt` (`zm` 25260888),
`mod.json` (`zm` 25260904), `gscobj` file checks, `autoexec`:

`gscobj`:

| file | offset | string |
|---|---|---|
| mp | 18946848 | `Invalid gscobj file header for '%s'` |
| mp | 18947120 | `Invalid gscobj gdb file header for '%s'` |
| mp | 20079211 | `Invalid gscobj file header for '%s'` |
| mp | 20113177 | `Invalid gscobj gdb file header for '%s'` |
| mp | 23934207 | `Invalid gscobj file header for '%s'` |
| mp | 23934244 | `Invalid gscobj gdb file header for '%s'` |
| mp | 30691578 | `___C__0CJ_KHAMNFFP_Invalid_5gscobj_5gdb_5file_5header_5f_` |
| mp | 31892201 | `___C__0CF_NNPJDDPM_Invalid_5gscobj_5file_5header_5for_5_8_` |
| zm | 18965344 | `Invalid gscobj file header for '%s'` |
| zm | 18965616 | `Invalid gscobj gdb file header for '%s'` |
| zm | 20097707 | `Invalid gscobj file header for '%s'` |
| zm | 20131673 | `Invalid gscobj gdb file header for '%s'` |
| zm | 23952703 | `Invalid gscobj file header for '%s'` |
| zm | 23952740 | `Invalid gscobj gdb file header for '%s'` |
| zm | 30714004 | `___C__0CJ_KHAMNFFP_Invalid_5gscobj_5gdb_5file_5header_5f_` |
| zm | 31914627 | `___C__0CF_NNPJDDPM_Invalid_5gscobj_5file_5header_5for_5_8_` |

*16 hits. Source dump: `/home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/gscobj.txt`.*

`autoexec`:

| file | offset | string |
|---|---|---|
| mp | 18949064 | `%s %d autoexec script(s) found for %s / %s` |
| mp | 29793623 | `_Z21Scr_AutoExecFunctionsi` |
| t6gsc | 466211 | `autoexec ` |
| t6gsc | 507256 | `autoexec` |
| t6host | 787665 | `autoexec ` |
| t6host | 865747 | `autoexec` |
| zm | 18967560 | `%s %d autoexec script(s) found for %s / %s` |
| zm | 29814951 | `_Z21Scr_AutoExecFunctionsi` |

*8 hits. Source dump: `/home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/autoexec.txt`.*

`modload.txt` / `mod.json`:

| file | offset | string |
|---|---|---|
| mp | 24816880 | `%s\mods\%s\mod.json` |
| mp | 24816920 | `  [no mod.json]` |
| mp | 24817216 | `%s\mods\%s\modload.txt` |
| mp | 24817240 | `modload.txt exceeds the 4096-byte frontend limit` |
| mp | 24817296 | `Could not read modload.txt` |
| mp | 24817328 | `modload.txt contains a NUL byte` |
| mp | 24839597 | `            block(detail,0,50,408,18,wrap("Add a mod folder containing modload.txt to "..(function() local ok,v=pcall(UIExpression and UIExpression.DvarString,nil,"t6r_modspath") if ok and type(v)=="string" and v~="" then return v end return "<game folder>/mods" end)()..", then refresh.",408,18))` |
| mp | 25239728 | `modload.txt` |
| mp | 25239744 | `mod.json` |
| zm | 24835816 | `%s\mods\%s\mod.json` |
| zm | 24835856 | `  [no mod.json]` |
| zm | 24836152 | `%s\mods\%s\modload.txt` |
| zm | 24836176 | `modload.txt exceeds the 4096-byte frontend limit` |
| zm | 24836232 | `Could not read modload.txt` |
| zm | 24836264 | `modload.txt contains a NUL byte` |
| zm | 24859541 | `            block(detail,0,50,408,18,wrap("Add a mod folder containing modload.txt to "..(function() local ok,v=pcall(UIExpression and UIExpression.DvarString,nil,"t6r_modspath") if ok and type(v)=="string" and v~="" then return v end return "<game folder>/mods" end)()..", then refresh.",408,18))` |
| zm | 25260888 | `modload.txt` |
| zm | 25260904 | `mod.json` |

*18 hits. Source dump: `/home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/modload.txt`.*

### 4.2 Compilation (`compile`, `gsc-tool`, `bytecode`, T6/T7)

Pattern `compile` (substring, includes `decompile`, `DxbcCompiler`):
1224 hits. Per file: `t6host` 532, `t6gsc` 240, `zm` 96, `mp` 96,
`libdxvk_d3d11.so` 55, `dxvk-d3d11-legacy` 55, `dex3` 47,
`dxvk-d3d11-311` 36, `arsc` 25, `dxvk-dxgi-311` 21, `dex1` 6,
`dxvk-dxgi-legacy` 4, `libdxvk_dxgi.so` 4, `dex2` 4, `sdl` 3. Full dump:
`greps/compile.txt`. The loader-relevant subset is quoted in §5.1/§5.2; the
`t6gsc`/`t6host` version and bytecode strings are in the tables below.

Pattern `gsc-tool|gsc_tool`:

| file | offset | string |
|---|---|---|
| arsc | 8502 | `Compila e descompila scripts .gsc (servidor) e .csc (cliente) para o PC do Black Ops II (gsc-tool, t6 pc). Pasta de scripts: compila todos, com os .gsh da pasta como cabe` |
| arsc | 18140 | `  res/layout/activity_gsc_tool.xml` |
| arsc | 21388 | `Compiles and decompiles .gsc (server) and .csc (client) scripts for Black Ops II PC (gsc-tool, t6 pc). Scripts folder: compiles all of them, with the .gsh files in it as headers, and writes them to compiled/ in the same folder. Compiling loads nothing into the game.` |
| arsc | 34248 | `&Mengompilasi dan mendekompilasi skrip .gsc (server) dan .csc (klien) untuk Black Ops II PC (gsc-tool, t6 pc). Folder skrip: mengompilasi semuanya, dengan file .gsh di dalamnya sebagai header, dan menyimpannya di compiled/ dalam folder yang sama. Mengompilasi tidak memuat apa pun ke dalam game.` |
| arsc | 42032 | `compile les scripts .gsc (serveur) et .csc (client) pour Black Ops II PC (gsc-tool, t6 pc). Dossier de scripts : les compile tous, avec ses fichiers .gsh comme en-t` |
| arsc | 52444 | `Compila y descompila scripts .gsc (servidor) y .csc (cliente) para Black Ops II PC (gsc-tool, t6 pc). Carpeta de scripts: los compila todos, con sus archivos .gsh como cabeceras, y los guarda en compiled/ en la misma carpeta. Compilar no carga nada en el juego.` |
| arsc | 68372 | `row_gsc_tool` |
| arsc | 70310 | `activity_gsc_tool` |
| dex1 | 9549 | `activity_gsc_tool` |
| dex1 | 14866 | `row_gsc_tool` |
| dex3 | 297964 | `activity_gsc_tool` |
| dex3 | 335463 | `row_gsc_tool` |
| mp | 18948696 | `%s %s: this is GSC source, not a compiled script. Compile it first: gsc-tool -m comp -g t6 -s pc %s` |
| mp | 24818848 | `gsc-tool 1.6.2 t6 pc / fixups 4` |
| mp | 24818904 | `%s\gsc-tool.exe` |
| mp | 24818920 | `%s\tools\gsc-tool.exe` |
| mp | 24818944 | `%s\tools\gsc-tool\gsc-tool.exe` |
| mp | 24818976 | `%s\..\..\tools\gsc-tool\gsc-tool.exe` |
| mp | 24819048 | `[scripts] gsc-tool: %s` |
| t6gsc | 484864 | `t6gsc 1 (gsc-tool 6dc1aa3712b8b0bfda23afa304846383c18153d1, t6 pc)` |
| t6gsc | 541714 | `// Generated by https://github.com/xensik/gsc-tool` |
| t6host | 823792 | `t6gsc 1 (gsc-tool 6dc1aa3712b8b0bfda23afa304846383c18153d1, t6 pc)` |
| t6host | 932791 | `// Generated by https://github.com/xensik/gsc-tool` |
| zm | 18967192 | `%s %s: this is GSC source, not a compiled script. Compile it first: gsc-tool -m comp -g t6 -s pc %s` |
| zm | 24838800 | `gsc-tool 1.6.2 t6 pc / fixups 4` |
| zm | 24838856 | `%s\gsc-tool.exe` |
| zm | 24838872 | `%s\tools\gsc-tool.exe` |
| zm | 24838896 | `%s\tools\gsc-tool\gsc-tool.exe` |
| zm | 24838928 | `%s\..\..\tools\gsc-tool\gsc-tool.exe` |
| zm | 24839000 | `[scripts] gsc-tool: %s` |

*30 hits. Source dump: `/home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/gsctool.txt`.*

Pattern `bytecode`:

| file | offset | string |
|---|---|---|
| dex3 | 262480 | `ERROR_BYTECODE` |
| dex3 | 301720 | `bytecode` |
| dex3 | 336658 | ` self-test junk bytecode: status ` |
| mp | 24824728 | `Attempting to load bytecode in shared mode into non-shared lua_State.` |
| mp | 24824800 | `Only inplace/referenced bytecode may be loaded into non-shared lua_State.` |
| mp | 24935584 | `bytecode sharing modes are not transcribed` |
| mp | 24935872 | `Attempting to load non-ref bytecode in BYTECODE_REFERENCED mode.` |
| mp | 24935944 | `Attempting to load ref bytecode in non-referenced mode.` |
| mp | 24936000 | `Attempting to load inplace bytecode dumped with wrong endianess.` |
| mp | 24936072 | `Header mismatch when loading bytecode.` |
| mp | 29303147 | `_ZL17hks_readConstantsP17HksBytecodeReaderP8HksProto` |
| mp | 30098907 | `_ZL16hks_readFunctionP17HksBytecodeReaderP8HksProtoP9HksString` |
| mp | 30098970 | `_ZL13hks_readDebugP17HksBytecodeReaderP13HksProtoDebugP9HksString` |
| mp | 30240714 | `hks_BytecodeReader_readBytecode` |
| mp | 32049908 | `_ZL26hks_readBytecode_protectedP9lua_StatePvS1_S1_` |
| t6gsc | 481600 | `not t6 pc bytecode: header offset {} is {:#x}, past the end ({:#x} bytes); a console (big endian) script?` |
| t6gsc | 513094 | `not t6 bytecode (no \x80GSC header)` |
| t6gsc | 534983 | `the file is already compiled (t6 bytecode)` |
| t6gsc | 541496 | `not t6 pc bytecode (version byte)` |
| t6gsc | 548318 | `no bytecode` |
| t6host | 816892 | `not t6 pc bytecode: header offset {} is {:#x}, past the end ({:#x} bytes); a console (big endian) script?` |
| t6host | 877537 | `not t6 bytecode (no \x80GSC header)` |
| t6host | 919366 | `the file is already compiled (t6 bytecode)` |
| t6host | 932590 | `not t6 pc bytecode (version byte)` |
| zm | 24844672 | `Attempting to load bytecode in shared mode into non-shared lua_State.` |
| zm | 24844744 | `Only inplace/referenced bytecode may be loaded into non-shared lua_State.` |
| zm | 24955528 | `bytecode sharing modes are not transcribed` |
| zm | 24955816 | `Attempting to load non-ref bytecode in BYTECODE_REFERENCED mode.` |
| zm | 24955888 | `Attempting to load ref bytecode in non-referenced mode.` |
| zm | 24955944 | `Attempting to load inplace bytecode dumped with wrong endianess.` |
| zm | 24956016 | `Header mismatch when loading bytecode.` |
| zm | 29324206 | `_ZL17hks_readConstantsP17HksBytecodeReaderP8HksProto` |
| zm | 30120476 | `_ZL16hks_readFunctionP17HksBytecodeReaderP8HksProtoP9HksString` |
| zm | 30120539 | `_ZL13hks_readDebugP17HksBytecodeReaderP13HksProtoDebugP9HksString` |
| zm | 30262757 | `hks_BytecodeReader_readBytecode` |
| zm | 32072334 | `_ZL26hks_readBytecode_protectedP9lua_StatePvS1_S1_` |

*36 hits. Source dump: `/home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/bytecode.txt`.*

Compiler identity strings (T6/T7 question):

| file | offset | string |
|---|---|---|
| zm | 24838800 | `gsc-tool 1.6.2 t6 pc / fixups 4` |
| mp | 24818848 | `gsc-tool 1.6.2 t6 pc / fixups 4` |
| t6gsc | 484864 | `t6gsc 1 (gsc-tool 6dc1aa3712b8b0bfda23afa304846383c18153d1, t6 pc)` |
| t6host | 823792 | `t6gsc 1 (gsc-tool 6dc1aa3712b8b0bfda23afa304846383c18153d1, t6 pc)` |
| t6gsc | 541714 | `// Generated by https://github.com/xensik/gsc-tool` |
| t6host | 932791 | `// Generated by https://github.com/xensik/gsc-tool` |
| zm | 18966408 | `not a compiled T6 GSC object` |
| t6gsc | 541496 | `not t6 pc bytecode (version byte)` |
| t6gsc | 513094 | `not t6 bytecode (no \x80GSC header)` |
| t6gsc | 481600 | `not t6 pc bytecode: header offset {} is {:#x}, past the end ({:#x} bytes); a console (big endian) script?` |
| t6gsc | 534983 | `the file is already compiled (t6 bytecode)` |
| t6host | 919366 | `the file is already compiled (t6 bytecode)` |
| t6host | 924420 | `gsc_compile` |
| t6host | 932498 | `gsc_compile: request 0x%08x is outside the guest window` |

T7 as a standalone word (`(^|[^A-Za-z])t7([^A-Za-z]|$)`): only binary noise
(`T7{x`, `T7;*`, `zo!T7`) in DXVK/twins; **no** T7 version or bytecode string.

UI strings of the on-device GSC tool (`arsc` string pool):

| file | offset | string |
|---|---|---|
| arsc | 21312 | `%%Compile and decompile GSC/CSC scripts` |
| arsc | 21354 | `Compile file` |
| arsc | 21369 | `Compile folder` |
| arsc | 21388 | `Compiles and decompiles .gsc (server) and .csc (client) scripts for Black Ops II PC (gsc-tool, t6 pc). Scripts folder: compiles all of them, with the .gsh files in it as headers, and writes them to compiled/ in the same folder. Compiling loads nothing into the game.` |
| arsc | 42032 | `compile les scripts .gsc (serveur) et .csc (client) pour Black Ops II PC (gsc-tool, t6 pc). Dossier de scripts : les compile tous, avec ses fichiers .gsh comme en-têtes, et les enregistre dans compiled/ dans le même dossier. Compiler ne charge rien dans le jeu.` |
| arsc | 25307 | `Recompiled multiplayer client` |
| arsc | 25339 | `Recompiled zombies client` |
| arsc | 67505 | `button_gsc_compile_file` |
| arsc | 67531 | `button_gsc_compile_folder` |
| arsc | 72912 | `gsc_compile_file` |
| arsc | 72931 | `gsc_compile_folder` |
| dex3 | 297964 | `activity_gsc_tool` |
| dex3 | 335463 | `row_gsc_tool` |
| dex1 | 9549 | `activity_gsc_tool` |
| dex1 | 14866 | `row_gsc_tool` |

Java classes around it (`dex3` type list): `GscToolActivity`, `T6Gsc`,
`T6GscCompiler` (`$Doc`, `$Entry`, `$Job`, `$Listener`, `$Progress`),
`T6GscResult`, `T6SourceState` (hash map string at `dex3` 348005). The FR/PT/ES/ID
translations at `arsc` 8502, 34248, 52444, 42296–42366 are the same
description (see `greps/gsctool.txt` and `greps/compile.txt`).

### 4.3 Textures and materials (`images/`, `.iwi`, `material`, `image`, `rawfile`)

Pattern `images/`:

| file | offset | string |
|---|---|---|
| mp | 19710636 | `images/` |
| mp | 24350949 | `images/` |
| mp | 24818400 | `images/` |
| mp | 24937376 | `images/` |
| mp | 24938376 | `%s/images/%s.iwi` |
| zm | 19729132 | `images/` |
| zm | 24369445 | `images/` |
| zm | 24838304 | `images/` |
| zm | 24957312 | `images/` |
| zm | 24958312 | `%s/images/%s.iwi` |

*10 hits. Source dump: `/home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/images_dir.txt`.*

Pattern `.iwi`:

| file | offset | string |
|---|---|---|
| mp | 19702225 | `.iwi` |
| mp | 24818392 | `.iwi` |
| mp | 24818432 | `%s\mods\%s\images\*.iwi` |
| mp | 24937312 | `.iwi` |
| mp | 24937944 | `%s\images\%s.iwi` |
| mp | 24937968 | `%s\raw\images\%s.iwi` |
| mp | 24938376 | `%s/images/%s.iwi` |
| zm | 19720721 | `.iwi` |
| zm | 24838296 | `.iwi` |
| zm | 24838312 | `%s\mods\%s\images\*.iwi` |
| zm | 24957248 | `.iwi` |
| zm | 24957880 | `%s\images\%s.iwi` |
| zm | 24957904 | `%s\raw\images\%s.iwi` |
| zm | 24958312 | `%s/images/%s.iwi` |

*14 hits. Source dump: `/home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/iwi.txt`.*

Pattern `rawfile`:

| file | offset | string |
|---|---|---|
| mp | 18771440 | `R_Cinematic_Open '%s' failed: couldn't find rawfile in db.` |
| mp | 19711620 | `rawfile` |
| mp | 20263066 | `R_Cinematic_Open '%s' failed: couldn't find rawfile in db.` |
| mp | 24011154 | `R_Cinematic_Open '%s' failed: couldn't find rawfile in db.` |
| mp | 24443277 | `rawfile` |
| mp | 28498873 | `_Z15Mark_RawFilePtrv` |
| mp | 28498894 | `_Z15Load_RawFilePtrv` |
| mp | 28541193 | `_Z12Load_RawFilev` |
| mp | 29198699 | `varRawFilePtr` |
| mp | 29362777 | `_ZL17hks_RawFileReaderP9lua_StatePvPm` |
| mp | 29371915 | `g_RawFilePool` |
| mp | 30060163 | `_ZL26hks_findOriginalLuaRawFilePKcPi` |
| mp | 30060200 | `_ZL18hks_findLuaRawFilePKcPi` |
| mp | 30213807 | `varRawFile` |
| mp | 30213818 | `HKS_Seam_FindLuaRawFile` |
| mp | 30213842 | `_ZL24CL_Com_ConfigureChecksumP7RawFile` |
| mp | 31408293 | `___C__07EGFFFLJB_rawfile__AA_` |
| mp | 32175310 | `_Z14ghidra_bitcastIP7RawFile12XAssetHeaderET_RKT0_` |
| mp | 32192439 | `_Z14ghidra_bitcastI12XAssetHeaderP7RawFileET_RKT0_` |
| zm | 18789936 | `R_Cinematic_Open '%s' failed: couldn't find rawfile in db.` |
| zm | 19730116 | `rawfile` |
| zm | 20281562 | `R_Cinematic_Open '%s' failed: couldn't find rawfile in db.` |
| zm | 24029650 | `R_Cinematic_Open '%s' failed: couldn't find rawfile in db.` |
| zm | 24461773 | `rawfile` |
| zm | 28519544 | `_Z15Mark_RawFilePtrv` |
| zm | 28519565 | `_Z15Load_RawFilePtrv` |
| zm | 28561837 | `_Z12Load_RawFilev` |
| zm | 29219758 | `varRawFilePtr` |
| zm | 29384024 | `_ZL17hks_RawFileReaderP9lua_StatePvPm` |
| zm | 29393162 | `g_RawFilePool` |
| zm | 30081732 | `_ZL26hks_findOriginalLuaRawFilePKcPi` |
| zm | 30081769 | `_ZL18hks_findLuaRawFilePKcPi` |
| zm | 30235690 | `varRawFile` |
| zm | 30235701 | `HKS_Seam_FindLuaRawFile` |
| zm | 30235725 | `_ZL24CL_Com_ConfigureChecksumP7RawFile` |
| zm | 31430719 | `___C__07EGFFFLJB_rawfile__AA_` |
| zm | 32197736 | `_Z14ghidra_bitcastIP7RawFile12XAssetHeaderET_RKT0_` |
| zm | 32214865 | `_Z14ghidra_bitcastI12XAssetHeaderP7RawFileET_RKT0_` |

*38 hits. Source dump: `/home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/rawfile.txt`.*

Pattern `material`: 1276 hits (`zm` 632, `mp` 632, `t6host` 7, `t6gsc` 5).
Pattern `image` (word): 1035 hits (`zm` 262, `mp` 262, DXVK/SDL 513,
`t6host` 56, `dex3` 2). Full dumps `greps/material.txt`, `greps/image_word.txt`.
The material-resolution strings are quoted in §5.2 (`[content] material %s
built from the mod's image %s`, `[menu.ff] ...`, `[client] image override`).

Perk/HUD names: pattern `specialty` → 464 hits (`zm`/`mp` + a few dvar
descriptions). Unique base names found (each also appears in mangled symbol
variants, e.g. `specialty_armorvest__...`):

`specialty_additionalprimaryweapon`, `specialty_armorpiercing`,
`specialty_armorvest`, `specialty_bulletaccuracy`, `specialty_bulletdamage`,
`specialty_bulletflinch`, `specialty_bulletpenetration`, `specialty_deadshot`,
`specialty_delayexplosive`, `specialty_detectexplosive`,
`specialty_disarmexplosive`, `specialty_earnmoremomentum`,
`specialty_explosivedamage`, `specialty_extraammo`, `specialty_fallheight`,
`specialty_fastads`, `specialty_fastequipmentuse`, `specialty_fastladderclimb`,
`specialty_fastmantle`, `specialty_fastmeleerecovery`, `specialty_fastreload`,
`specialty_fasttoss`, `specialty_fastweaponswitch`, `specialty_finalstand`,
`specialty_fireproof`, `specialty_flakjacket`, `specialty_flashprotection`,
`specialty_gpsjammer`, `specialty_grenadepulldeath`, `specialty_healthregen`,
`specialty_holdbreath`, `specialty_immunecounteruav`, `specialty_immuneemp`,
`specialty_immunemms`, `specialty_immunenvthermal`,
`specialty_immunerangefinder`, `specialty_killstreak`,
`specialty_longersprint`, `specialty_loudenemies`, `specialty_marksman`,
`specialty_movefaster`, `specialty_nokillstreakreticle`,
`specialty_nomotionsensor`, `specialty_noname`, `specialty_nottargetedbyai`,
`specialty_nottargetedbyairsupport`, `specialty_nottargettedbysentry`,
`specialty_pin_back`, `specialty_pistoldeath`,
`specialty_proximityprotection`, `specialty_quickrevive`,
`specialty_quieter`, `specialty_reconnaissance`, `specialty_rof`,
`specialty_scavenger`, `specialty_shellshock`, `specialty_showenemyequipment`,
`specialty_showonradar`, `specialty_sprintrecovery`, `specialty_stalker`,
`specialty_stunprotection`, `specialty_twogrenades`,
`specialty_twoprimaries`, `specialty_unlimitedsprint`.

First 40 hits with offsets:

| file | offset | string |
|---|---|---|
| mp | 18642792 | `Set to true if the dogs should attack players with 'specialty_nottargetedbyai'` |
| mp | 18642896 | `Set to true if the blackbird should show players with 'specialty_gpsjammer'` |
| mp | 18643288 | `Minimum speed a player must be moving for gpsjammer to protect them from UAV sweeps.  Based on player speed used in g_speed (I believe this is units/sec).  If 0, player will always be protected from UAV sweeps with this specialty.` |
| mp | 18643552 | `Minimum distance a player must have moved in a time period for gpsjammer to protect them from UAV sweeps.  If 0, player will always be protected from UAV sweeps with this specialty.` |
| mp | 18644248 | `Minimum speed a player must be moving for nottargetedbyai to protect them from AI controlled killstreaks. If 0, player will always be protected from AI controlled killstreaks with this specialty.` |
| mp | 19729672 | `specialty` |
| mp | 19769503 | `specialty_noname` |
| mp | 19784492 | `specialty_fastads` |
| mp | 19791734 | `specialty_stalker` |
| mp | 19792616 | `specialty_quieter` |
| mp | 19799537 | `specialty_pin_back` |
| mp | 19804975 | `specialty_deadshot` |
| mp | 19805203 | `specialty_marksman` |
| mp | 19807977 | `specialty_fasttoss` |
| mp | 19816719 | `specialty_immuneemp` |
| mp | 19817659 | `specialty_scavenger` |
| mp | 19822399 | `specialty_extraammo` |
| mp | 19826339 | `specialty_gpsjammer` |
| mp | 19826479 | `specialty_armorvest` |
| mp | 19828259 | `specialty_immunemms` |
| mp | 19830659 | `specialty_fireproof` |
| mp | 19834370 | `specialty_killstreak` |
| mp | 19834412 | `specialty_flakjacket` |
| mp | 19834832 | `specialty_fallheight` |
| mp | 19836053 | `specialty_holdbreath` |
| mp | 19839035 | `specialty_fastreload` |
| mp | 19841366 | `specialty_finalstand` |
| mp | 19844501 | `specialty_shellshock` |
| mp | 19847297 | `specialty_fastmantle` |
| mp | 19853378 | `specialty_movefaster` |
| mp | 19856107 | `specialty_showonradar` |
| mp | 19858131 | `specialty_twogrenades` |
| mp | 19860133 | `specialty_quickrevive` |
| mp | 19862447 | `specialty_loudenemies` |
| mp | 19867421 | `specialty_pistoldeath` |
| mp | 19871429 | `specialty_healthregen` |
| mp | 19875853 | `specialty_longersprint` |
| mp | 19879329 | `specialty_bulletdamage` |
| mp | 19880365 | `specialty_bulletflinch` |
| mp | 19882367 | `specialty_twoprimaries` |

*464 hits total; first 40 shown. Full table: `/home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/specialty.txt` (unique names are listed in §4.3).*

Negative checks: `specialty<...>zombie` / `zombie<...>specialty` / `hudperk`:
**0 hits** in all 21 dumps.

### 4.4 `/sdcard` paths

- `/sdcard`: **0 hits**. `sdcard` (any case): **0 hits**.
- No literal game-root path (`pluto`, `/Emu`, `t6_full`, `games/`) in any dump
  (the `Emu|pluto|games.t6|storage` grep only returns DXVK Vulkan-feature
  noise and unrelated symbols).
- Path resolution surface that does exist: symbol
  `t6android::resolve_game_path` (`t6android`, §2.1); Java classes
  `T6GameData`, `T6FolderReader`, `T6TreeAccess`, `T6SafStore`, `T6Config`
  (`dex3` type list at offset 348005); string `EXTERNAL_STORAGE` (`dex3`
  262539); engine-side relative roots `raw\`, `usermaps\`, `%s\mods\%s`,
  `%s\zone\%s\`, `%s\images`, `%s\raw\images` (§5).

### 4.5 LUI/UI (`ui_mp`, `ui/`, `lua`, `rawfile`)

Pattern `ui_mp` (files, dirs and `lui_mp_*` symbols):

| file | offset | string |
|---|---|---|
| mp | 18758136 | `ui_mp/code.txt` |
| mp | 18777920 | `ui_mp/hud_hardcore.txt` |
| mp | 18777944 | `ui_mp/hud_spectator.txt` |
| mp | 18777968 | `ui_mp/hud.txt` |
| mp | 18777992 | `ui_mp/hud_zombies.txt` |
| mp | 18778016 | `ui_mp/hud_%s.txt` |
| mp | 18778040 | `ui_mp/hud_popups.txt` |
| mp | 18778064 | `ui_mp/hud_demo.txt` |
| mp | 18932240 | `ui_mp` |
| mp | 18943864 | `ui_mp` |
| mp | 19288632 | `ui_mp/` |
| mp | 19703956 | `ui_mp` |
| mp | 19709167 | `ui_mp/` |
| mp | 19810884 | `ui_mp/scriptmenus/` |
| mp | 20527904 | `ui_mp/code.txt` |
| mp | 24518375 | `ui_mp` |
| mp | 24518381 | `ui_mp/` |
| mp | 24518388 | `ui_mp/scriptmenus/` |
| mp | 24803320 | `ui_mp` |
| mp | 24931248 | `ui_mp/t6/mainmenu.lua` |
| mp | 24931352 | `ui_mp/t6/zombie/basezombie.lua` |
| mp | 24931384 | `ui_mp/t6/zombie/gameglobezombie.lua` |
| mp | 24931424 | `ui_mp/t6/zombie/selectstartloczombie.lua` |
| mp | 24931472 | `ui_mp/t6/hud/loading.lua` |
| mp | 24931504 | `ui_mp/t6/hud/scorebottomleft.lua` |
| mp | 24931544 | `ui_mp/t6/menus/caccamomenu.lua` |
| mp | 24932480 | `ui_mp/?.lua; ui/?.lua;` |
| mp | 25198760 | `ui_mp/t6/indexserverbrowser.lua` |
| mp | 25198824 | `ui_mp/t6/unboundpcserverlist.lua` |
| mp | 25214648 | `ui_mp/t6/nxcontrols.lua` |
| mp | 28455742 | `_ZL24lui_mp_expr_dvar_operandP20LUI_CoD_OperandStackPPK16LUI_CoD_DvarView` |
| mp | 28559255 | `_ZL31lui_mp_LiveElite_IsEnabled_descv` |
| mp | 29049117 | `_ZL34lui_mps_GetClassSetIndexState_descP10ddlState_t` |
| mp | 29049170 | `_ZL30lui_mps_GetClassSetsState_descP10ddlState_t` |
| mp | 29717118 | `_ZL34lui_mps_LiveEliteGetStatValue_descij` |
| mp | 29788458 | `_ZL27lui_mps_CopyToClassSet_desciPK7CACRootP10ddlState_ti` |
| mp | 29788516 | `_ZL29lui_mps_CopyFromClassSet_desciPK7CACRootP10ddlState_ti` |
| mp | 29836850 | `_ZL16lui_mp_expr_pushP20LUI_CoD_OperandStackii` |
| mp | 29851514 | `_ZL23lui_mps_GetCACRoot_descii` |
| mp | 29868446 | `_ZL17lui_mps_tointegerP9lua_Statei` |
| mp | 29868481 | `_ZL16lui_mp_tointegerP9lua_Statei` |
| mp | 29868690 | `_ZL16lui_mps_isnumberP9lua_Statei` |
| mp | 29869012 | `_ZL18lui_mp_pushbooleanP9lua_Statei` |
| mp | 29869481 | `_ZL11lui_mps_argP9lua_Statei` |
| mp | 29869510 | `_ZL10lui_mp_argP9lua_Statei` |
| mp | 29869868 | `_ZL16lui_mps_tostringP9lua_Statei` |
| mp | 29869902 | `_ZL15lui_mp_tostringP9lua_Statei` |
| mp | 29870442 | `_ZL19lui_mps_MTXArg_descP9lua_Statei` |
| mp | 29876811 | `_ZL34lui_mp_Party_IsRunningInParty_desci` |
| mp | 29877052 | `_ZL34lui_mp_BG_EmblemsIsAnyIconNew_desci` |
| mp | 29877093 | `_ZL27lui_mp_Party_AreWeHost_desci` |
| mp | 29877369 | `_ZL24lui_mps_SkipMTXItem_desci` |
| mp | 29877523 | `_ZL27lui_mp_Party_IsRunning_desci` |
| mp | 29877711 | `_ZL25lui_mps_MTXAvailable_desci` |
| mp | 29877907 | `_ZL32lui_mp_ReturnFalse_0042e800_desci` |
| mp | 30133884 | `_ZL18lui_mps_pushnumberP9lua_Statef` |
| mp | 30133920 | `_ZL17lui_mp_pushnumberP9lua_Statef` |
| mp | 30178887 | `_ZL14lui_mp_pushnilP9lua_State` |
| mp | 30180318 | `_ZL19lui_mp_onenumberargP9lua_State` |
| mp | 30370933 | `_ZL35lui_mp_SystemNeedsUpdateByName_desciPKc` |
| mp | 30373176 | `_ZL29lui_mps_MTXIndexFromName_descPKc` |
| mp | 30431132 | `_ZL19lui_mps_pushbooleanP9lua_Stateb` |
| mp | 30946190 | `___C__0P_CHPHLHIH_ui_mp_1code_4txt__AA_` |
| mp | 31170474 | `___C__05HNKOOJGD_ui_mp__AA_` |
| mp | 31861640 | `___C__0BD_NKKOCOAO_ui_mp_1scriptmenus_1__AA_` |
| mp | 31861959 | `___C__06MGNKKGGG_ui_mp_1__AA_` |
| t6gsc | 481156 | `ui_mpTheaterEnabled` |
| t6gsc | 491058 | `ui_mpWagerMatchEnabled` |
| t6host | 814155 | `ui_mpTheaterEnabled` |
| t6host | 833204 | `ui_mpWagerMatchEnabled` |
| zm | 18776632 | `ui_mp/code.txt` |
| zm | 18796416 | `ui_mp/hud_hardcore.txt` |
| zm | 18796440 | `ui_mp/hud_spectator.txt` |
| zm | 18796464 | `ui_mp/hud.txt` |
| zm | 18796488 | `ui_mp/hud_zombies.txt` |
| zm | 18796512 | `ui_mp/hud_%s.txt` |
| zm | 18796536 | `ui_mp/hud_popups.txt` |
| zm | 18796560 | `ui_mp/hud_demo.txt` |
| zm | 18950736 | `ui_mp` |
| zm | 18962360 | `ui_mp` |
| zm | 19307128 | `ui_mp/` |
| zm | 19722452 | `ui_mp` |
| zm | 19727663 | `ui_mp/` |
| zm | 19829380 | `ui_mp/scriptmenus/` |
| zm | 20546400 | `ui_mp/code.txt` |
| zm | 24536871 | `ui_mp` |
| zm | 24536877 | `ui_mp/` |
| zm | 24536884 | `ui_mp/scriptmenus/` |
| zm | 24822144 | `ui_mp` |
| zm | 24951192 | `ui_mp/t6/mainmenu.lua` |
| zm | 24951296 | `ui_mp/t6/zombie/basezombie.lua` |
| zm | 24951328 | `ui_mp/t6/zombie/gameglobezombie.lua` |
| zm | 24951368 | `ui_mp/t6/zombie/selectstartloczombie.lua` |
| zm | 24951416 | `ui_mp/t6/hud/loading.lua` |
| zm | 24951448 | `ui_mp/t6/hud/scorebottomleft.lua` |
| zm | 24951488 | `ui_mp/t6/menus/caccamomenu.lua` |
| zm | 24952424 | `ui_mp/?.lua; ui/?.lua;` |
| zm | 25219920 | `ui_mp/t6/indexserverbrowser.lua` |
| zm | 25219984 | `ui_mp/t6/unboundpcserverlist.lua` |
| zm | 25235808 | `ui_mp/t6/nxcontrols.lua` |
| zm | 28476378 | `_ZL24lui_mp_expr_dvar_operandP20LUI_CoD_OperandStackPPK16LUI_CoD_DvarView` |
| zm | 28579899 | `_ZL31lui_mp_LiveElite_IsEnabled_descv` |
| zm | 29069980 | `_ZL34lui_mps_GetClassSetIndexState_descP10ddlState_t` |
| zm | 29070033 | `_ZL30lui_mps_GetClassSetsState_descP10ddlState_t` |
| zm | 29738446 | `_ZL34lui_mps_LiveEliteGetStatValue_descij` |
| zm | 29809786 | `_ZL27lui_mps_CopyToClassSet_desciPK7CACRootP10ddlState_ti` |
| zm | 29809844 | `_ZL29lui_mps_CopyFromClassSet_desciPK7CACRootP10ddlState_ti` |
| zm | 29858178 | `_ZL16lui_mp_expr_pushP20LUI_CoD_OperandStackii` |
| zm | 29872937 | `_ZL23lui_mps_GetCACRoot_descii` |
| zm | 29889889 | `_ZL17lui_mps_tointegerP9lua_Statei` |
| zm | 29889924 | `_ZL16lui_mp_tointegerP9lua_Statei` |
| zm | 29890133 | `_ZL16lui_mps_isnumberP9lua_Statei` |
| zm | 29890497 | `_ZL18lui_mp_pushbooleanP9lua_Statei` |
| zm | 29890966 | `_ZL11lui_mps_argP9lua_Statei` |
| zm | 29890995 | `_ZL10lui_mp_argP9lua_Statei` |
| zm | 29891353 | `_ZL16lui_mps_tostringP9lua_Statei` |
| zm | 29891387 | `_ZL15lui_mp_tostringP9lua_Statei` |
| zm | 29891927 | `_ZL19lui_mps_MTXArg_descP9lua_Statei` |
| zm | 29898296 | `_ZL34lui_mp_Party_IsRunningInParty_desci` |
| zm | 29898537 | `_ZL34lui_mp_BG_EmblemsIsAnyIconNew_desci` |
| zm | 29898578 | `_ZL27lui_mp_Party_AreWeHost_desci` |
| zm | 29898854 | `_ZL24lui_mps_SkipMTXItem_desci` |
| zm | 29899008 | `_ZL27lui_mp_Party_IsRunning_desci` |
| zm | 29899196 | `_ZL25lui_mps_MTXAvailable_desci` |
| zm | 29899392 | `_ZL32lui_mp_ReturnFalse_0042e800_desci` |
| zm | 30155453 | `_ZL18lui_mps_pushnumberP9lua_Statef` |
| zm | 30155489 | `_ZL17lui_mp_pushnumberP9lua_Statef` |
| zm | 30200576 | `_ZL14lui_mp_pushnilP9lua_State` |
| zm | 30202007 | `_ZL19lui_mp_onenumberargP9lua_State` |
| zm | 30393155 | `_ZL35lui_mp_SystemNeedsUpdateByName_desciPKc` |
| zm | 30395555 | `_ZL29lui_mps_MTXIndexFromName_descPKc` |
| zm | 30453558 | `_ZL19lui_mps_pushbooleanP9lua_Stateb` |
| zm | 30968616 | `___C__0P_CHPHLHIH_ui_mp_1code_4txt__AA_` |
| zm | 31192900 | `___C__05HNKOOJGD_ui_mp__AA_` |
| zm | 31884066 | `___C__0BD_NKKOCOAO_ui_mp_1scriptmenus_1__AA_` |
| zm | 31884385 | `___C__06MGNKKGGG_ui_mp_1__AA_` |

*136 hits. Source dump: `/home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/ui_mp.txt`.*

Pattern `ui/`:

| file | offset | string |
|---|---|---|
| mp | 19744028 | `ui/default.menu` |
| mp | 24920752 | `-- PC (NOT RETAIL, MestreTM 92df5b9): the modern main menu wraps the factory above (ui/t6/modernmenu.lua).` |
| mp | 24931224 | `ui/t6/options.lua` |
| mp | 24931272 | `ui/t6/menus/serverbrowserpopup.lua` |
| mp | 24931312 | `ui/t6/menus/privatelocalgamelobby.lua` |
| mp | 24931576 | `ui/t6/menus/systeminfomenu.lua` |
| mp | 24931608 | `ui/t6/unboundmods.lua` |
| mp | 24931632 | `ui/t6/modernmenu.lua` |
| mp | 24931656 | `ui/t6/mods.lua` |
| mp | 24931672 | `ui/t6/t6rsystemlink.lua` |
| mp | 24932480 | `ui_mp/?.lua; ui/?.lua;` |
| mp | 24996411 | `-- Generated by tools/lui/server_browser/extract_wiiu_widget.py; data comes from` |
| mp | 25110845 | `-- The ONLINE lobby: retail's own MainLobby (ui/t6/mainlobby.lua), opened as retail's` |
| mp | 25198792 | `ui/t6/indexserverbrowser.lua` |
| mp | 25198864 | `ui/t6/unboundpcserverlist.lua` |
| mp | 25214672 | `ui/t6/nxcontrols.lua` |
| zm | 19762524 | `ui/default.menu` |
| zm | 24940696 | `-- PC (NOT RETAIL, MestreTM 92df5b9): the modern main menu wraps the factory above (ui/t6/modernmenu.lua).` |
| zm | 24951168 | `ui/t6/options.lua` |
| zm | 24951216 | `ui/t6/menus/serverbrowserpopup.lua` |
| zm | 24951256 | `ui/t6/menus/privatelocalgamelobby.lua` |
| zm | 24951520 | `ui/t6/menus/systeminfomenu.lua` |
| zm | 24951552 | `ui/t6/unboundmods.lua` |
| zm | 24951576 | `ui/t6/modernmenu.lua` |
| zm | 24951600 | `ui/t6/mods.lua` |
| zm | 24951616 | `ui/t6/t6rsystemlink.lua` |
| zm | 24952424 | `ui_mp/?.lua; ui/?.lua;` |
| zm | 25017571 | `-- Generated by tools/lui/server_browser/extract_wiiu_widget.py; data comes from` |
| zm | 25132005 | `-- The ONLINE lobby: retail's own MainLobby (ui/t6/mainlobby.lua), opened as retail's` |
| zm | 25219952 | `ui/t6/indexserverbrowser.lua` |
| zm | 25220024 | `ui/t6/unboundpcserverlist.lua` |
| zm | 25235832 | `ui/t6/nxcontrols.lua` |

*32 hits. Source dump: `/home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/ui_dir.txt`.*

Pattern `lua` (word): 1227 hits, **only** in the two guest ELFs (`zm` 617,
`mp` 610) — HKS engine API (`hks_*`, `lua_State`, bytecode readers) plus the
LUI loader strings quoted in §5.4. Full dump `greps/lua_word.txt`.
`rawfile` hits are in §4.3.

### 4.6 Version / changelog texts (`2.3`, `Beta`, `changelog`, `readme`)

Pattern `2.3` (mostly zlib `1.2.3` noise + the two launcher strings):

| file | offset | string |
|---|---|---|
| dex3 | 260984 | `Beta 2.3` |
| dex3 | 345897 | `3update: launcher atualizado para Beta 2.3; reaberto` |
| mp | 25257720 | `UPSTREAM_ZLIB: 1.2.3 raw-deflate adapter active` |
| mp | 25257776 | `1.2.3` |
| mp | 25257784 | `1.2.3` |
| mp | 25265984 | ` deflate 1.2.3 Copyright 1995-2005 Jean-loup Gailly ` |
| mp | 25266040 | `1.2.3` |
| mp | 25271360 | ` inflate 1.2.3 Copyright 1995-2005 Mark Adler ` |
| mp | 25274288 | `1.2.3` |
| mp | 25274448 | `1.2.3` |
| t6host | 990845 | `Microsoft (R) HLSL Shader Compiler 9.29.952.3111` |
| t6host | 1003661 | `Microsoft (R) HLSL Shader Compiler 9.29.952.3111` |
| zm | 25278872 | `UPSTREAM_ZLIB: 1.2.3 raw-deflate adapter active` |
| zm | 25278928 | `1.2.3` |
| zm | 25278936 | `1.2.3` |
| zm | 25287136 | ` deflate 1.2.3 Copyright 1995-2005 Jean-loup Gailly ` |
| zm | 25287192 | `1.2.3` |
| zm | 25292512 | ` inflate 1.2.3 Copyright 1995-2005 Mark Adler ` |
| zm | 25295440 | `1.2.3` |
| zm | 25295600 | `1.2.3` |

*20 hits. Source dump: `/home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/ver23.txt`.*

Pattern `Beta`: 61 hits (full dump `greps/beta.txt`); the version-relevant
ones are `Beta 2.3` (`dex3` 260984) and `3update: launcher atualizado para
Beta 2.3; reaberto` (`dex3` 345897) above, plus `IsBetaBuild` (`zm` 24995424,
`mp` 24974888). The rest is `skill_scoreBeta` / `MP_BETACLOSED` engine noise.

Pattern `changelog`: **0 hits** in all 21 dumps.

Pattern `readme` (the mod doc names, `zm` 25260920/25260928/25260944):

| file | offset | string |
|---|---|---|
| mp | 19218264 | `Getting changed availableMapPackFlags in Party_ReadMember. availableMapPackFlags: %i New availableMapPackFlags: %i` |
| mp | 20440623 | `Getting changed availableMapPackFlags in Party_ReadMember. availableMapPackFlags: %i New availableMapPackFlags: %i` |
| mp | 23910918 | `Getting changed availableMapPackFlags in Party_ReadMember. availableMapPackFlags: %i New availableMapPackFlags: %i` |
| mp | 25239760 | `readme` |
| mp | 25239768 | `readme.txt` |
| mp | 25239784 | `readme.md` |
| mp | 30262615 | `_Z45LiveStorage_FileShare_ReadMetaDataByIDSuccessP10TaskRecord` |
| mp | 30268174 | `_Z45LiveStorage_FileShare_ReadMetaDataByIDFailureP10TaskRecord` |
| mp | 30280519 | `_Z21Party_ReadMemberFieldP11PartyMemberP5msg_tP10PartyField` |
| mp | 30415042 | `_Z16Party_ReadMemberP11PartyMemberP5msg_tb` |
| sdl | 270651 | `type == k_eWiiInputReportIDs_Acknowledge \|\| type == k_eWiiInputReportIDs_ReadMemory` |
| zm | 19236760 | `Getting changed availableMapPackFlags in Party_ReadMember. availableMapPackFlags: %i New availableMapPackFlags: %i` |
| zm | 20459119 | `Getting changed availableMapPackFlags in Party_ReadMember. availableMapPackFlags: %i New availableMapPackFlags: %i` |
| zm | 23929414 | `Getting changed availableMapPackFlags in Party_ReadMember. availableMapPackFlags: %i New availableMapPackFlags: %i` |
| zm | 25260920 | `readme` |
| zm | 25260928 | `readme.txt` |
| zm | 25260944 | `readme.md` |
| zm | 30284682 | `_Z45LiveStorage_FileShare_ReadMetaDataByIDSuccessP10TaskRecord` |
| zm | 30290241 | `_Z45LiveStorage_FileShare_ReadMetaDataByIDFailureP10TaskRecord` |
| zm | 30302625 | `_Z21Party_ReadMemberFieldP11PartyMemberP5msg_tP10PartyField` |
| zm | 30437421 | `_Z16Party_ReadMemberP11PartyMemberP5msg_tb` |

*21 hits. Source dump: `/home/elo/.hermes/evidence/t6requiem-2.3-apk/greps/readme.txt`.*

Update/version plumbing in `dex3` (all offsets in `strings/classes3.dex.strings.txt`):

| offset | string |
|---|---|
| 311852 | `gsc tool: ` |
| 311864 | `guest` |
| 311871 | `guest.update` |
| 311885 | `guest/` |
| 311893 | `guest/engine_diag.request` |
| 311920 | `guest/guest_images.properties` |
| 312009 | `guest_images.properties` |
| 312034 | `guest_images.update.list` |
| 312060 | `guest_images.update.properties` |
| 312092 | `guest_stage` |
| 313461 | `3https://t6requiem-update.soldadoghostzm.workers.dev` |
| 313514 | `=https://t6requiem-update.soldadoghostzm.workers.dev/v1/public` |
| 313577 | `Dhttps://t6requiem-update.soldadoghostzm.workers.dev/v1/public/asset/` |
| 313647 | `Khttps://t6requiem-update.soldadoghostzm.workers.dev/v1/public/kennel/asset/` |
| 313724 | `Phttps://t6requiem-update.soldadoghostzm.workers.dev/v1/public/kennel/kennel.json` |
| 313806 | `Jhttps://t6requiem-update.soldadoghostzm.workers.dev/v1/public/version.json` |
| 342660 | `t6-update` |
| 342672 | `t6-update-check` |
| 345741 | `update-source.zip` |
| 345866 | `update: apk=` |
| 346270 | `update_reopen.marker` |
| 294521 | `T6_UPDATE_CHANNEL` |
| 294540 | `T6_UPDATE_CHANNEL_KEY` |
| 294563 | `T6_UPDATE_URL` |
| 294115 | `T6Requiem source update` |

(Leading `3`, `=`, `D`, `K`, `P`, `J` on URL rows are the string-pool length
prefixes described in §0.) `arsc` also carries `Project Kennel content`
(25125), `Project Kennel: Installed` (25150), `Project Kennel: Not installed`
(25178), `Project Kennel: checking` (25210).

## 5. Loader context windows (zm, verbatim)

Quoted neighborhoods of `assets/guest/t6zm_guest.elf` (offsets are into the
ELF). The `mp` twin holds the same strings at lower offsets (delta grows
along the file: 18 496 at `scripts/` (`zm` 18967368 / `mp` 18948872), 19 936 at
`%s/images/%s.iwi`, 21 152 at `readme`). Files:
`greps/ctx-zm-*.txt`.

### 5.1 Script VM + mod script loader (`greps/ctx-zm-scriptsblock.txt`, range 18966300–18970100)

```
18966312  	file '%s', line %d :: %s
18966360  .csc
18966368  .gsc
18966376  [mods/csc]
18966392  [mods]
18966408  not a compiled T6 GSC object
18966440  corrupt object header
18966464  #include %s: the game has no such script
18966512  animtrees/
18966528  .atr
18966536  #using_animtree %s: no loaded zone has %s (is the mod's mod.ff or mod_patch.ff missing?)
18966632  corrupt import table
18966656  %s::%s: the game has no script %s
18966696  %s() needs at least %d arguments, called with %u
18966752  %s: unknown import kind %u
18966784  [mods] %s(): not a builtin of this game, the call does nothing
18966864  unresolved %s%s%s (%u arguments): not a builtin of this game and not in the included scripts (Plutonium-only function?)
18966984  raw\
18967000  usermaps\
18967016  %s\*
18967024  %s\%s
18967032  %sscripts\%s%s%s%s
18967056  %smaps
18967072  %s more than %d scripts; ignoring %s%s
18967112  %s %s: skipped, %s already loaded from %s
18967160  %s %s: could not read the file
18967192  %s %s: this is GSC source, not a compiled script. Compile it first: gsc-tool -m comp -g t6 -s pc %s
18967296  %s %s: GSC source that did not compile (see the [scripts] lines)
18967368  scripts/
18967392  %s more than %d scripts; ignoring zone script %s
18967448  zone script 
18967464  net_matchmaking_playlist
18967496  %s custom scripts disabled for matchmaking
18967560  %s %d autoexec script(s) found for %s / %s
18967608  %s %s: NOT loaded: %s
18967632  %s %s: NOT loaded: link failed (see the errors above)
18967688  main
18967696  init
18967720  %s loaded %s as %s (main %s, init %s)
18967760  %s %d of %d script(s) loaded
18967792  %s detour entered: %s
18967816   +%u
18967824  Internal script stack overflow
18967864  %s replacefunc: %s is not the code of a loaded script; ignored
18967928  %s replacefunc: %s -> %s would detour into itself; ignored
18967992  %s replacefunc %s -> %s (replaces an earlier detour)
18968048  %s replacefunc %s -> %s ignored: already detoured with priority %d
18968120  function already patched
18968152  too many detours
18968176  %s replacefunc %s -> %s ignored: %s
18968216  %s replacefunc %s -> %s
18968256  [mods] say "%s": script system not active (timeArrayId %u, error "%s")
18968328   (hidden from the chat)
18968352  [mods] level notify say: "%s" from client %d%s
18968408  replacefunc
18968424  getfunction
18968440  getfunctionname
18968456  getdetour
18968472  disabledetouronce
18968496  cmdexec
18968504  isdedicated
18968520  setclientdvar
18968536  setclientdvars
18968552  tell
18968560  getlinkednodes
18968576  botmeleeparams
18968592  botclearmeleeparams
18968616  botmovementoverride
18968640  botclearmovementoverride
18968672  botbuttonoverride
18968696  botclearbuttonoverride
18968720  botclearbuttonoverrides
18968744  botclearoverrides
18968768  botweaponoverride
18968792  botclearweaponoverride
18968816  botaimoverride
18968832  botclearaimoverride
18968856  mapname
18968864  search path
18968880  source text and no compiler is installed
18968928  did not compile (see the [scripts] lines)
18968976  [mods] %s (%s): %s
18969000  in no zone, loaded from the
18969032  replaced by
18969048  [mods] %s: %s %s (%d bytes)
18969080  [mods] %s: a loose file, but not entity text; the map's own entities stay
18969160  [mods] %s: entities from the loose file (%d chars, the map's own had %d)
18969248  [fx] retail effect range full (%d); extra ids from %d
18969312  [fx] extra effect %d: %s
18969368  [iwd] %s: not a zip file (no central directory)
18969424  [iwd] open #%ld %s (%s)
18969464  %s\*.iwd
18969480  %s\%s
18969488  [iwd] %s/%s: %d files
18969528  Server
18969536  Client
18969544  ******* %s script compile error *******
18969592  %s: 
18969601   %s script compile error
18969629  %s(%d):
18969641  (see console for details)
18969680  ************************************
18969721   %s script compile error
18969752  (see console for details)
18969793  %s script compile error
18969823  (see console for details)
18969864  client
18969872  server
18969880  script_errors
18969896  script_callstack
18969921  ******* script runtime error *******
18969961  ******* Call stack *******
18969992  <ERROR>
18970001  %s script runtime error
18970025  %s%s%s
18970032  %s:%d
18970040  <frozen thread>
18970064  <removed thread>
18970088  	file '%s', line %d :: %s
```

### 5.2 Mod content: frontend materials + images + gsc-tool (`greps/ctx-zm-images-tool.txt`, range 24837200–24839620)

```
24837208  [content] %s of mod %s from its saved copy (%d rows)
24837264  %s\mods\%s\zm_*.ff
24837288  _patch
24837296  "name"
24837304  %s\mods\%s\*.iwd
24837328  .gsc
24837336  add_gametype
24837352  add_gameloc
24837368  [content] %s: game mode %s at %s, from %s
24837416  ZMGLOBE_
24837432  _DESC
24837440  Custom map from a mod, added automatically.
24837504  _CAPS
24837512  _LOC
24837528  zombie_
24837536  %s\usermaps\%s\%s.ff
24837560  [content] %s: in the mod's map table, but no %s.ff is installed; left off the globe
24837648  maxnum_map
24837664  zm_transit
24837680  menu_zm_map_signpost_transit
24837712  [content] %s: already in the map table
24837752  ZMGLOBE_%s
24837768  ZMGLOBE_%s_DESC
24837800  menu_zm_map_signpost
24837824  compass_overlay_map_transit
24837856  SMALL
24837888  ZMUI_CDC_SHORT
24837904  ZMUI_CIA_SHORT
24837920  faction_cdc
24837936  faction_cia
24837984  ZMGLOBE_%s_CAPS
24838000  ZMGLOBE_%s_LOC
24838016  menu_zm_map_nuked_blit_nuked
24838088  left
24838096  zclassic
24838112  maxnum_startloc
24838128  startloc_gamemode_map
24838152  [content] %s: rows added for the mod's custom map (now %d rows), name '%s'
24838232  [content] saved %s of mod %s for the frontend (%d rows)
24838296  .iwi
24838304  images/
24838312  %s\mods\%s\images\*.iwi
24838352  zombie
24838360  transit
24838368  white
24838376  [content] material %s: no usable stock material to copy (%s)
24838440  [content] %s: image %s did not load
24838480  menu_
24838488  loadscreen_
24838504  menu_%s_map
24838520  menu_zm_transit_map
24838544  menu_%s_map_blur
24838568  menu_zm_transit_map_blur
24838600  [content] mod %s: %d images for its missing frontend materials
24838664  [content] material %s: none of the mod's %d images matches
24838728  [content] material %s built from the mod's image %s
24838800  gsc-tool 1.6.2 t6 pc / fixups 4
24838832  0123456789abcdef
24838856  %s\gsc-tool.exe
24838872  %s\tools\gsc-tool.exe
24838896  %s\tools\gsc-tool\gsc-tool.exe
24838928  %s\..\..\tools\gsc-tool\gsc-tool.exe
24838968  ERROR
24838976  [scripts] %s: %s
24839000  [scripts] gsc-tool: %s
24839040  %s\raw
24839047  %s%s%s
24839064  not compiled
24839080  [scripts] %s: NOT compiled (left as source; scripts using it will not link)
24839160  .csc
24839184  maps/mp/gametypes_zm/
24839208  rungametypemain
24839232  mod_load
24839248  mod_patch
24839264  mod_replaced/%s
24839280  [scripts] %s: the mod's copy does not run the map's setup (%s); keeping the game's
24839368  [scripts] zone %s: %d of %d source script(s) compiled
24839440  [client] script builtin '%s': max_args %d -> %d
24839496  [client] WARNING: script builtin '%s' not found; arg limit not patched
24839568  canplayerplaceturret
24839592  playsoundontag
24839616  expand 32-byte k
```

### 5.3 Client image overrides / IWI (`greps/ctx-zm-images2.txt`, range 24957100–24958500)

```
24957136  no free ipak slots loading pak %s with %d index entries
24957208  %s\zone\%s\
24957224  base
24957240  %s%s
24957248  .iwi
24957256  %s%s%s
24957264  [client] image override: %s (mod %s)
24957304  menu
24957312  images/
24957320  [menu.ff] %s: no such image, skipped
24957360  [menu.ff] %s: belongs to zone '%s', which is not a menu zone, skipped
24957432  [menu.ff] %s: not a loaded 2D image, skipped
24957480  [menu.ff] %s: truncated IWI, skipped
24957520  [menu.ff] %s: not an IWI (version 27), skipped
24957568  [menu.ff] %s: %dx%d, the game's image is %dx%d, skipped
24957632  [menu.ff] %s: IWI size does not match, skipped
24957680  [menu.ff] %s: replaced (%dx%d, zone '%s')
24957728  [menu.ff] %d menu image(s) replaced
24957768  %s\images
24957784  %s\raw\images
24957800   images\
24957824   raw\images\
24957840  [client] image overrides from%s%s
24957880  %s\images\%s.iwi
24957904  %s\raw\images\%s.iwi
24957928  ERROR: image '%s' is not a usable IW image
24957976  [client] image override: %s
24958008  ERROR: filename '%s' too long
24958040  FS_FOpenFileReadCurrentThread for an unknown thread
24958096  ERROR: image '%s' is missing
24958128  ERROR: image '%s' is version %i but should be version %i
24958192  ERROR: image '%s' is truncated
24958224  ERROR: image '%s' is invalid. fileHeader.fileSizeForPicmip[0] != fileSize (%d != %d)
24958312  %s/images/%s.iwi
24958336  [content] images of usermap %s from its own folder (first: %s)
24958400  ERROR: image '%s' is not an IW image
24958448  name
24958464  desc
24958472  +set
24958480  FriendXuidToJoin
```

### 5.4 LUI / Lua loader (`greps/ctx-zm-luapath.txt`, range 24951600–24952480)

```
24951600  ui/t6/mods.lua
24951616  ui/t6/t6rsystemlink.lua
24951648  [client] LUI: 
24951664   = the System Link patch over the zone's copy
24951712   = the zone's original (Plutonium "OG" name)
24951760   = built-in (Plutonium module)
24951792   from the mod's files or raw\ (compiled)
24951840   from the mod's files or raw\ (source)
24951880  cannot read %s: file does not exist
24951920  BO2_LUA_DUMP
24951936  lua_dump/
24951960  [client] LUI: cannot load 
24952008  path
24952016  [client] hks Lua loader: no LuaFile asset for module '
24952080  preload
24952088  'package.preload' must be a table
24952128  preloader expects a function
24952161  	no C module '%s'
24952184  package.loaders
24952208  _LOADED
24952216  unable to load module "%s":%s
24952248  module
24952256  %s is not transcribed yet (t6mp %08x)
24952296  package.loadlib
24952312  package.seeall
24952328  require
24952336  loadlib
24952344  seeall
24952352  Lua loader
24952368  C loader
24952384  All-in-one loader
24952408  loaders
24952416  loaded
24952424  ui_mp/?.lua; ui/?.lua;
24952448  cpath
24952456  ?.dll;
24952464  aAcCdDlLpPsSuUwWxXzZ
```

### 5.5 Mod files / docs / download (`greps/ctx-zm-readme.txt`, range 25260700–25261570)

```
25260760  %s%s
25260784  could not read %s
25260808  cancelled
25260824   [MODDED]
25260840  %s\*
25260856  scripts
25260872  maps
25260880  .gsc
25260888  modload.txt
25260904  mod.json
25260920  readme
25260928  readme.txt
25260944  readme.md
25260960  license
25260968  license.txt
25260984  \mods
25260992  \content
25261008  %.*s\content\mods%s
25261032  no mod folder %s
25261056  more than %d mod files in %s
25261088  no mod files (.ff .ipak .iwd .sabl .sabs) in %s
25261136  the mod's file list is too long to send
25261176  %s %s %s
25261192  could not start a worker thread
25261224  %s %s 
25261240  could not reach the download host %s:%u
25261280  GET %smods/%s/%s HTTP/1.1
25261307  Host: %s:%u
25261320  User-Agent: T6-Rebuild-UNC
25261348  Accept-Encoding: identity
25261375  Connection: close
25261400  GET %smods/%s/%s HTTP/1.1
25261427  Host: %s
25261437  User-Agent: T6-Rebuild-UNC
25261465  Accept-Encoding: identity
25261492  Connection: close
25261520  could not send the download request
25261560  the web server's answer has no end of headers
```

## 6. Comparison with the previous extraction (presence/absence only)

The historical extraction `/tmp/opencode/t6/apk` (build 2.1.0-beta) is **absent
from this host at run time** (checked `/tmp`, `/home/elo`, `~/.hermes/evidence`).
So the comparison below is limited to the file names and digests recorded in
`research/RECON.md` §1.2 for `T6Requiem-2.1.0-beta.apk`. Presence/absence only,
no analysis.

| entry | 2.1.0-beta (RECON §1.2 record) | 2.3 (this run) |
|---|---|---|
| APK | présent — 34 901 125 B, sha256 `5f49507c…` | présent — 38 460 943 B, sha256 `a434d2f6…` (different) |
| `assets/guest/t6zm_guest.elf` | présent — 32 187 732 B, sha256 `6addeabe…` | présent — 32 592 620 B, sha256 `ea0004e4…` (different) |
| `assets/guest/t6mp_guest.elf` | présent — 32 178 212 B | présent — 32 570 196 B (different size) |
| `lib/arm64-v8a/*.so` (10 listed) | présent | présent (same 10) |
| `lib/arm64-v8a/libt6gsc.so` | absent de la liste §1.2 | **présent** (1 610 656 B) |
| `assets/dxvk/upstream-3.1.1/`, `assets/dxvk/legacy-1.9.2/` | présent | présent |
| `classes.dex`, `classes2.dex`, `classes3.dex` | présent | présent |
| `assets/guest/guest_images.properties` | non documenté §1.2 | présent |
| `res/` layouts, `resources.arsc`, `AndroidManifest.xml` | non documentés §1.2 (liste partielle « Observed contents ») | présents |
| strings `[scripts] …`, `[client] image override …`, `gsc-tool 1.6.2 …` | non comparables (extraction disparue) | présentes (§4–§5) |

## 7. Unverified

- **Load order and priorities** (`raw\`, `usermaps\`, `mods/`, zone scripts,
  autoexec): inferred only from adjacent strings in §5.1. No disassembly was
  done (out of scope for this card).
- **Mixed source+compiled scripts**: the strings (`this is GSC source…`,
  `NOT compiled (left as source; …)`, `[scripts] zone %s: %d of %d source
  script(s) compiled`) suggest both are handled, but the acceptance/refusal
  rules are not proven.
- **HUD perk materials via `images/`**: the build contains material-building
  strings limited to `menu_`, `loadscreen_`, `menu_%s_map` families (§5.2) and
  no `specialty_*_zombies` / `hudperk` string at all. Whether the image
  override path (§5.3) reaches HUD perk materials is NOT decided here.
- **`Recompiled multiplayer client` / `Recompiled zombies client`**, `Project
  Kennel`, the update endpoints (`t6requiem-update.soldadoghostzm.workers.dev`):
  strings only; no behavior was exercised (read-only run).
- **String-pool length prefix rule** (§0) is verified on one 51-byte case and
  consistent with the URL rows; not exhaustively proven per row.
- **Guest ELF architecture for 2.3** not re-measured this run (RECON §1.2
  describes 2.1.0 as AArch64 ELF32, symbols present). Only `strings`, `nm -D`
  on `.so`, and digests were run.
- **2.1.0 → 2.3 semantic diff**: impossible without the old extraction; §6 is
  name-level only.
- `resources.arsc` offsets are into the raw binary pool (`strings -t d`), not
  into decoded resource entries.

## 8. Handoff to card t_4a3775fa

What is proven here: binary identity, the full cited string surface of the 2.3
loader (scripts, images, LUI, gsc-tool), the compiler identity (gsc-tool 1.6.2
/ commit `6dc1aa37…`, `t6 pc` bytecode), and the negative results (no
`gscbin`, no `scriptdata/`, no `/sdcard`, no `changelog`, no
`specialty_*_zombies`).

What remains for the analysis card: the four questions of its body (load path
and priorities, `images/` material coverage incl. HUD perks, real LUI menu,
stability), using §5 windows as string anchors and REA on `zm`.

The 3 first commands are at the top of this file (§ preface): symbol map +
script-loader anchors, image/material anchors, LUI/Lua anchors. After each,
the next step is a REA xref of the quoted string in `zm` to reach the owning
function (`%sscripts\%s%s%s%s` @ 18967032; `[client] image override: %s (mod
%s)` @ 24957264; `ui_mp/?.lua; ui/?.lua;` @ 24952424).
