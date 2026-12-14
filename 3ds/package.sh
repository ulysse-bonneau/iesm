#!/bin/sh
# Package iesm.elf into a .cia (needs bannertool + makerom in PATH)
set -e
cd "$(dirname "$0")"
mkdir -p build

# HOME Menu caches icons per title+version, and Ariadne's updater compares AM title
# versions: bump the CIA version each tag (vMAJ.MIN.MIC -> major<<10 | minor<<4 | micro).
case "${GITHUB_REF_NAME:-}" in
  v*) V="${GITHUB_REF_NAME#v}" ;;
  *)  V=$(tr -d 'v \r\n' < ../VERSION) ;;
esac
MAJ=$(echo "$V" | cut -d. -f1); MIN=$(echo "$V" | cut -d. -f2); MIC=$(echo "$V" | cut -d. -f3)
bannertool makebanner -i assets/banner.png -a assets/audio.wav -o build/banner.bnr
bannertool makesmdh -s "IESM" -l "Inazuma Eleven Save Manager" \
    -p "ulysse-bonneau" -i assets/icon.png -o build/icon.icn
makerom -f cia -o iesm.cia -elf iesm.elf -rsf app.rsf \
    -banner build/banner.bnr -icon build/icon.icn -exefslogo -target t -major "$MAJ" -minor "$MIN" -micro "$MIC" \
    -DAPP_TITLE="IESM" -DAPP_PRODUCT_CODE="CTR-P-IESM" -DAPP_UNIQUE_ID=0xF9CE5
# makerom 0.19 drops the minor from the TMD title version (0.16.0 came out as 0):
# write the u16 ourselves, big-endian at TMD+0x1DC. The TMD signature is fake anyway.
VER=$(( MAJ * 1024 + MIN * 16 + MIC ))
u32() { od -An -tu4 -j "$1" -N4 iesm.cia | tr -d ' '; }
al() { echo $(( ($1 + 63) / 64 * 64 )); }
off=$(( $(al "$(u32 0)") + $(al "$(u32 8)") + $(al "$(u32 12)") + 0x1DC ))
printf "\\$(printf %03o $((VER >> 8)))\\$(printf %03o $((VER & 255)))" | dd of=iesm.cia bs=1 seek="$off" conv=notrunc status=none
echo "built iesm.cia"
