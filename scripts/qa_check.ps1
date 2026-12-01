# 台灣通本機 QA 流程（可重複執行）。
# 用法：
#   powershell -ExecutionPolicy Bypass -File scripts\qa_check.ps1            # 分析 + 測試
#   powershell -ExecutionPolicy Bypass -File scripts\qa_check.ps1 -Build     # 再加 Debug/Release build
#   powershell -ExecutionPolicy Bypass -File scripts\qa_check.ps1 -Device f4d57688   # 再加整合測試
# 所有輸出存放在 build\qa_reports\<時間戳記>\，任何步驟失敗即停止且回傳非 0。
param(
    [switch]$Build,
    [string]$Device = ''
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$out = Join-Path $root "build\qa_reports\$stamp"
New-Item -ItemType Directory -Force -Path $out | Out-Null
$summary = @()

function Invoke-Step([string]$name, [string]$command) {
    Write-Host "==> $name" -ForegroundColor Cyan
    $log = Join-Path $out "$name.log"
    $sw = [Diagnostics.Stopwatch]::StartNew()
    cmd /c "$command > `"$log`" 2>&1"
    $code = $LASTEXITCODE
    $sw.Stop()
    $script:summary += [pscustomobject]@{ Step = $name; ExitCode = $code; Seconds = [int]$sw.Elapsed.TotalSeconds }
    if ($code -ne 0) {
        Get-Content $log -Tail 30
        $script:summary | Format-Table | Out-String | Set-Content (Join-Path $out 'summary.txt')
        throw "$name failed (exit $code). Log: $log"
    }
}

Invoke-Step 'pub_get' 'flutter pub get'
# 既有程式碼尚未全面格式化：僅檢查與 HEAD 相比有變更的 Dart 檔。
$changed = git diff --name-only --diff-filter=AM HEAD -- '*.dart' | Where-Object { $_ -notmatch '^lib/l10n/' }
$untracked = git ls-files --others --exclude-standard -- '*.dart'
$fmtFiles = @($changed) + @($untracked) | Where-Object { $_ } | Sort-Object -Unique
if ($fmtFiles.Count -gt 0) {
    Invoke-Step 'format' ("dart format --output=none --set-exit-if-changed " + ($fmtFiles -join ' '))
}
Invoke-Step 'analyze' 'flutter analyze --no-fatal-infos --no-fatal-warnings'
Invoke-Step 'test' 'flutter test --coverage --reporter expanded'

if ($Device -ne '') {
    Invoke-Step 'integration_test' "flutter test integration_test --dart-define-from-file=dart_defines.json -d $Device"
}
if ($Build) {
    Invoke-Step 'build_debug' 'flutter build apk --debug --dart-define-from-file=dart_defines.json'
    Invoke-Step 'build_release' 'flutter build apk --release --dart-define-from-file=dart_defines.json'
}

$summary | Format-Table | Out-String | Tee-Object (Join-Path $out 'summary.txt')
Write-Host "QA reports: $out" -ForegroundColor Green
