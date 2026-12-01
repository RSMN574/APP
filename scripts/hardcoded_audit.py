"""台灣通硬編碼盤點腳本。

用法：
    python scripts/hardcoded_audit.py            # 輸出摘要
    python scripts/hardcoded_audit.py --json out.json
    python scripts/hardcoded_audit.py --csv out.csv

規則刻意保守：只「列出」可疑位置並分類，是否需要修改由人判斷
（例如交通路線官方色、API 欄位名稱、log 訊息都不是 Bug）。
"""

from __future__ import annotations

import argparse
import csv
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIB = ROOT / "lib"

# 產生檔、語系資源、Token 定義檔本身不列入
EXCLUDE_PARTS = (
    "lib/l10n/",
    "firebase_options.dart",
    "lib/const/app_colors.dart",
    "lib/const/app_design_tokens.dart",
    "lib/const/arrival_status_colors.dart",
    "lib/const/transit_brand_colors.dart",
    "lib/const/map_styles.dart",
)

CJK = re.compile(r"[一-鿿]")
STRING = re.compile(r"(?<![A-Za-z0-9_])(?:r)?('(?:[^'\\\n]|\\.)*'|\"(?:[^\"\\\n]|\\.)*\")")
LOG_CALL = re.compile(
    r"\b(print|debugPrint|log|_log\.\w+|logger\.\w+|Logger\(|developer\.log|"
    r"recordNonFatal|AppErrorHandler\.\w+|assert|throw\s+\w*(Exception|Error))"
)
UI_CONTEXT = re.compile(
    r"\b(Text|TextSpan|SnackBar|Tooltip|tooltip|hintText|labelText|helperText|"
    r"errorText|title|subtitle|label|message|content|semanticLabel|Tab\(|"
    r"showToast|Fluttertoast|QuickAlert|AlertDialog|placeholder)\b"
)
MAP_KEY = re.compile(r"\[\s*['\"][一-鿿]")

PATTERNS = {
    "color.material": re.compile(r"\bColors\.(?!transparent\b)[a-zA-Z]+(?:\[\d+\]|\.shade\d+|\.with\w+\([^)]*\))?"),
    "color.literal": re.compile(r"\bColor\(\s*0x[0-9A-Fa-f]{6,8}\s*\)|\bColor\.from(?:ARGB|RGBO)\("),
    "size.fontSize": re.compile(r"\bfontSize:\s*\d+(?:\.\d+)?"),
    "size.radius": re.compile(r"\b(?:BorderRadius\.circular|Radius\.circular)\(\s*\d+(?:\.\d+)?\s*\)"),
    "size.padding": re.compile(r"\bEdgeInsets\.(?:all|symmetric|only|fromLTRB)\([^)]*\d"),
    "size.sizedBox": re.compile(r"\bSizedBox\(\s*(?:height|width):\s*\d+(?:\.\d+)?\s*\)"),
    "size.elevation": re.compile(r"\belevation:\s*\d+(?:\.\d+)?"),
    "size.iconSize": re.compile(r"\b(?:size|iconSize):\s*\d+(?:\.\d+)?"),
    "motion.duration": re.compile(r"\bDuration\(\s*(?:milliseconds|seconds):\s*\d+"),
    "config.url": re.compile(r"['\"]https?://[^'\"]+['\"]"),
    "format.date": re.compile(r"\bDateFormat\(\s*['\"][^'\"]+['\"]"),
}


def strip_comment(line: str) -> str:
    """移除 // 註解（忽略字串內的 //，足以應付本專案）。"""
    in_s = None
    i = 0
    while i < len(line):
        ch = line[i]
        if in_s:
            if ch == "\\":
                i += 2
                continue
            if ch == in_s:
                in_s = None
        elif ch in ("'", '"'):
            in_s = ch
        elif line.startswith("//", i):
            return line[:i]
        i += 1
    return line


def classify_text(line: str) -> str:
    if LOG_CALL.search(line):
        return "text.log"  # log / 例外訊息：不需翻譯
    if MAP_KEY.search(line):
        return "text.dataKey"  # 以中文作為資料鍵（TDX/DB 欄位或城市 ID）
    if UI_CONTEXT.search(line):
        return "text.ui"
    return "text.other"


def scan(path: Path):
    rel = path.relative_to(ROOT).as_posix()
    findings = []
    in_block = False
    for no, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        line = raw
        if in_block:
            if "*/" in line:
                in_block = False
                line = line.split("*/", 1)[1]
            else:
                continue
        if "/*" in line and "*/" not in line:
            in_block = True
            line = line.split("/*", 1)[0]
        stripped = line.strip()
        if stripped.startswith("//") or stripped.startswith("///") or stripped.startswith("import "):
            continue
        code = strip_comment(line)
        for m in STRING.finditer(code):
            if CJK.search(m.group(0)):
                findings.append((rel, no, classify_text(code), m.group(0)[:60]))
        for kind, pat in PATTERNS.items():
            for m in pat.finditer(code):
                findings.append((rel, no, kind, m.group(0)[:60]))
    return findings


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--json")
    ap.add_argument("--csv")
    ap.add_argument("--top", type=int, default=25)
    args = ap.parse_args()

    files = [
        p
        for p in sorted(LIB.rglob("*.dart"))
        if not any(x in p.as_posix() for x in EXCLUDE_PARTS)
    ]
    all_findings = []
    for f in files:
        all_findings.extend(scan(f))

    by_kind = Counter(k for _, _, k, _ in all_findings)
    by_file = defaultdict(Counter)
    for rel, _, kind, _ in all_findings:
        by_file[rel][kind] += 1

    print(f"files scanned: {len(files)}")
    print(f"findings: {len(all_findings)}")
    for kind, n in sorted(by_kind.items()):
        print(f"  {kind:18s} {n}")
    print()
    print(f"top {args.top} files (text.ui + color.*):")
    ranked = sorted(
        by_file.items(),
        key=lambda kv: -(kv[1]["text.ui"] + kv[1]["text.other"] + kv[1]["color.material"] + kv[1]["color.literal"]),
    )
    for rel, c in ranked[: args.top]:
        print(
            f"  {rel:70s} ui={c['text.ui']:3d} other={c['text.other']:3d} "
            f"colors={c['color.material'] + c['color.literal']:3d} font={c['size.fontSize']:3d}"
        )

    if args.json:
        Path(args.json).write_text(
            json.dumps(
                {
                    "summary": dict(by_kind),
                    "files": {k: dict(v) for k, v in by_file.items()},
                    "findings": [
                        {"file": r, "line": n, "kind": k, "snippet": s} for r, n, k, s in all_findings
                    ],
                },
                ensure_ascii=False,
                indent=1,
            ),
            encoding="utf-8",
        )
    if args.csv:
        with open(args.csv, "w", newline="", encoding="utf-8-sig") as fh:
            w = csv.writer(fh)
            w.writerow(["file", "line", "kind", "snippet"])
            w.writerows(all_findings)
    return 0


if __name__ == "__main__":
    sys.exit(main())
