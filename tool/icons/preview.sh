#!/usr/bin/env bash
# Builds the PlatePal Tracker icon font from tool/icons/svg and writes
# assets/fonts/PlatePalTrackerIcons.ttf, lib/themes/app_icons.dart and
# test/icons/material_map.g.dart. If test/icons/icon_gallery_test.dart exists
# (port it from PlatePal), the contact sheets are rendered as well.
#   PYTHON=/path/to/venv/bin/python tool/icons/preview.sh
# Needs: pip install fonttools picosvg
set -euo pipefail
cd "$(dirname "$0")/../.."
"${PYTHON:-python3}" tool/icons/build_icon_font.py tool/icons/svg
if [ -f test/icons/icon_gallery_test.dart ]; then
  flutter test --update-goldens test/icons/icon_gallery_test.dart
fi
