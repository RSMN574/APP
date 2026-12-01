"""比對修改前後的盤點結果，輸出含「是否需要修改／修復狀態」的 CSV 與摘要。

用法：
    python scripts/hardcoded_audit.py --json before.json   # 修改前
    python scripts/hardcoded_audit.py --json after.json    # 修改後
    python scripts/hardcoded_audit_report.py before.json after.json out.csv
"""

import csv
import json
import sys
from collections import Counter, defaultdict

before = json.load(open(sys.argv[1], encoding='utf-8'))['findings']
after = json.load(open(sys.argv[2], encoding='utf-8'))['findings']
out = sys.argv[3]

DATA_FILES = (
    'core/city/taiwan_city.dart', 'const/regular_class.dart', 'core/utils/convert.dart',
    'transit_alerts/data/transit_alert_adapters.dart', 'bus/data/get_bus_time.dart',
    'database/mrt/get_mrt_info.dart', 'metro/state/metro_provider.dart',
    'weather/data/weather_repository.dart', 'bus/model/bus_daily_timetable.dart',
    'settings/services/update_service.dart', 'settings/models/app_release.dart',
    'railway/services/hsr_seat_status_service.dart', 'database/get_data.dart',
    'youbike/models/bike_prediction.dart', 'youbike/services/bike_prediction_service.dart',
    'core/utils/share.dart', 'firebase/fcm.dart',
)
INTERNAL = ('diagnostics/',)
FIXED_PALETTE = ('tools/pages/speedometer_page.dart', 'railway/services/tra/tra_station_service.dart',
                 'metro/widgets/metro_ui_utils.dart', 'airport/model/airport_model.dart',
                 'const/regular_const.dart', 'startup/pages/splash_page.dart')


def decide(f):
    path, kind, snip = f['file'], f['kind'], f['snippet']
    if kind == 'text.log':
        return '否', '保留：log／例外訊息，不顯示給使用者'
    if any(p in path for p in INTERNAL):
        return '否', '保留：內部 QA／Debug 工具'
    if kind.startswith('text'):
        if any(p in path for p in DATA_FILES):
            return '否', '保留：資料鍵／API 原始值／資料層訊息'
        if 'airport_page.dart' in path or 'mileage_page.dart' in path or 'parking_page.dart' in path:
            return '否', '保留：資料來源原始值（顯示時已對應翻譯）'
        if 'weather_card.dart' in path:
            return '否', '保留：城市名稱正規化（資料比對）'
        return '待確認', '待處理：人工確認是否為 UI 文字'
    if kind.startswith('color'):
        if any(p in path for p in FIXED_PALETTE):
            return '否', '保留：品牌／官方路線／HUD 固定色（已集中或標註）'
        if 'Colors.transparent' in snip:
            return '否', '保留：透明色'
        return '待確認', '待處理：檢查是否為識別色上的前景色'
    if kind.startswith('size') or kind.startswith('motion'):
        return '是', '待處理：逐頁改用 AppSpacing／AppRadius／AppTypography／AppMotion'
    if kind == 'config.url':
        return '否', '保留：API 端點／外部連結（環境設定集中於 AppConfig）'
    if kind == 'format.date':
        return '否', '保留：API 日期格式（yyyy-MM-dd 等固定規格）；顯示用格式已改 TransitFormat'
    return '待確認', ''


def key(f):
    return (f['file'], f['kind'], f['snippet'])


after_count = Counter(key(f) for f in after)
before_count = Counter(key(f) for f in before)
rows = []
seen = Counter()
for f in before:
    k = key(f)
    seen[k] += 1
    if seen[k] > after_count.get(k, 0):
        rows.append(['已修復', f['file'], f['line'], f['kind'], f['snippet'], '是', '已移至 ARB／主題 Token'])
for f in after:
    need, note = decide(f)
    status = '保留' if need == '否' else '待處理'
    rows.append([status, f['file'], f['line'], f['kind'], f['snippet'], need, note])

with open(out, 'w', newline='', encoding='utf-8-sig') as fh:
    w = csv.writer(fh)
    w.writerow(['狀態', '檔案', '行數（修復前／目前）', '類型', '片段', '需要修改', '說明'])
    w.writerows(rows)

summary = defaultdict(Counter)
for r in rows:
    summary[r[3]][r[0]] += 1
print('類型 | 修改前 | 已修復 | 保留 | 待處理')
for kind in sorted(summary):
    s = summary[kind]
    print(f"{kind} | {sum(1 for f in before if f['kind']==kind)} | {s['已修復']} | {s['保留']} | {s['待處理']}")
