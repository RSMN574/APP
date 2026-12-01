#!/usr/bin/env bash
# 全 App 互動元件自動化測試（CI／Linux／macOS）。用法同 run_interactive_tests.ps1：
#   scripts/run_interactive_tests.sh [device-id]
set -uo pipefail
cd "$(dirname "$0")/.."
SHOTS="${CRAWL_SCREENSHOTS:-pages}"
# 後端設定檔（預設 dart_defines.json；設 DEFINES_FILE= 空字串可略過）
DEFINES_FILE="${DEFINES_FILE-dart_defines.json}"
extra=()
if [ -n "$DEFINES_FILE" ]; then
  [ -f "$DEFINES_FILE" ] || { echo "找不到 $DEFINES_FILE" >&2; exit 2; }
  extra+=(--dart-define-from-file="$DEFINES_FILE")
fi

dart run tool/interactive_scanner/bin/scan.dart || exit $?
rm -rf test/reports/results test/reports/screenshots
flutter test test/interaction/app_crawl_test.dart --dart-define=CRAWL_SCREENSHOTS="$SHOTS" "${extra[@]}"
host_exit=$?

logs=()
if [ $# -ge 1 ]; then
  flutter test integration_test/interactive_crawler_test.dart -d "$1" \
    --dart-define=CRAWL_SCREENSHOTS="$SHOTS" "${extra[@]}" 2>&1 | tee build/device_crawl.log
  logs+=(build/device_crawl.log)
fi
dart run tool/interactive_scanner/bin/merge_results.dart "${logs[@]}"
echo "報告：test/reports/interactive_test_report.md"
exit $host_exit
