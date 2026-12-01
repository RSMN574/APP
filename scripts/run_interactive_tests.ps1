# 全 App 互動元件自動化測試：盤點 → 主機端爬蟲 → （選）實機爬蟲 → 合併報告
#
#   ./scripts/run_interactive_tests.ps1                     # 主機端
#   ./scripts/run_interactive_tests.ps1 -Device f4d57688    # 另跑實機
#   ./scripts/run_interactive_tests.ps1 -Screenshots all    # 每個動作前後截圖
#   ./scripts/run_interactive_tests.ps1 -DefinesFile ""     # 不帶後端設定
#   ./scripts/run_interactive_tests.ps1 -Device f4d57688 -SkipHost   # 只跑手機
#
# 預設帶入 dart_defines.json（後端／資料庫／Token 設定，與正式 App 相同的組態）。
# 測試仍是隔離的：HTTP 由 fixtures 回應、MySQL 等直接連線一律被擋，不會連到正式伺服器。
param(
  [string]$Device = "",
  [ValidateSet("none", "pages", "failures", "all")][string]$Screenshots = "pages",
  [string]$Only = "",
  [string]$DefinesFile = "dart_defines.json",
  [switch]$SkipHost
)
# 不可用 "Stop"：Windows PowerShell 5.1 會把 flutter/gradle 寫到 stderr 的進度訊息
# 當成終止錯誤，實機步驟會在建置一開始就被中斷。改以 $LASTEXITCODE 判斷。
$ErrorActionPreference = "Continue"
# flutter 以 UTF-8 輸出；不設定的話中文（含結果 JSON）會被系統碼頁解成亂碼。
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8
Set-Location (Split-Path $PSScriptRoot -Parent)

dart run tool/interactive_scanner/bin/scan.dart
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

# -SkipHost 時保留上次主機端結果，報告會合併主機＋實機。
if (-not $SkipHost) {
  Remove-Item -Recurse -Force test/reports/results, test/reports/screenshots -ErrorAction SilentlyContinue
}
$defines = @("--dart-define=CRAWL_SCREENSHOTS=$Screenshots")
if ($Only) { $defines += "--dart-define=CRAWL_ONLY=$Only" }
if ($DefinesFile) {
  if (-not (Test-Path $DefinesFile)) {
    Write-Error "找不到 $DefinesFile（可參考 dart_defines.example.json，或以 -DefinesFile '' 略過）"
    exit 2
  }
  $defines += "--dart-define-from-file=$DefinesFile"
  Write-Host "使用後端設定：$DefinesFile"
}

# 只想看手機畫面時可加 -SkipHost 略過主機端（約 1 分鐘）。
if (-not $SkipHost) {
  flutter test test/interaction/app_crawl_test.dart @defines
  $hostExit = $LASTEXITCODE
} else {
  $hostExit = 0
}

$logs = @()
if ($Device) {
  New-Item -ItemType Directory -Force build | Out-Null
  Write-Host "實機測試：建置並安裝到 $Device（第一次建置約數分鐘，期間手機畫面不會變）…"
  # 逐行顯示並以 UTF-8 寫入 log（Windows PowerShell 的 Tee-Object 會寫成 UTF-16）。
  $deviceLog = Join-Path (Get-Location) "build/device_crawl.log"
  $writer = New-Object System.IO.StreamWriter($deviceLog, $false, (New-Object System.Text.UTF8Encoding($false)))
  try {
    flutter test integration_test/interactive_crawler_test.dart -d $Device @defines 2>&1 |
      ForEach-Object { $line = "$_"; Write-Host $line; $writer.WriteLine($line); $writer.Flush() }
  } finally {
    $writer.Close()
  }
  if ($LASTEXITCODE -ne 0) { Write-Warning "實機測試結束碼 $LASTEXITCODE（詳見 build/device_crawl.log）" }
  $logs += "build/device_crawl.log"
}

dart run tool/interactive_scanner/bin/merge_results.dart @logs
Write-Host "報告：test/reports/interactive_test_report.md"
exit $hostExit
