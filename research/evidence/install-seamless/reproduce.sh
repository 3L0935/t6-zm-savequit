#!/bin/sh
# Reproduce research/evidence/install-seamless/ from the public APK.
# No phone, no game launch. Outputs go to $TMPDIR/t6r23 (never the repo).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
w=${TMPDIR:-/tmp}/t6r23
mkdir -p "$w" && cd "$w"
curl -sL -o T6Requiem.apk \
  https://github.com/SoldadoGhost/T6Requiem-APK/releases/download/v2.3.0-beta/T6Requiem.apk
echo "a434d2f6fe7c48ad57c5341689f797190cbb4edb6f8d0b3d86aa681db0e1f1b9  T6Requiem.apk" | sha256sum -c
unzip -o -q T6Requiem.apk assets/guest/t6zm_guest.elf
echo "ea0004e48e55d75da037fd951726faf648a9a595f61ae3a8b05a84447ed0eeba  assets/guest/t6zm_guest.elf" | sha256sum -c
nm -nC assets/guest/t6zm_guest.elf > nm.txt
llvm-objdump -d --no-show-raw-insn assets/guest/t6zm_guest.elf > full.asm
# Function bodies cited in research/install-seamless.md:
for a in 0079dc98 009b0a68 00910a64 00655548 00655900 006559a8 0100b204 008fac30; do
  awk -v a="$a" '$0 ~ "^"a" <"{p=1;print;next} p&&/^[0-9a-f]+ </{exit} p' full.asm
done > bodies.asm
# Strings at the cited virtual addresses (vastr.py is next to this script):
python3 "$here/vastr.py" assets/guest/t6zm_guest.elf 0x17aef00 0x1214748 0x11ef670
