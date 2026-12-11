"""全縣市 × 各交通服務線上探測（唯讀 GET，正式後端）。

用法：python scripts/city_service_probe.py [輸出目錄]

- SERVICE_URL 由 dart_defines.json 讀取；輸出只含路徑、HTTP 狀態、筆數與耗時，不輸出主機名稱或任何憑證。
- 請求路徑與 App 實際呼叫一致（後端端點、TDX 代理 `/api/tdx/...`）。
- 每個請求間隔 0.35 秒，避免觸發後端／TDX 頻率限制。
"""
from __future__ import annotations

import json
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
UA = {"User-Agent": "taiwan-transit-city-probe"}


def load_cities():
    src = (ROOT / "lib/core/city/taiwan_city.dart").read_text(encoding="utf-8")
    out = []
    for m in re.finditer(r"static const (\w+) = TaiwanCity\((.*?)\n  \);", src, re.S):
        b = m.group(2)
        g = lambda k: (re.search(rf"{k}: '([^']*)'", b) or [None, None])[1]
        t = re.search(r"supportedTransportTypes: \{(.*?)\}", b, re.S)
        types = {x.strip().replace("CityTransportType.", "") for x in t.group(1).split(",") if x.strip()} if t else set()
        out.append({"zh": g("cityNameZh"), "tdx": g("tdxCityName"), "code": g("cityCode"), "types": sorted(types)})
    return out


def get(base, path, timeout=30):
    url = base + path
    t0 = time.time()
    try:
        with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=timeout) as r:
            body = r.read()
            code = r.status
    except urllib.error.HTTPError as e:
        body, code = b"", e.code
    except Exception as e:  # noqa: BLE001
        body, code = repr(type(e).__name__).encode(), 0
    ms = int((time.time() - t0) * 1000)
    time.sleep(0.35)
    try:
        data = json.loads(body) if code == 200 else None
    except ValueError:
        data, code = None, -1  # 回應不是 JSON
    return code, data, ms


def count(data, key=None):
    if key and isinstance(data, dict) and key in data:
        data = data[key]
    if isinstance(data, list):
        return len(data)
    if isinstance(data, dict) and not key:
        return len(data)  # 物件形狀（例如 bootstrap）：以欄位數表示有內容
    return None


def main():
    outdir = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "build" / "city_probe"
    outdir.mkdir(parents=True, exist_ok=True)
    base = json.loads((ROOT / "dart_defines.json").read_text(encoding="utf-8")).get("SERVICE_URL", "").rstrip("/")
    if not base.startswith("https://"):
        print("SERVICE_URL 未設定或不是 HTTPS")
        return 2
    q = lambda **kw: "?" + urllib.parse.urlencode({("$" + k[1:] if k.startswith("_") else k): v for k, v in kw.items()})
    tdx = "/api/tdx/basic"
    rows = []

    def probe(city, service, check, path, key=None, need_nonempty=True):
        code, data, ms = get(base, path)
        n = count(data, key)
        if code != 200:
            result = "FAIL"
        elif n is None:
            result = "FAIL"  # 形狀不符
        elif n == 0 and need_nonempty:
            result = "EMPTY"
        else:
            result = "PASS"
        rows.append({"city": city, "service": service, "check": check, "path": path.split("?")[0], "http": code, "count": n, "ms": ms, "result": result})
        print(f"{result:5} {city:6} {service:8} {check:16} HTTP {code} n={n} {ms}ms", flush=True)
        return data

    for c in load_cities():
        name, C, code = c["zh"], c["tdx"], c["code"]
        # 公車
        probe(name, "公車", "路線名稱(後端)", f"/api/bus/names?city={urllib.parse.quote(C)}")
        probe(name, "公車", "路線(TDX)", f"{tdx}/v2/Bus/Route/City/{C}" + q(_select="RouteUID", _format="JSON"))
        probe(name, "公車", "站序(TDX)", f"{tdx}/v2/Bus/StopOfRoute/City/{C}" + q(_top="1", _format="JSON"))
        probe(name, "公車", "即時到站", f"{tdx}/v2/Bus/EstimatedTimeOfArrival/City/{C}" + q(_top="20", _format="JSON"))
        probe(name, "公車", "車輛位置", f"{tdx}/v2/Bus/RealTimeByFrequency/City/{C}" + q(_top="20", _format="JSON"), need_nonempty=False)
        probe(name, "公車", "票價", f"{tdx}/v2/Bus/RouteFare/City/{C}" + q(_top="1", _format="JSON"), need_nonempty=False)
        # YouBike（App 不限縣市：後端站點＋TDX 即時）
        probe(name, "YouBike", "站點(後端)", f"/api/bike/stations?city={code}", need_nonempty=False)
        probe(name, "YouBike", "即時車位(TDX)", f"{tdx}/v2/Bike/Availability/City/{C}" + q(_top="5", _format="JSON"), need_nonempty=False)
        if "parking" in c["types"]:
            probe(name, "停車", "停車場", f"{tdx}/v1/Parking/OffStreet/CarPark/City/{C}" + q(_format="JSON"), key="CarParks")
        if "evCharging" in c["types"]:
            probe(name, "充電", "充電站", f"{tdx}/v1/EV/Station/City/{C}" + q(_format="JSON"), key="Stations")
            probe(name, "充電", "即時狀態", f"{tdx}/v1/EV/ConnectorLiveStatus/City/{C}" + q(_format="JSON"), key="LiveStatuses", need_nonempty=False)

    # 不分縣市
    probe("全國", "公路客運", "路線", f"{tdx}/v2/Bus/Route/InterCity" + q(_select="RouteUID", _format="JSON"))
    probe("全國", "公路客運", "即時到站", f"{tdx}/v2/Bus/EstimatedTimeOfArrival/InterCity" + q(_top="20", _format="JSON"))
    probe("全國", "台灣好行", "路線", f"{tdx}/v2/Tourism/Bus/Route/TaiwanTrip" + q(_format="JSON"))
    probe("全國", "台灣好行", "路線(後端)", "/api/bus/taiwantrip/routes")
    cat = probe("全國", "捷運", "目錄", "/api/metro/v2/catalog", key="systems")
    probe("全國", "臺鐵", "車站", "/api/rail/tra/stations", key="stations")
    probe("全國", "高鐵", "車站", "/api/rail/hsr/stations", key="stations")
    probe("全國", "航空", "機場", "/api/airports", need_nonempty=False)
    probe("全國", "後端", "bootstrap", "/bootstrap", need_nonempty=False)

    (outdir / "city_probe.json").write_text(json.dumps(rows, ensure_ascii=False, indent=1), encoding="utf-8")
    if isinstance(cat, dict):
        (outdir / "metro_catalog_keys.txt").write_text(json.dumps(sorted(cat.keys())), encoding="utf-8")
    bad = [r for r in rows if r["result"] == "FAIL"]
    print(f"\n總計 {len(rows)}：PASS {sum(r['result']=='PASS' for r in rows)}、EMPTY {sum(r['result']=='EMPTY' for r in rows)}、FAIL {len(bad)}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
