"""Render docs/reports/diagrams/*.mmd to SVG + PNG with headless Chrome + Mermaid.

usage: python -I docs/reports/tools/render_diagrams.py
Requires: Google Chrome (or Edge) installed; network access to cdn.jsdelivr.net
for mermaid@11. Output: docs/reports/diagrams/<name>.svg and <name>.png
"""
import html
import os
import re
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIAGRAMS = os.path.join(ROOT, 'diagrams')
CHROME_CANDIDATES = [
    r'C:\Program Files\Google\Chrome\Application\chrome.exe',
    r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',
]
CHROME = next(p for p in CHROME_CANDIDATES if os.path.exists(p))

PAGE = """<!doctype html><html><head><meta charset="utf-8">
<style>body{margin:0;background:#fff;font-family:'Microsoft JhengHei','Noto Sans TC',sans-serif}
#out{display:inline-block;padding:16px}</style>
<script src="https://cdn.jsdelivr.net/npm/mermaid@11/dist/mermaid.min.js"></script></head>
<body><div id="out"><pre class="mermaid">%s</pre></div>
<script>
mermaid.initialize({startOnLoad:false, securityLevel:'loose', theme:'base',
  fontFamily:"'Microsoft JhengHei','Noto Sans TC',sans-serif",
  flowchart:{htmlLabels:false, curve:'basis', nodeSpacing:40, rankSpacing:50},
  sequence:{useMaxWidth:false, mirrorActors:false},
  themeVariables:{primaryColor:'#E8F0FE', primaryBorderColor:'#1A73E8',
    primaryTextColor:'#1C1C1E', lineColor:'#5F6368', secondaryColor:'#EEF3FB',
    tertiaryColor:'#F8FAFD', clusterBkg:'#F8FAFD', clusterBorder:'#9AB8EC',
    noteBkgColor:'#FFF4E5', noteBorderColor:'#ED6C02', actorBkg:'#E8F0FE',
    actorBorder:'#1A73E8', fontSize:'15px'}});
mermaid.run({querySelector:'.mermaid'}).then(()=>{document.title='DONE'})
  .catch(e=>{document.body.innerHTML='<pre id=err>'+e+'</pre>';document.title='ERR'});
</script></body></html>"""


def chrome(args):
    return subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--no-sandbox',
                           '--hide-scrollbars', '--virtual-time-budget=15000'] + args,
                          capture_output=True, text=True, encoding='utf-8',
                          errors='replace', timeout=120)


def main():
    names = sorted(f[:-4] for f in os.listdir(DIAGRAMS) if f.endswith('.mmd'))
    ok = True
    for name in names:
        src = open(os.path.join(DIAGRAMS, name + '.mmd'), encoding='utf-8').read()
        with tempfile.TemporaryDirectory() as tmp:
            page = os.path.join(tmp, 'p.html')
            open(page, 'w', encoding='utf-8').write(PAGE % html.escape(src))
            dom = chrome(['--dump-dom', 'file:///' + page.replace('\\', '/')]).stdout
            m = re.search(r'<svg[\s\S]*?</svg>', dom)
            if not m or 'id="err"' in dom:
                print('FAILED', name, re.findall(r'<pre id="?err"?>([\s\S]*?)</pre>', dom)[:1])
                ok = False
                continue
            svg = m.group(0)
            if 'xmlns=' not in svg[:200]:
                svg = svg.replace('<svg', '<svg xmlns="http://www.w3.org/2000/svg"', 1)
            svg_path = os.path.join(DIAGRAMS, name + '.svg')
            open(svg_path, 'w', encoding='utf-8').write(svg)
            # PNG（2x）供 Markdown 預覽使用。
            vb = re.search(r'viewBox="([\d.\-]+) ([\d.\-]+) ([\d.]+) ([\d.]+)"', svg)
            w, h = (int(float(vb.group(3))) + 32, int(float(vb.group(4))) + 32) if vb else (1400, 1000)
            img_page = os.path.join(tmp, 'i.html')
            open(img_page, 'w', encoding='utf-8').write(
                '<!doctype html><html><head><meta charset="utf-8"><style>body{margin:16px;background:#fff}</style>'
                '</head><body>' + svg + '</body></html>')
            png_path = os.path.join(DIAGRAMS, name + '.png')
            chrome(['--force-device-scale-factor=2', f'--window-size={w},{h}',
                    f'--screenshot={png_path}', 'file:///' + img_page.replace('\\', '/')])
            print('OK', name, f'{w}x{h}', os.path.getsize(svg_path), 'bytes svg',
                  os.path.getsize(png_path) if os.path.exists(png_path) else 'no png')
    sys.exit(0 if ok else 1)


if __name__ == '__main__':
    main()
