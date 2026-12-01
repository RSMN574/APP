"""Build the architecture review PDF from Markdown.

usage: python -I docs/reports/tools/build_report.py
- Converts docs/reports/taiwan_transit_architecture_review.md (a limited Markdown
  subset: headings, paragraphs, lists, pipe tables, code fences, blockquotes,
  images, bold/inline code) into print-ready HTML.
- Inlines diagrams/*.svg so the PDF keeps vector diagrams.
- Prints with headless Chrome (A4, header/footer, page numbers).
- Two passes: pass 1 reads the PDF link annotations of the table of contents to
  find each chapter's page, pass 2 writes those page numbers into the TOC.
"""
import base64
import html
import os
import re
import subprocess
import sys
import zlib

TOOLS = os.path.dirname(os.path.abspath(__file__))
REPORTS = os.path.dirname(TOOLS)
SRC = os.path.join(REPORTS, 'taiwan_transit_architecture_review.md')
OUT_HTML = os.path.join(REPORTS, 'build', 'taiwan_transit_architecture_review.html')
OUT_PDF = os.path.join(REPORTS, 'taiwan_transit_architecture_review.pdf')
CHROME = next(p for p in [
    r'C:\Program Files\Google\Chrome\Application\chrome.exe',
    r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'] if os.path.exists(p))

# ---------------------------------------------------------------- markdown --

def inline(text):
    parts = re.split(r'(`[^`]+`)', text)
    out = []
    for p in parts:
        if p.startswith('`') and p.endswith('`') and len(p) > 1:
            out.append('<code>' + html.escape(p[1:-1]) + '</code>')
        else:
            t = html.escape(p)
            t = re.sub(r'\*\*(.+?)\*\*', r'<strong>\1</strong>', t)
            t = re.sub(r'\[([^\]]+)\]\((https?://[^)]+)\)', r'<a href="\2">\1</a>', t)
            out.append(t)
    return ''.join(out)


def image(src, alt, width=None):
    path = os.path.join(REPORTS, src)
    if src.endswith('.svg'):
        svg = open(path, encoding='utf-8').read()
        svg = re.sub(r'\s(width|height)="[^"]*"', '', svg, count=2)
        svg = re.sub(r'max-width:\s*[\d.]+px;?', '', svg)
        return f'<figure class="diagram">{svg}<figcaption>{html.escape(alt)}</figcaption></figure>'
    data = base64.b64encode(open(path, 'rb').read()).decode()
    style = f' style="width:{width}"' if width else ''
    return (f'<figure class="shot"{style}><img src="data:image/png;base64,{data}" alt="{html.escape(alt)}">'
            f'<figcaption>{html.escape(alt)}</figcaption></figure>')


def slug(n):
    return 'sec-' + str(n)


def convert(md):
    meta = {}
    if md.startswith('---'):
        head, md = md[3:].split('\n---', 1)
        for line in head.strip().splitlines():
            k, v = line.split(':', 1)
            meta[k.strip()] = v.strip()
    lines = md.splitlines()
    out, toc = [], []
    i, sec = 0, 0
    while i < len(lines):
        line = lines[i]
        if not line.strip():
            i += 1
            continue
        if line.startswith('```'):
            j = i + 1
            buf = []
            while j < len(lines) and not lines[j].startswith('```'):
                buf.append(lines[j])
                j += 1
            out.append('<pre><code>' + html.escape('\n'.join(buf)) + '</code></pre>')
            i = j + 1
            continue
        m = re.match(r'^(#{1,4})\s+(.*)$', line)
        if m:
            level = len(m.group(1))
            text = m.group(2)
            sec += 1
            anchor = slug(sec)
            if level <= 2:
                toc.append((level, text, anchor))
            cls = ' class="chapter"' if level == 1 else ''
            out.append(f'<h{level} id="{anchor}"{cls}>{inline(text)}</h{level}>')
            i += 1
            continue
        if line.startswith('|'):
            rows = []
            while i < len(lines) and lines[i].startswith('|'):
                rows.append([c.strip() for c in lines[i].strip().strip('|').split('|')])
                i += 1
            head, body = rows[0], [r for r in rows[2:]]
            def cell(tag, c):
                # 短字串（編號、數字、等級）不換行，避免「1 0」「C 1」斷行
                nw = ' class="nw"' if len(re.sub(r'[`*]', '', c)) <= 5 else ''
                return f'<{tag}{nw}>{inline(c)}</{tag}>'
            cls = []
            if [re.sub(r'\s', '', c) for c in head] == ['欄位', '內容']:
                cls.append('fields')
            if len(body) <= 14:
                cls.append('keep')
            t = f'<table class="{" ".join(cls)}"><thead><tr>' + ''.join(cell('th', c) for c in head) + '</tr></thead><tbody>'
            for r in body:
                t += '<tr>' + ''.join(cell('td', c) for c in r) + '</tr>'
            out.append(t + '</tbody></table>')
            continue
        if line.startswith('>'):
            buf = []
            while i < len(lines) and lines[i].startswith('>'):
                buf.append(lines[i][1:].strip())
                i += 1
            out.append('<blockquote>' + inline(' '.join(buf)) + '</blockquote>')
            continue
        if re.match(r'^\s*(-|\d+\.)\s', line):
            ordered = bool(re.match(r'^\s*\d+\.', line))
            tag = 'ol' if ordered else 'ul'
            items = []
            while i < len(lines) and re.match(r'^\s*(-|\d+\.)\s', lines[i]):
                items.append(re.sub(r'^\s*(-|\d+\.)\s+', '', lines[i]))
                i += 1
            out.append(f'<{tag}>' + ''.join(f'<li>{inline(x)}</li>' for x in items) + f'</{tag}>')
            continue
        imgs = re.findall(r'!\[([^\]]*)\]\(([^)]+)\)(\{width=([\d%]+)\})?', line)
        if imgs and re.fullmatch(r'(\s*!\[[^\]]*\]\([^)]+\)(\{width=[\d%]+\})?\s*)+', line):
            figs = [image(src, alt, w or None) for alt, src, _, w in imgs]
            out.append('<div class="figrow">' + ''.join(figs) + '</div>' if len(figs) > 1 else figs[0])
            i += 1
            continue
        buf = [line]
        i += 1
        while i < len(lines) and lines[i].strip() and not re.match(r'^(#|\||```|>|\s*(-|\d+\.)\s|!\[)', lines[i]):
            buf.append(lines[i])
            i += 1
        out.append('<p>' + inline(' '.join(b.strip() for b in buf)) + '</p>')
    html_out = '\n'.join(out)
    # 小標題與緊接的小表格放在同一個不可分割區塊，避免標題孤立或表格跨頁
    html_out = re.sub(r'(<h[34][^>]*>.*?</h[34]>)\n(<table class="[^"]*keep[^"]*">.*?</table>)',
                      r'<div class="keep-block">\1\2</div>', html_out, flags=re.S)
    return meta, html_out, toc


CSS = r"""
@page { size: A4; margin: 22mm 18mm 20mm 18mm;
  @top-left { content: "台灣通 Taiwan Transit"; font: 600 8.5pt 'Microsoft JhengHei'; color: #1A73E8; }
  @top-right { content: "架構審查與 Design System 報告 v1.0"; font: 8.5pt 'Microsoft JhengHei'; color: #5F6368; }
  @bottom-left { content: "2026-11-19 ・ 內部文件"; font: 8pt 'Microsoft JhengHei'; color: #80868B; }
  @bottom-right { content: "第 " counter(page) " 頁 / 共 " counter(pages) " 頁"; font: 8pt 'Microsoft JhengHei'; color: #5F6368; }
}
@page :first { margin: 0; @top-left { content: none } @top-right { content: none }
  @bottom-left { content: none } @bottom-right { content: none } }
* { box-sizing: border-box; }
html { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
body { font-family: 'Microsoft JhengHei', 'Noto Sans TC', sans-serif; font-size: 10pt;
  line-height: 1.6; color: #1C1C1E; margin: 0; }
.cover { height: 297mm; padding: 0; position: relative; page-break-after: always; background: #F8FAFD; }
.cover .band { height: 92mm; background: #1A73E8; padding: 30mm 22mm 0 22mm; color: #fff; }
.cover .band .kicker { font-size: 11pt; letter-spacing: .2em; opacity: .9; }
.cover .band h1 { font-size: 30pt; margin: 6mm 0 0 0; font-weight: 800; border: 0; color: #fff; padding: 0; }
.cover .band .sub { font-size: 14pt; margin-top: 3mm; }
.cover .meta { padding: 18mm 22mm; }
.cover table { width: 120mm; border: 0; }
.cover td { border: 0; border-bottom: 1px solid #DADCE0; padding: 3mm 2mm; font-size: 10.5pt; }
.cover td:first-child { color: #5F6368; width: 32mm; }
.cover .foot { position: absolute; bottom: 18mm; left: 22mm; right: 22mm; font-size: 8.5pt; color: #5F6368;
  border-top: 2px solid #1A73E8; padding-top: 3mm; }
.toc { page-break-after: always; }
.toc h2 { font-size: 18pt; color: #1A73E8; border: 0; margin-top: 0; }
.toc a { color: #1C1C1E; text-decoration: none; display: flex; gap: 2mm; }
.toc .l1 { font-weight: 700; margin-top: 2.2mm; font-size: 10.5pt; }
.toc .l2 { padding-left: 7mm; font-size: 9.3pt; color: #3C4043; }
.toc .l2 a { color: #3C4043; }
.toc .dots { flex: 1; border-bottom: 1px dotted #9AA0A6; margin-bottom: 1.4mm; }
.toc .pg { min-width: 8mm; text-align: right; font-variant-numeric: tabular-nums; }
h1.chapter { break-before: page; font-size: 19pt; color: #1A73E8; margin: 0 0 5mm 0; padding-bottom: 2.5mm;
  border-bottom: 2px solid #1A73E8; }
h2 { font-size: 13.5pt; color: #174EA6; margin: 7mm 0 3mm; break-after: avoid; }
h3 { font-size: 11pt; color: #1C1C1E; margin: 5mm 0 2mm; break-after: avoid; }
h4 { font-size: 10pt; margin: 4mm 0 1.5mm; break-after: avoid; }
p { margin: 0 0 2.6mm; orphans: 3; widows: 3; }
ul, ol { margin: 0 0 3mm; padding-left: 6mm; }
li { margin: .8mm 0; }
strong { color: #0B3C8C; }
code { font-family: Consolas, 'Microsoft JhengHei', monospace; font-size: 8.6pt; background: #EEF3FB;
  padding: .2mm 1mm; border-radius: 1mm; color: #174EA6; word-break: break-all; }
pre { background: #F1F4F9; border: 1px solid #DADCE0; border-left: 3px solid #1A73E8; border-radius: 2mm;
  padding: 3mm 4mm; white-space: pre-wrap; word-break: break-all; break-inside: avoid; font-size: 8.4pt; line-height: 1.45; }
pre code { background: none; padding: 0; color: #1C1C1E; font-size: 8.4pt; }
table { width: 100%; border-collapse: collapse; margin: 2mm 0 4mm; font-size: 8.6pt; line-height: 1.45; }
thead { display: table-header-group; }
th { background: #1A73E8; color: #fff; font-weight: 600; text-align: left; padding: 1.8mm 2mm; }
td { border-bottom: 1px solid #E3E7ED; padding: 1.6mm 2mm; vertical-align: top; word-break: break-word; }
tr { break-inside: avoid; }
th.nw, td.nw { white-space: nowrap; }
table.keep, .keep-block { break-inside: avoid; }
table.fields { table-layout: fixed; }
table.fields td:first-child, table.fields th:first-child { width: 24mm; white-space: nowrap; color: #174EA6; font-weight: 600; }
table.fields th:first-child { color: #fff; }
tbody tr:nth-child(even) td { background: #F6F9FE; }
blockquote { margin: 2mm 0 4mm; padding: 2.5mm 4mm; background: #FFF4E5; border-left: 3px solid #ED6C02;
  font-size: 8.8pt; color: #5F3A00; border-radius: 1.5mm; }
figure { margin: 3mm 0 5mm; break-inside: avoid; text-align: center; }
figure.diagram svg { width: 100%; height: auto; max-height: 215mm; }
figcaption { font-size: 8.5pt; color: #5F6368; margin-top: 1.5mm; }
.figrow { display: flex; gap: 6mm; justify-content: center; break-inside: avoid; }
.figrow figure.shot { flex: 0 0 auto; }
figure.shot img { width: 100%; max-height: 120mm; object-fit: contain; border: 1px solid #DADCE0; border-radius: 2mm; }
a { color: #1765CC; }
"""


def build_html(meta, body, toc, pages=None):
    pages = pages or {}
    toc_html = ['<section class="toc"><h2>目錄</h2>']
    for level, text, anchor in toc:
        pg = pages.get(anchor, '')
        toc_html.append(f'<div class="l{level}"><a href="#{anchor}"><span>{inline(text)}</span>'
                        f'<span class="dots"></span><span class="pg">{pg}</span></a></div>')
    toc_html.append('</section>')
    cover = f"""<section class="cover">
<div class="band"><div class="kicker">ARCHITECTURE REVIEW ・ CODEBASE AUDIT ・ DESIGN SYSTEM</div>
<h1>{html.escape(meta.get('title', ''))}</h1><div class="sub">{html.escape(meta.get('subtitle', ''))}</div></div>
<div class="meta"><table>
<tr><td>版本</td><td>{html.escape(meta.get('version', ''))}</td></tr>
<tr><td>日期</td><td>{html.escape(meta.get('date', ''))}</td></tr>
<tr><td>審查範圍</td><td>{html.escape(meta.get('scope', ''))}</td></tr>
<tr><td>方法</td><td>靜態程式分析、import 依賴分析、實機擷取（Xiaomi MI 9）、QA 實測數據</td></tr>
<tr><td>原始文件</td><td>docs/reports/taiwan_transit_architecture_review.md</td></tr>
</table></div>
<div class="foot">本報告內容以實際程式碼分析結果為主；所有統計數字可由 docs/reports/tools 中的腳本重現。本階段未修改既有架構程式碼。</div>
</section>"""
    return (f'<!doctype html><html lang="zh-Hant"><head><meta charset="utf-8"><title>{html.escape(meta.get("title", ""))}'
            f' 架構審查報告</title><style>{CSS}</style></head><body>{cover}{"".join(toc_html)}<main>{body}</main></body></html>')


def print_pdf(html_path, pdf_path):
    if os.path.exists(pdf_path):
        os.remove(pdf_path)
    r = subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--no-sandbox', '--no-pdf-header-footer',
                        '--generate-pdf-document-outline', '--virtual-time-budget=10000',
                        f'--print-to-pdf={pdf_path}', 'file:///' + html_path.replace('\\', '/')],
                       capture_output=True, text=True, encoding='utf-8', errors='replace', timeout=300)
    if not os.path.exists(pdf_path):
        sys.exit('PDF not produced: ' + r.stderr[-2000:])


# ------------------------------------------------------------ pdf parsing --

def pdf_objects(data):
    objs = {}
    for m in re.finditer(rb'(\d+) 0 obj\s*(.*?)endobj', data, re.S):
        objs[int(m.group(1))] = m.group(2)
    # 展開 object streams（若存在）
    for num, body in list(objs.items()):
        if b'/Type /ObjStm' in body or b'/Type/ObjStm' in body:
            n = int(re.search(rb'/N (\d+)', body).group(1))
            first = int(re.search(rb'/First (\d+)', body).group(1))
            raw = re.search(rb'stream\r?\n(.*)endstream', body, re.S).group(1)
            dec = zlib.decompress(raw)
            header = dec[:first].split()
            for k in range(n):
                onum, off = int(header[2 * k]), int(header[2 * k + 1])
                end = int(header[2 * k + 3]) if k + 1 < n else len(dec) - first
                objs[onum] = dec[first + off:first + end]
    return objs


def page_order(objs):
    root = next(b for b in objs.values() if re.search(rb'/Type\s*/Catalog', b))
    pages_ref = int(re.search(rb'/Pages (\d+) 0 R', root).group(1))
    order = []

    def walk(n):
        body = objs[n]
        if re.search(rb'/Type\s*/Pages', body):
            kids = re.search(rb'/Kids\s*\[(.*?)\]', body, re.S).group(1)
            for k in re.findall(rb'(\d+) 0 R', kids):
                walk(int(k))
        else:
            order.append(n)
    walk(pages_ref)
    return order


def toc_pages(pdf_path, toc):
    data = open(pdf_path, 'rb').read()
    objs = pdf_objects(data)
    order = page_order(objs)
    index = {n: i + 1 for i, n in enumerate(order)}
    # 名稱目的地（/Dests 或 Names tree）
    named = {}
    for body in objs.values():
        for m in re.finditer(rb'\((sec-\d+)\)\s*\[\s*(\d+) 0 R', body):
            named[m.group(1).decode()] = index.get(int(m.group(2)))
        for m in re.finditer(rb'/(sec-\d+)\s*\[\s*(\d+) 0 R', body):
            named[m.group(1).decode()] = index.get(int(m.group(2)))
    return {a: named[a] for _, _, a in toc if named.get(a)}, len(order)


def main():
    meta, body, toc = convert(open(SRC, encoding='utf-8').read())
    os.makedirs(os.path.dirname(OUT_HTML), exist_ok=True)
    open(OUT_HTML, 'w', encoding='utf-8').write(build_html(meta, body, toc, {a: '00' for _, _, a in toc}))
    print_pdf(OUT_HTML, OUT_PDF)
    pages, total = toc_pages(OUT_PDF, toc)
    print(f'pass1: {total} pages, resolved {len(pages)}/{len(toc)} TOC entries')
    open(OUT_HTML, 'w', encoding='utf-8').write(build_html(meta, body, toc, pages))
    print_pdf(OUT_HTML, OUT_PDF)
    pages2, total2 = toc_pages(OUT_PDF, toc)
    mismatch = [a for a in pages if pages2.get(a) != pages[a]]
    print(f'pass2: {total2} pages, TOC mismatches: {len(mismatch)}')
    print('PDF:', OUT_PDF, os.path.getsize(OUT_PDF), 'bytes')
    for level, text, a in toc:
        if level == 1:
            print(f'  p{pages2.get(a, "?"):>3}  {text}')


if __name__ == '__main__':
    main()
