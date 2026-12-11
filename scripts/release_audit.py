"""台灣通上架前靜態／線上稽核（由 scripts/qa_check.ps1 呼叫，也可單獨執行）。

    python scripts/release_audit.py                 # 靜態檢查
    python scripts/release_audit.py --online        # 另外探測正式後端、地圖 SDK、22 縣市公車
    python scripts/release_audit.py --json out.json

每一項結果為 PASS / FAIL / WARN / MANUAL：
- FAIL：必須修正才能上架（exit 1）；
- WARN：應確認的風險；
- MANUAL：需要 Play Console、Firebase Console 或實機等外部驗證，腳本無法代為判定（待外部驗證）。

不會印出 dart_defines.json 的內容或任何金鑰。
"""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
results: list[dict] = []


def add(status: str, item: str, detail: str = "") -> None:
    results.append({"status": status, "item": item, "detail": detail})


def read(rel: str) -> str:
    p = ROOT / rel
    return p.read_text(encoding="utf-8", errors="replace") if p.exists() else ""


def git(*args: str) -> str:
    return subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True, encoding="utf-8").stdout


# ───────────────────────── 靜態檢查 ─────────────────────────

def check_secrets() -> None:
    tracked = git("ls-files").splitlines()
    for bad in ("dart_defines.json", "android/key.properties"):
        add("FAIL" if bad in tracked else "PASS", f"未納入版控：{bad}")
    if any(t.endswith((".jks", ".keystore")) for t in tracked):
        add("FAIL", "簽章金鑰檔被 commit", ", ".join(t for t in tracked if t.endswith((".jks", ".keystore"))))
    else:
        add("PASS", "簽章金鑰檔未被 commit")
    key = re.compile(r"AIza[0-9A-Za-z_\-]{35}|-----BEGIN (?:RSA |EC )?PRIVATE KEY-----")
    hits = []
    for rel in tracked:
        if rel.endswith(("google-services.json", "firebase_options.dart", ".png", ".jpg", ".ttf", ".otf")):
            continue  # Firebase 用戶端設定本來就公開（以 App Check／規則保護）
        text = read(rel)
        if key.search(text):
            hits.append(rel)
    add("FAIL" if hits else "PASS", "原始碼內沒有 Google API 金鑰或私鑰", ", ".join(hits[:10]))


def check_l10n() -> None:
    def keys(rel: str) -> set[str]:
        return {k for k in json.loads(read(rel)) if not k.startswith("@")}
    zh, en = keys("lib/l10n/app_zh.arb"), keys("lib/l10n/app_en.arb")
    add("PASS" if zh == en else "FAIL", f"ARB key 一致（zh {len(zh)}／en {len(en)}）",
        "" if zh == en else f"只在 zh：{sorted(zh - en)[:5]} 只在 en：{sorted(en - zh)[:5]}")
    en_map = json.loads(read("lib/l10n/app_en.arb"))
    cjk = re.compile(r"[一-鿿]")
    # 語言選單的「繁體中文」本來就以該語言顯示。
    allowed = {"settingsLanguageZhTw"}
    untranslated = [k for k, v in en_map.items()
                    if not k.startswith("@") and k not in allowed and isinstance(v, str) and cjk.search(v)]
    add("WARN" if untranslated else "PASS", "英文 ARB 沒有中文字串", ", ".join(untranslated[:8]))


def check_android() -> None:
    manifest = read("android/app/src/main/AndroidManifest.xml")
    gradle = read("android/app/build.gradle")
    add("FAIL" if "com.google.android.geo.API_KEY" in manifest else "PASS", "已移除 Google Maps API 金鑰（改用台灣通地圖 SDK）")
    add("FAIL" if 'usesCleartextTraffic="true"' in manifest else "PASS", "未開啟明文 HTTP")
    add("FAIL" if 'android:debuggable="true"' in manifest else "PASS", "Manifest 未設 debuggable")
    add("PASS" if re.search(r"targetSdk\s*=\s*(3[5-9])", gradle) else "FAIL", "targetSdk ≥ 35（Play 2025-08 起要求）")
    add("PASS" if "minifyEnabled true" in gradle and "shrinkResources true" in gradle else "WARN", "release 開啟 R8 縮減")
    add("PASS" if "signingConfigs.release" in gradle else "FAIL", "release 使用正式簽章設定")
    add("PASS" if (ROOT / "android/key.properties").exists() else "MANUAL", "本機有 android/key.properties（release 建置需要）")
    for perm, why in (
        ("SCHEDULE_EXACT_ALARM", "精確鬧鐘：Play 只允許鬧鐘／計時器／行事曆為核心功能的 App，需在 Console 申報；不符資格就改用非精確排程"),
        ("FOREGROUND_SERVICE_LOCATION", "定位前景服務：需在 Play Console 申報用途並附影片"),
        ("ACCESS_BACKGROUND_LOCATION", "背景定位：需要嚴格審查"),
        ("CAMERA", "相機：隱私權政策需說明用途（掃描 QR Code）"),
    ):
        if re.search(rf'<uses-permission[^>]+android\.permission\.{perm}"', manifest):
            add("MANUAL", f"權限 {perm}", why)
    version = re.search(r"^version:\s*(\S+)", read("pubspec.yaml"), re.M)
    add("PASS" if version else "FAIL", f"pubspec 版本 {version.group(1) if version else '缺少'}",
        "上傳前確認 build number 大於 Play Console 上最新版")


def check_maps() -> None:
    pub = read("pubspec.yaml")
    add("FAIL" if re.search(r"^\s+google_maps_flutter\w*:", pub, re.M) else "PASS", "pubspec 不再依賴 google_maps_flutter")
    add("PASS" if "taiwantong_maps" in pub else "FAIL", "pubspec 依賴台灣通地圖 SDK（taiwantong_maps）")
    offenders = [p.relative_to(ROOT).as_posix() for d in ("lib", "test", "integration_test")
                 for p in (ROOT / d).rglob("*.dart") if "package:google_maps_flutter" in p.read_text(encoding="utf-8", errors="replace")]
    add("FAIL" if offenders else "PASS", "程式碼沒有 google_maps_flutter import", ", ".join(offenders[:10]))
    direct = [p.relative_to(ROOT).as_posix() for p in (ROOT / "lib").rglob("*.dart")
              if "TaiwantongMap(" in p.read_text(encoding="utf-8", errors="replace")
              and not p.as_posix().endswith("core/widgets/map/app_map_view.dart")]
    add("WARN" if direct else "PASS", "地圖都經過 AppMapView（主題、藍點、離線錯誤、外部連結）", ", ".join(direct))


# ───────────────────────── 線上探測 ─────────────────────────

def _get(url: str, timeout: int = 20) -> tuple[int, bytes]:
    req = urllib.request.Request(url, headers={"User-Agent": "taiwan-transit-release-audit"})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            return r.status, r.read()
    except urllib.error.HTTPError as e:
        return e.code, b""
    except Exception:  # noqa: BLE001 — 網路錯誤一律視為失敗
        return 0, b""


def check_online() -> None:
    defines = ROOT / "dart_defines.json"
    if not defines.exists():
        add("MANUAL", "線上探測", "沒有 dart_defines.json，略過（待外部驗證）")
        return
    base = json.loads(defines.read_text(encoding="utf-8")).get("SERVICE_URL", "").rstrip("/")
    if not base.startswith("https://"):
        add("FAIL", "SERVICE_URL 使用 HTTPS")
        return
    add("PASS", "SERVICE_URL 使用 HTTPS")
    code, body = _get(f"{base}/api/version")
    add("PASS" if code == 200 else "FAIL", "後端 /api/version 可用", body[:80].decode("utf-8", "replace") if code == 200 else f"HTTP {code}")
    for path in ("/bus-planner/sdk/v1/embed.html", "/bus-planner/sdk/v1/maps.js"):
        code, body = _get(base + path)
        add("PASS" if code == 200 and len(body) > 1000 else "FAIL", f"地圖 SDK {path}", f"HTTP {code}, {len(body)} bytes")
    sys.path.insert(0, str(ROOT / "scripts"))
    cities = re.findall(r"tdxCityName:\s*'(\w+)'", read("lib/core/city/taiwan_city.dart"))
    empty = []
    for c in cities:
        code, body = _get(f"{base}/api/bus/names?city={urllib.parse.quote(c)}")
        try:
            n = len(json.loads(body)) if code == 200 else 0
        except ValueError:
            n = 0
        if n == 0:
            empty.append(f"{c}(HTTP {code})")
    add("FAIL" if empty else "PASS", f"公車 {len(cities)} 縣市後端皆有路線", ", ".join(empty))
    code, _ = _get(f"{base}/api/tdx/basic/v2/Bus/EstimatedTimeOfArrival/City/Taichung?%24top=1&%24format=JSON")
    add("PASS" if code == 200 else "FAIL", "TDX 代理（即時到站）可用", f"HTTP {code}")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--online", action="store_true")
    ap.add_argument("--json")
    args = ap.parse_args()
    check_secrets()
    check_l10n()
    check_android()
    check_maps()
    if args.online:
        check_online()
    width = max(len(r["item"]) for r in results)
    for r in results:
        print(f"[{r['status']:6}] {r['item']:<{width}}  {r['detail']}")
    if args.json:
        Path(args.json).write_text(json.dumps(results, ensure_ascii=False, indent=1), encoding="utf-8")
    fails = sum(r["status"] == "FAIL" for r in results)
    print(f"\n{fails} FAIL, {sum(r['status'] == 'WARN' for r in results)} WARN, "
          f"{sum(r['status'] == 'MANUAL' for r in results)} MANUAL")
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
