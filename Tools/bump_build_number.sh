#!/bin/zsh
# Xcode build phase: sets CFBundleVersion of the built app to "<commits>.<builds>".
#   <commits> = number of commits on HEAD, so it rises with every commit and push.
#   <builds>  = local build counter in .build-counter (not in git), rises with every build.
# Both parts only ever grow, so every build and every upload has a higher number than the last.
set -e
cd "$PROJECT_DIR"
COMMITS=$(/usr/bin/git rev-list --count HEAD 2>/dev/null || echo 0)
COUNTER_FILE="$PROJECT_DIR/.build-counter"
BUILDS=$(( $(cat "$COUNTER_FILE" 2>/dev/null || echo 0) + 1 ))
echo $BUILDS > "$COUNTER_FILE"
BUILD="$COMMITS.$BUILDS"
PLIST="$TARGET_BUILD_DIR/$INFOPLIST_PATH"
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $BUILD" "$PLIST"
if [ -n "$DWARF_DSYM_FOLDER_PATH" ] && [ -f "$DWARF_DSYM_FOLDER_PATH/$DWARF_DSYM_FILE_NAME/Contents/Info.plist" ]; then
  /usr/libexec/PlistBuddy -c "Set :CFBundleVersion $BUILD" "$DWARF_DSYM_FOLDER_PATH/$DWARF_DSYM_FILE_NAME/Contents/Info.plist" || true
fi
echo "Mycologia build number: $BUILD"
