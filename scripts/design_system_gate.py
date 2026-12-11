"""台灣通 Design System v2.1 檢查閘門（上架前檢查清單的自動化部分）。

依設計系統「檢查清單（新畫面上線前）」：
- 沒有 `Colors.white/black/grey…` 或 `Color(0x…)`（例外需註明原因）；
- 字級只用刻度：display 32、headline 24、title 20/16/14、body 16/14/12、label 14/12/11、
  到站時間 17（不在刻度內的 13、15、18、22、28 修改畫面時對齊最近一級）；
- 動畫走 AppMotion（不直接寫 `Duration(milliseconds: …)`）；
- 地圖一律用台灣通地圖 SDK（不得再引入 google_maps_flutter）。

既有程式還有歷史債，因此採「棘輪」：每個檔案各類別的數量不得超過基準
（`scripts/design_system_baseline.json`），新檔案必須為 0。改善後用 `--update-baseline`
把基準往下調。行尾加 `// ds-allow: 原因` 可豁免單行（例如交通路線官方色）。

用法：
    python scripts/design_system_gate.py                    # 檢查（違反時 exit 1）
    python scripts/design_system_gate.py --update-baseline  # 只允許往下調（數量變少）
    python scripts/design_system_gate.py --json out.json
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIB = ROOT / "lib"
BASELINE = ROOT / "scripts" / "design_system_baseline.json"

# Token 定義處、產生檔不檢查。
EXCLUDE = (
    "lib/l10n/",
    "lib/design_system/foundations/",
    "lib/const/app_colors.dart",
    "lib/const/app_design_tokens.dart",
    "lib/const/regular_const.dart",  # ColorScheme 定義
    "firebase_options.dart",
    ".g.dart",
)

FONT_SCALE = {11, 12, 14, 16, 17, 20, 24, 32}
RULES = {
    "color.literal": re.compile(r"\bColor\(\s*0x[0-9A-Fa-f]{6,8}\s*\)|\bColor\.from(?:ARGB|RGBO)\("),
    "color.material": re.compile(r"\bColors\.(?!transparent\b)[a-zA-Z]+"),
    "motion.raw": re.compile(r"\bDuration\(\s*milliseconds:\s*\d+"),
}
FONT = re.compile(r"\bfontSize:\s*(\d+(?:\.\d+)?)\b")
ALLOW = re.compile(r"//\s*ds-allow")
BANNED_IMPORT = re.compile(r"package:google_maps_flutter")


def scan() -> tuple[dict[str, dict[str, int]], list[str]]:
    counts: dict[str, dict[str, int]] = {}
    banned: list[str] = []
    for path in sorted(LIB.rglob("*.dart")):
        rel = path.relative_to(ROOT).as_posix()
        text = path.read_text(encoding="utf-8", errors="replace")
        for i, line in enumerate(text.splitlines(), 1):
            if BANNED_IMPORT.search(line):
                banned.append(f"{rel}:{i}")
        if any(part in rel for part in EXCLUDE):
            continue
        per: dict[str, int] = {}
        for line in text.splitlines():
            code = line.split("//", 1)[0] if not ALLOW.search(line) else ""
            if not code.strip():
                continue
            for name, rx in RULES.items():
                n = len(rx.findall(code))
                if n:
                    per[name] = per.get(name, 0) + n
            for m in FONT.finditer(code):
                if float(m.group(1)) not in FONT_SCALE:
                    per["font.offScale"] = per.get("font.offScale", 0) + 1
        if per:
            counts[rel] = per
    return counts, banned


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--update-baseline", action="store_true")
    ap.add_argument("--init-baseline", action="store_true", help="第一次建立基準（不檢查是否往下）")
    ap.add_argument("--json")
    args = ap.parse_args()

    counts, banned = scan()
    totals: dict[str, int] = {}
    for per in counts.values():
        for k, v in per.items():
            totals[k] = totals.get(k, 0) + v

    if args.init_baseline or not BASELINE.exists():
        BASELINE.write_text(json.dumps(counts, ensure_ascii=False, indent=1, sort_keys=True), encoding="utf-8")
        print(f"baseline written: {BASELINE.relative_to(ROOT)} ({len(counts)} files)")
        return 0

    base: dict[str, dict[str, int]] = json.loads(BASELINE.read_text(encoding="utf-8"))
    violations = []
    improved = 0
    for rel, per in counts.items():
        for k, v in per.items():
            allowed = base.get(rel, {}).get(k, 0)
            if v > allowed:
                violations.append(f"{rel}: {k} {allowed} → {v}")
    for rel, per in base.items():
        for k, v in per.items():
            improved += max(0, v - counts.get(rel, {}).get(k, 0))

    report = {"totals": totals, "files": len(counts), "violations": violations,
              "bannedImports": banned, "improvedSinceBaseline": improved}
    if args.json:
        Path(args.json).write_text(json.dumps(report, ensure_ascii=False, indent=1), encoding="utf-8")

    print("design system debt:", ", ".join(f"{k}={v}" for k, v in sorted(totals.items())))
    print(f"improved since baseline: {improved}")
    for b in banned:
        print(f"BANNED google_maps_flutter import: {b}")
    for v in violations:
        print(f"REGRESSION {v}")

    if args.update_baseline:
        if violations:
            print("refusing to raise the baseline; fix the regressions first")
            return 1
        BASELINE.write_text(json.dumps(counts, ensure_ascii=False, indent=1, sort_keys=True), encoding="utf-8")
        print("baseline lowered")
        return 0
    return 1 if violations or banned else 0


if __name__ == "__main__":
    sys.exit(main())
