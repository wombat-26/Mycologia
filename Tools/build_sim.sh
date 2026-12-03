#!/bin/zsh
# Build for the iOS 27 simulator and install.
SIM=${SIM:-3FDC4402-B00B-41BE-AEFD-D93D1EF6CB8E}
cd ~/BritishMycology
xcodebuild -project Mycologia.xcodeproj -scheme Mycologia -configuration Debug \
  -destination "platform=iOS Simulator,id=$SIM" -derivedDataPath /tmp/bm/dd \
  CODE_SIGNING_ALLOWED=NO build > /tmp/bm/build.log 2>&1
echo "EXIT $?"
grep -E "error:|warning:" /tmp/bm/build.log | grep -v appintents | sort -u | head -30
xcrun simctl install $SIM /tmp/bm/dd/Build/Products/Debug-iphonesimulator/Mycologia.app
