#!/bin/zsh
# App Store screenshots: Tools/appstore_shots.sh <SIM-UDID> <prefix> <outdir>
# Ten scenes in German and English, status bar fixed at 9:41.
SIM=$1; PREFIX=$2; OUT=$3
mkdir -p "$OUT/de" "$OUT/en"
xcrun simctl boot $SIM 2>/dev/null; xcrun simctl bootstatus $SIM >/dev/null
xcrun simctl ui $SIM appearance light
xcrun simctl status_bar $SIM override --time "9:41" --batteryState charged --batteryLevel 100 --cellularMode active --cellularBars 4 --wifiBars 3
cd ~/BritishMycology && SIM=$SIM ./Tools/build_sim.sh >/dev/null
shot() { # lang name wait args...
  local L=$1 N=$2 W=$3; shift 3
  xcrun simctl terminate $SIM de.wombat26.Mycologia >/dev/null 2>&1
  xcrun simctl launch $SIM de.wombat26.Mycologia -AppleLanguages "($L)" -AppleLocale "${L}_DE" "$@" >/dev/null
  sleep $W
  xcrun simctl io $SIM screenshot "$OUT/$L/$PREFIX-$N.png" >/dev/null 2>&1
}
for L in de en; do
  shot $L 01-cover 5
  shot $L 02-folio 6 -skipCover YES -screenTab folio -screenVolume 1 -screenPage 1
  # page turn in slow motion: several frames, the best one is kept later
  xcrun simctl terminate $SIM de.wombat26.Mycologia >/dev/null 2>&1
  xcrun simctl launch $SIM de.wombat26.Mycologia -AppleLanguages "($L)" -AppleLocale "${L}_DE" -skipCover YES -screenTab folio -screenVolume 1 -screenPage 12 -screenCurl YES >/dev/null
  sleep 3.5; for i in 1 2 3 4; do xcrun simctl io $SIM screenshot "$OUT/$L/curl-$i.png" >/dev/null 2>&1; sleep 0.9; done
  shot $L 04-sheet 6 -skipCover YES -screenTab folio -screenSheet 86
  shot $L 05-zoom 6 -skipCover YES -screenTab folio -screenSheet 1 -screenZoom YES
  shot $L 06-record 6 -skipCover YES -screenTab folio -screenSheet 12 -screenExpand YES
  shot $L 07-herbarium 6 -skipCover YES -screenTab herbarium
  shot $L 08-hussey 6 -skipCover YES -screenTab hussey
  shot $L 09-two-hands 6 -skipCover YES -screenTab hussey -screenAnchor hands
  shot $L 10-second-series 6 -skipCover YES -screenTab folio -screenVolume 2 -screenPage 1
done
xcrun simctl status_bar $SIM clear
echo DONE
