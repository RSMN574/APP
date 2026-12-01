"""把新增字串同時合併進 app_zh.arb（範本）與 app_en.arb。

用法：python scripts/l10n_merge.py batch.json [batch2.json ...]

batch.json 格式：
{
  "commonRetry": ["重試", "Retry"],
  "busStopsCount": {
    "zh": "{count} 個站牌",
    "en": "{count, plural, =1{1 stop} other{{count} stops}}",
    "description": "站牌數量",
    "placeholders": {"count": {"type": "int"}}
  }
}

- 未宣告型別的 {placeholder} 一律視為 String。
- key 已存在且內容相同：略過；內容不同：報錯（避免同 key 不同義）。
- 不會刪除或重排既有 key。
"""

from __future__ import annotations

import json
import re
import sys
from collections import OrderedDict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ZH = ROOT / "lib/l10n/app_zh.arb"
EN = ROOT / "lib/l10n/app_en.arb"
PH = re.compile(r"\{(\w+)(?:,\s*(?:plural|select)\b)?")
KEY = re.compile(r"^[a-z][A-Za-z0-9]*$")


def load(p: Path) -> "OrderedDict[str, object]":
    return json.loads(p.read_text(encoding="utf-8"), object_pairs_hook=OrderedDict)


def append(p: Path, entries: "OrderedDict[str, object]") -> None:
    """只在檔尾附加新 key，不重排、不重新格式化既有內容（diff 最小）。"""
    if not entries:
        return
    text = p.read_text(encoding="utf-8").rstrip()
    assert text.endswith("}"), p
    body = text[:-1].rstrip()
    parts = []
    for k, v in entries.items():
        dumped = json.dumps(v, ensure_ascii=False, indent=2).replace("\n", "\n  ")
        parts.append(f"  {json.dumps(k, ensure_ascii=False)}: {dumped}")
    p.write_text(body + ",\n" + ",\n".join(parts) + "\n}\n", encoding="utf-8")


def top_level_placeholders(text: str) -> list[str]:
    """只抓第一層 {name}，忽略 plural 內的 {count} 重複。"""
    names, depth, i = [], 0, 0
    while i < len(text):
        ch = text[i]
        if ch == "{":
            if depth == 0:
                m = PH.match(text, i)
                if m and m.group(1) not in names:
                    names.append(m.group(1))
            depth += 1
        elif ch == "}":
            depth -= 1
        i += 1
    return names


def main(paths: list[str]) -> int:
    zh, en = load(ZH), load(EN)
    new_zh: "OrderedDict[str, object]" = OrderedDict()
    new_en: "OrderedDict[str, object]" = OrderedDict()
    added = skipped = 0
    for path in paths:
        batch = json.loads(Path(path).read_text(encoding="utf-8"), object_pairs_hook=OrderedDict)
        for key, spec in batch.items():
            if not KEY.match(key):
                raise SystemExit(f"invalid key: {key}")
            if isinstance(spec, list):
                spec = {"zh": spec[0], "en": spec[1]}
            zh_text, en_text = spec["zh"], spec["en"]
            if key in zh or key in en:
                if zh.get(key) == zh_text and en.get(key) == en_text:
                    skipped += 1
                    continue
                raise SystemExit(f"conflict: {key}: {zh.get(key)!r} / {en.get(key)!r}")
            names = top_level_placeholders(zh_text)
            if sorted(names) != sorted(top_level_placeholders(en_text)):
                raise SystemExit(f"placeholder mismatch in {key}: {zh_text!r} vs {en_text!r}")
            zh[key] = new_zh[key] = zh_text
            en[key] = new_en[key] = en_text
            meta = OrderedDict()
            if spec.get("description"):
                meta["description"] = spec["description"]
            if names:
                declared = spec.get("placeholders", {})
                meta["placeholders"] = OrderedDict(
                    (n, declared.get(n, {"type": "String"})) for n in names
                )
            if meta:
                zh["@" + key] = new_zh["@" + key] = meta
            added += 1
    append(ZH, new_zh)
    append(EN, new_en)
    # 驗證結果仍是合法 JSON
    load(ZH), load(EN)
    print(f"added {added}, unchanged {skipped}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
