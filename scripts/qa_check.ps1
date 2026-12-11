# 台灣通上架前檢查（Release Gate）。可重複執行，所有輸出存到 build\qa_reports\<時間戳記>\。
#
# 用法：
#   powershell -ExecutionPolicy Bypass -File scripts\qa_check.ps1                       # 靜態 + 全部主機測試
#   powershell -ExecutionPolicy Bypass -File scripts\qa_check.ps1 -Online               # 再探測正式後端／地圖 SDK／22 縣市公車
#   powershell -ExecutionPolicy Bypass -File scripts\qa_check.ps1 -Build                # 再建置 release AAB + APK（一次一個 Gradle）
#   powershell -ExecutionPolicy Bypass -File scripts\qa_check.ps1 -Device f4d57688      # 再跑實機整合情境（請先解鎖手機）
#   powershell -ExecutionPolicy Bypass -File scripts\qa_check.ps1 -Online -Build -Device f4d57688   # 上架前完整檢查
#   加 -FailFast 在第一個失敗就停。
#
# 預設「全部跑完再一次列出所有問題」，最後產生 report.md（PASS／FAIL／WARN／待外部驗證）。
# 任何 FAIL 都會讓腳本回傳非 0。
param(
    [switch]$Online,
    [switch]$Build,
    [string]$Device = '',
    [switch]$FailFast
)

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$out = Join-Path $root "build\qa_reports\$stamp"
New-Item -ItemType Directory -Force -Path $out | Out-Null
$baseline = Get-Content (Join-Path $PSScriptRoot 'qa_baseline.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$results = New-Object System.Collections.ArrayList
$script:stop = $false

function Add-Result([string]$step, [string]$status, [string]$detail, [int]$seconds = 0) {
    [void]$results.Add([pscustomobject]@{ Step = $step; Status = $status; Seconds = $seconds; Detail = $detail })
    $color = @{ PASS = 'Green'; FAIL = 'Red'; WARN = 'Yellow'; MANUAL = 'Magenta'; SKIP = 'DarkGray' }[$status]
    Write-Host ("[{0,-6}] {1}  {2}" -f $status, $step, $detail) -ForegroundColor $color
    if ($status -eq 'FAIL' -and $FailFast) { $script:stop = $true }
}

# 執行一個指令，輸出寫入 <name>.log；回傳 exit code。
function Invoke-Logged([string]$name, [string]$command) {
    $log = Join-Path $out "$name.log"
    Write-Host "==> $name" -ForegroundColor Cyan
    $sw = [Diagnostics.Stopwatch]::StartNew()
    cmd /c "chcp 65001 >nul & $command > `"$log`" 2>&1"
    $code = $LASTEXITCODE
    $sw.Stop()
    $script:lastSeconds = [int]$sw.Elapsed.TotalSeconds
    return $code
}

function Step([string]$name, [string]$command, [string]$okDetail = '') {
    if ($script:stop) { Add-Result $name 'SKIP' 'FailFast'; return $false }
    $code = Invoke-Logged $name $command
    if ($code -eq 0) { Add-Result $name 'PASS' $okDetail $script:lastSeconds; return $true }
    $tail = (Get-Content (Join-Path $out "$name.log") -Tail 15 -Encoding UTF8) -join "`n"
    Write-Host $tail -ForegroundColor DarkRed
    Add-Result $name 'FAIL' "exit $code，見 $name.log" $script:lastSeconds
    return $false
}

function Get-ArbKeyCount([string]$path) {
    $json = Get-Content $path -Raw -Encoding UTF8 | ConvertFrom-Json
    return @($json.PSObject.Properties.Name | Where-Object { -not $_.StartsWith('@') }).Count
}

# ── 1. 環境 ──────────────────────────────────────────────
$fv = (flutter --version 2>$null | Select-Object -First 1)
if ($fv -match [regex]::Escape("Flutter $($baseline.flutterVersion)")) {
    Add-Result 'env.flutter' 'PASS' $fv
} else {
    Add-Result 'env.flutter' 'WARN' "CI 固定 $($baseline.flutterVersion)，本機：$fv"
}
$freeGb = [math]::Round((Get-PSDrive C).Free / 1GB, 1)
Add-Result 'env.disk' ($(if ($freeGb -lt 4) { 'WARN' } else { 'PASS' })) "C: 可用 $freeGb GB$(if ($Build -and $freeGb -lt 4) { '（release 建置可能不足）' })"

# ── 2. l10n：pub get 會由 ARB 重產，執行前先確認 zh／en key 數一致（CLAUDE.md 規則） ──
$zh = Get-ArbKeyCount 'lib\l10n\app_zh.arb'; $en = Get-ArbKeyCount 'lib\l10n\app_en.arb'
if ($zh -ne $en) {
    Add-Result 'l10n.arbParity' 'FAIL' "app_zh.arb $zh／app_en.arb $en 不一致：停止（不執行 pub get，請先確認 ARB）"
    $results | Format-Table -AutoSize | Out-String -Width 200 | Set-Content (Join-Path $out 'summary.txt') -Encoding UTF8
    exit 1
}
Add-Result 'l10n.arbParity' 'PASS' "zh／en 各 $zh 個 key"

# ── 3. 相依套件 ───────────────────────────────────────────
[void](Step 'pub_get' 'flutter pub get')
[void](Step 'pub_get.map_sdk' 'cd packages\taiwantong_maps && flutter pub get')
$zh2 = Get-ArbKeyCount 'lib\l10n\app_zh.arb'
if ($zh2 -ne $zh) { Add-Result 'l10n.afterPubGet' 'FAIL' "pub get 後 zh key 數由 $zh 變 $zh2" }

# ── 4. 上架設定、機密、地圖 SDK、（線上）後端與 22 縣市公車 ─────────
$auditArgs = "--json `"$out\release_audit.json`""
if ($Online) { $auditArgs += ' --online' }
[void](Step 'release_audit' "python scripts\release_audit.py $auditArgs")
if (Test-Path "$out\release_audit.json") {
    $audit = Get-Content "$out\release_audit.json" -Raw -Encoding UTF8 | ConvertFrom-Json
    foreach ($r in $audit | Where-Object { $_.status -ne 'PASS' }) {
        Add-Result "audit: $($r.item)" $r.status $r.detail
    }
}

# ── 5. Design System v2.1 閘門（硬編碼顏色／字級／動畫只能減少） ────────
[void](Step 'design_system_gate' "python scripts\design_system_gate.py --json `"$out\design_system.json`"")

# ── 6. 格式（只檢查本次變更與新增的 Dart 檔；不整檔 format 既有程式） ─────
# packages/ 是自 bus-planner 同步的套件，保留上游格式（與 CI 相同）。
$changed = git diff --name-only --diff-filter=AM HEAD -- '*.dart' | Where-Object { $_ -notmatch '^(lib/l10n|packages)/' }
$untracked = git ls-files --others --exclude-standard -- '*.dart' | Where-Object { $_ -notmatch '^packages/' }
$fmtFiles = @($changed) + @($untracked) | Where-Object { $_ -and (Test-Path $_) } | Sort-Object -Unique
if ($fmtFiles.Count -gt 0) {
    # 分批執行：一次傳入上百個檔名會超過 cmd 命令列長度上限而誤判失敗（AUD-12）。
    $batchSize = 40
    $failedBatches = @()
    $fmtSeconds = 0
    for ($i = 0; $i -lt $fmtFiles.Count; $i += $batchSize) {
        $batch = $fmtFiles[$i..([Math]::Min($i + $batchSize, $fmtFiles.Count) - 1)]
        $name = "format_{0:D2}" -f [int]($i / $batchSize)
        $code = Invoke-Logged $name ("dart format --output=none --set-exit-if-changed " + ($batch -join ' '))
        $fmtSeconds += $script:lastSeconds
        if ($code -ne 0) { $failedBatches += $name }
    }
    if ($failedBatches.Count -eq 0) {
        Add-Result 'format' 'PASS' "$($fmtFiles.Count) 個變更檔" $fmtSeconds
    } else {
        Add-Result 'format' 'FAIL' "未格式化，見 $($failedBatches -join '、').log" $fmtSeconds
    }
} else {
    Add-Result 'format' 'SKIP' '沒有變更的 Dart 檔'
}

# ── 7. 靜態分析：error 一律失敗；warning 不得超過基準 ─────────────
$code = Invoke-Logged 'analyze' 'flutter analyze --no-fatal-infos --no-fatal-warnings'
$alog = Get-Content (Join-Path $out 'analyze.log') -Encoding UTF8
$errors = @($alog | Where-Object { $_ -match '^\s*error ' }).Count
$warnings = @($alog | Where-Object { $_ -match '^\s*warning ' }).Count
if ($errors -gt 0 -or $code -ne 0) {
    Add-Result 'analyze' 'FAIL' "$errors error（見 analyze.log）" $script:lastSeconds
} elseif ($warnings -gt $baseline.analyzeWarnings) {
    Add-Result 'analyze' 'FAIL' "warning $warnings > 基準 $($baseline.analyzeWarnings)（新增的 warning 要修掉）" $script:lastSeconds
} else {
    Add-Result 'analyze' 'PASS' "0 error；warning $warnings（基準 $($baseline.analyzeWarnings)）" $script:lastSeconds
}

# ── 8. 測試 ──────────────────────────────────────────────
if (Step 'test.host' 'flutter test --coverage --reporter expanded') {
    $tlog = Get-Content (Join-Path $out 'test.host.log') -Tail 3 -Encoding UTF8
    $results[$results.Count - 1].Detail = ($tlog | Select-String '\+\d+' | Select-Object -Last 1).ToString().Trim()
    if (Test-Path 'coverage\lcov.info') {
        $lf = 0; $lh = 0
        foreach ($l in Get-Content 'coverage\lcov.info') {
            if ($l -like 'LF:*') { $lf += [int]$l.Substring(3) } elseif ($l -like 'LH:*') { $lh += [int]$l.Substring(3) }
        }
        if ($lf -gt 0) { Add-Result 'test.coverage' 'PASS' ("行覆蓋率 {0:N1}%（{1}/{2}）" -f (100.0 * $lh / $lf), $lh, $lf) }
        Copy-Item 'coverage\lcov.info' (Join-Path $out 'lcov.info')
    }
}
[void](Step 'test.map_sdk' 'cd packages\taiwantong_maps && flutter test')

# ── 9. 實機 ──────────────────────────────────────────────
if ($Device -ne '') {
    $state = (adb -s $Device get-state 2>$null)
    if ($state -ne 'device') {
        Add-Result 'device' 'FAIL' "找不到裝置 $Device（adb get-state：$state）"
    } else {
        adb -s $Device shell svc power stayon usb | Out-Null
        Write-Host '請確認手機已解鎖（指紋鎖會讓整合測試卡住）。' -ForegroundColor Yellow
        try {
            [void](Step 'device.scenarios' "flutter test integration_test\app_scenarios_test.dart -d $Device")
            if ($Online) {
                [void](Step 'device.live_probe' "flutter test integration_test\live_data_probe_test.dart -d $Device --dart-define-from-file=dart_defines.json --dart-define=LIVE_PROBE=true")
            }
        } finally {
            adb -s $Device shell svc power stayon false | Out-Null
        }
        Add-Result 'device.map_render' 'MANUAL' '台灣通地圖（WebView）實際畫面、手勢、深色模式需在實機目視確認'
    }
} else {
    Add-Result 'device' 'SKIP' '未指定 -Device（實機項目待外部驗證）'
}

# ── 10. Release 建置（一次只跑一個 Gradle） ──────────────────────
if ($Build) {
    $aabOk = Step 'build.appbundle' 'flutter build appbundle --release --dart-define-from-file=dart_defines.json'
    $aab = Get-Item 'buildpp\outputsundle
eleasepp-release.aab' -ErrorAction SilentlyContinue
    if (-not $aabOk -and $aab -and (Select-String -Path (Join-Path $out 'build.appbundle.log') -Pattern 'failed to strip debug symbols' -Quiet)) {
        # Gradle 已產出 AAB，只是 Flutter 的「去除 native 除錯符號」檢查失敗：通常是 Android SDK 路徑含空白
        # （flutter doctor：NDK 工具不支援），屬建置機環境問題，不是 App 問題。
        $results[$results.Count - 1].Status = 'WARN'
        $results[$results.Count - 1].Detail = ('AAB {0:N1} MB 已產出；native 除錯符號未去除（Android SDK 路徑含空白，見 flutter doctor）' -f ($aab.Length / 1MB))
    } elseif ($aabOk -and $aab) {
        $results[$results.Count - 1].Detail = ('AAB {0:N1} MB' -f ($aab.Length / 1MB))
    }
    [void](Step 'build.apk' 'flutter build apk --release --dart-define-from-file=dart_defines.json')
    $apk = Get-Item 'buildpp\outputslutter-apkpp-release.apk' -ErrorAction SilentlyContinue
    if ($apk) { $results[$results.Count - 1].Detail = ('APK {0:N1} MB' -f ($apk.Length / 1MB)) }

    $mapping = Test-Path 'buildpp\outputs\mapping
elease\mapping.txt'
    Add-Result 'build.r8_mapping' ($(if ($mapping) { 'PASS' } else { 'WARN' })) '上傳 mapping.txt 到 Play Console／Crashlytics 以還原堆疊'
    $merged = @('buildpp\intermediates\merged_manifests
elease\processReleaseManifest\AndroidManifest.xml',
                'buildpp\intermediates\merged_manifest
elease\processReleaseMainManifest\AndroidManifest.xml') |
        Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($merged) {
        $perms = Select-String -Path $merged -Pattern 'uses-permission[^>]*android:name="([^"]+)"' -AllMatches |
            ForEach-Object { $_.Matches } | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
        $perms | Set-Content (Join-Path $out 'merged_permissions.txt') -Encoding UTF8
        Add-Result 'build.permissions' 'MANUAL' "合併後 $($perms.Count) 個權限（見 merged_permissions.txt），對照 Play 資料安全表單"
        if ($perms -contains 'com.google.android.gms.permission.AD_ID') {
            Add-Result 'build.ad_id' 'MANUAL' 'AD_ID（Firebase Analytics 帶入）：Play Console「廣告 ID」聲明要勾選用於分析；不使用就在 Manifest 以 tools:node="remove" 移除'
        }
        if (Select-String -Path $merged -Pattern 'com.google.android.geo.API_KEY' -Quiet) {
            Add-Result 'build.no_maps_key' 'FAIL' '合併後的 Manifest 仍有 Google Maps API 金鑰'
        } else {
            Add-Result 'build.no_maps_key' 'PASS' '合併後的 Manifest 沒有 Google Maps API 金鑰'
        }
    } else {
        Add-Result 'build.permissions' 'WARN' '找不到合併後的 Manifest'
    }
} else {
    Add-Result 'build' 'SKIP' '未指定 -Build'
}

# ── 11. 一律需要外部驗證的上架項目 ─────────────────────────────
Add-Result 'store.data_safety' 'MANUAL' 'Play 資料安全表單：定位、相機、裝置 ID（Firebase）、當機記錄'
Add-Result 'store.privacy_policy' 'MANUAL' '隱私權政策網址可開啟，內容涵蓋定位、相機、推播、Firebase'
Add-Result 'store.firebase' 'MANUAL' 'Firebase Console：App Check 強制、Crashlytics、Remote Config 正式值'
Add-Result 'store.osm_attribution' 'MANUAL' '地圖右下角「© OpenStreetMap contributors」顯示且可開啟（ODbL 授權要求）'

# ── 報告 ─────────────────────────────────────────────────
$fails = @($results | Where-Object Status -eq 'FAIL').Count
$warns = @($results | Where-Object Status -eq 'WARN').Count
$manual = @($results | Where-Object Status -eq 'MANUAL').Count
$results | Format-Table Step, Status, Seconds, Detail -AutoSize -Wrap | Out-String -Width 220 | Set-Content (Join-Path $out 'summary.txt') -Encoding UTF8
$results | ConvertTo-Json -Depth 3 | Set-Content (Join-Path $out 'summary.json') -Encoding UTF8
$md = @("# 台灣通上架前檢查 $stamp", '',
        "- 參數：Online=$Online Build=$Build Device=$Device",
        "- 結果：**$fails FAIL**、$warns WARN、$manual 待外部驗證", '',
        '| 項目 | 結果 | 秒 | 說明 |', '|---|---|---|---|')
foreach ($r in $results) { $md += "| $($r.Step) | $($r.Status) | $($r.Seconds) | $($r.Detail -replace '\|', '／' -replace "`n", ' ') |" }
$md | Set-Content (Join-Path $out 'report.md') -Encoding UTF8

Write-Host ''
Write-Host "FAIL $fails／WARN $warns／待外部驗證 $manual" -ForegroundColor $(if ($fails) { 'Red' } else { 'Green' })
Write-Host "報告：$out\report.md" -ForegroundColor Green
if ($fails -gt 0) { exit 1 } else { exit 0 }
