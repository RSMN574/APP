# -*- coding: utf-8 -*-
"""由 ARB 產生隱私權政策網頁版（docs/legal/privacy_policy_{zh,en}.{md,html}）。

App 內（LegalPage）與網頁版共用同一份 ARB 文字，改政策時：
1. 用 scripts/l10n_merge.py 新增段落，或直接修改既有 legalPrivacy* 的值；
2. 更新 LegalPage.lastUpdated 與本檔 UPDATED；
3. python scripts/privacy_policy_export.py，再把 html 上傳到公開網址（Play Console 需要）。
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
UPDATED = "2026-12-09"

# App 內與網頁版的段落順序（足跡段落由打卡 session 提供，放在位置資料之後）。
ORDER = ["Intro", "Data", "Location", "Footprint", "Use", "ThirdParty",
         "Retention", "Rights", "Children", "Security", "Changes", "Contact"]


def export(idx: int, lang: str) -> None:
    arb = json.loads((ROOT / f"lib/l10n/app_{lang}.arb").read_text(encoding="utf-8"))
    heading = arb["legalPrivacyHeading"]
    updated = ("最後更新：" if lang == "zh" else "Last updated: ") + UPDATED
    md = [f"# {heading}", "", updated, ""]
    html = []
    for name in ORDER:
        t, b = arb.get(f"legalPrivacy{name}Title"), arb.get(f"legalPrivacy{name}Body")
        if not t or not b:
            continue
        md += [f"## {t}", "", b, ""]
        items = "".join(
            f"<li>{line[2:]}</li>" if line.startswith("• ") else f"<p>{line}</p>"
            for line in b.split("\n"))
        items = items.replace("</p><li>", "</p><ul><li>").replace("</li><p>", "</li></ul><p>")
        if items.startswith("<li>"):
            items = "<ul>" + items
        if items.endswith("</li>"):
            items += "</ul>"
        html.append(f"<h2>{t}</h2>{items}")
    out = ROOT / "docs/legal"
    out.mkdir(parents=True, exist_ok=True)
    (out / f"privacy_policy_{lang}.md").write_text("\n".join(md), encoding="utf-8")
    page = (
        f'<!doctype html><html lang="{"zh-Hant-TW" if lang == "zh" else "en"}"><head>'
        '<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
        f"<title>{heading}</title><style>body{{font-family:system-ui,sans-serif;max-width:720px;"
        "margin:2rem auto;padding:0 1rem;line-height:1.7;color:#1b1f24}h1{font-size:1.6rem}"
        "h2{font-size:1.15rem;margin-top:2rem}li{margin:.3rem 0}.u{color:#5b6470}"
        "@media(prefers-color-scheme:dark){body{background:#111418;color:#e4e7eb}.u{color:#9aa3ad}}"
        f'</style></head><body><h1>{heading}</h1><p class="u">{updated}</p>'
        + "".join(html)
        + "</body></html>\n"
    )
    (out / f"privacy_policy_{lang}.html").write_text(page, encoding="utf-8")


if __name__ == "__main__":
    export(0, "zh")
    export(1, "en")
    print("docs/legal/privacy_policy_{zh,en}.{md,html} updated")
