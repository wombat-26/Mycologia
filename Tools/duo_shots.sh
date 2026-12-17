#!/bin/zsh
# iPhone Duo App Store screenshots. Fold the simulator in Device Hub first, then:
#   Tools/duo_shots.sh inner   (open: inner display, 2853 x 2007)
#   Tools/duo_shots.sh outer   (closed: outer display, 1398 x 2034)
SIM=${SIM:-F64DA0F1-DA4A-41FD-A968-7B7226C99BD3}
MODE=$1; OUT=${OUT:-/tmp/bm/duo}; INNER=${INNER:-9746DED9-BA78-4702-9BC1-C04BB58C8FDD}; OUTER=${OUTER:-5A2CDF45-C1DD-49C4-8C66-86C9D0DE9147}  # framebuffer UUIDs from `simctl io <sim> enumerate`
DISPLAY_ID=$([ "$MODE" = inner ] && echo $INNER || echo $OUTER)
mkdir -p "$OUT/de" "$OUT/en"
xcrun simctl status_bar $SIM override --time "9:41" --batteryState charged --batteryLevel 100 --cellularMode active --cellularBars 4 --wifiBars 3
shot() { local L=$1 N=$2; shift 2
  xcrun simctl terminate $SIM de.wombat26.Mycologia >/dev/null 2>&1
  xcrun simctl launch $SIM de.wombat26.Mycologia -AppleLanguages "($L)" -AppleLocale "${L}_DE" "$@" >/dev/null
  sleep 6; xcrun simctl io $SIM screenshot --display=$DISPLAY_ID "$OUT/$L/4-iphone-duo-$N.png" >/dev/null 2>&1; }
for L in de en; do
  if [ "$MODE" = inner ]; then
    shot $L 1-inner-01-folio -skipCover YES -screenTab folio -screenVolume 1 -screenPage 12
    shot $L 1-inner-02-folio-wide -skipCover YES -screenTab folio -screenVolume 1 -screenPage 17
    shot $L 1-inner-03-sheet -skipCover YES -screenTab folio -screenSheet 12
    shot $L 1-inner-04-record -skipCover YES -screenTab folio -screenSheet 4 -screenExpand YES
    shot $L 1-inner-05-herbarium -skipCover YES -screenTab herbarium
    shot $L 1-inner-06-second-series -skipCover YES -screenTab folio -screenVolume 2 -screenPage 1
  else
    shot $L 2-outer-07-cover
    shot $L 2-outer-08-folio -skipCover YES -screenTab folio -screenVolume 1 -screenPage 1
    shot $L 2-outer-09-sheet -skipCover YES -screenTab folio -screenSheet 86
    shot $L 2-outer-10-two-hands -skipCover YES -screenTab hussey -screenAnchor hands
  fi
done
echo DONE
