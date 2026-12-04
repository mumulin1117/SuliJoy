#!/bin/sh
set -eu
COASTAL_SOURCE="${SCRIPT_INPUT_FILE_0}"
DRIFTWOOD_SOURCE="${SCRIPT_INPUT_FILE_1}"
DEST="${TARGET_BUILD_DIR}/${UNLOCALIZED_RESOURCES_FOLDER_PATH}"
case "$DEST" in
  *.app) ;;
  *) echo 'error: Unexpected App resources destination.' >&2; exit 1 ;;
esac
test -s "$COASTAL_SOURCE" || { echo 'error: CoastalWeave.dat is missing or empty.' >&2; exit 1; }
test -s "$DRIFTWOOD_SOURCE" || { echo 'error: DriftwoodPalette.dat is missing or empty.' >&2; exit 1; }
# 将旧产物中的资源移到临时目录，确保本次 App 包使用当前路径。
if [ -d "$DEST/RoomShellH5" ]; then
  FALLBACK="$(mktemp -d "${TEMP_DIR}/HairwrapLegacy.XXXXXX")"
  mv "$DEST/RoomShellH5" "$FALLBACK/RoomShellH5"
fi
if [ -f "$DEST/CoastalWeave.dat" ]; then
  FALLBACK="$(mktemp -d "${TEMP_DIR}/HairwrapLegacy.XXXXXX")"
  mv "$DEST/CoastalWeave.dat" "$FALLBACK/CoastalWeave.dat"
fi
mkdir -p "$DEST/HairwrapKnotDrape"
ditto "$COASTAL_SOURCE" "${SCRIPT_OUTPUT_FILE_0}"
ditto "$DRIFTWOOD_SOURCE" "${SCRIPT_OUTPUT_FILE_1}"
