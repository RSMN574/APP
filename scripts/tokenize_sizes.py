"""把「剛好等於 Token 刻度」的尺寸寫死值換成 Design Token（視覺零變化）。

用法：python scripts/tokenize_sizes.py <file.dart> [...]

只替換完全相等的值；不在刻度上的值（例如 fontSize 13、15、18）保留，
由設計決定要對齊到哪一級後再手動調整。
"""
import re
import sys

SPACING = {'4': 'xs', '8': 'sm', '12': 'md', '16': 'lg', '20': 'xl20', '24': 'xl', '32': 'xxl'}
RADIUS = {'8': 'sm', '12': 'md', '16': 'lg', '20': 'xl'}
FONT = {'12': 'bodySmall', '14': 'bodyMedium', '16': 'bodyLarge', '20': 'titleLarge',
        '24': 'headlineLarge', '32': 'displayLarge'}
NUM = r"(\d+)(?:\.0)?"

RULES = [
    (re.compile(r"\bfontSize: " + NUM + r"(?=\s*[,)\n])"),
     lambda m: f"fontSize: AppTypography.{FONT[m.group(1)]}" if m.group(1) in FONT else m.group(0)),
    (re.compile(r"\bBorderRadius\.circular\(" + NUM + r"\)"),
     lambda m: f"BorderRadius.circular(AppRadius.{RADIUS[m.group(1)]})" if m.group(1) in RADIUS else m.group(0)),
    (re.compile(r"\bRadius\.circular\(" + NUM + r"\)"),
     lambda m: f"Radius.circular(AppRadius.{RADIUS[m.group(1)]})" if m.group(1) in RADIUS else m.group(0)),
    (re.compile(r"\bSizedBox\((height|width): " + NUM + r"\)"),
     lambda m: f"SizedBox({m.group(1)}: AppSpacing.{SPACING[m.group(2)]})" if m.group(2) in SPACING else m.group(0)),
    (re.compile(r"\bEdgeInsets\.all\(" + NUM + r"\)"),
     lambda m: f"EdgeInsets.all(AppSpacing.{SPACING[m.group(1)]})" if m.group(1) in SPACING else m.group(0)),
]

IMPORT = "import 'package:com.rsmn574.app/const/app_design_tokens.dart';"

for path in sys.argv[1:]:
    src = open(path, encoding='utf-8').read()
    total = 0
    for pat, fn in RULES:
        src, n = pat.subn(fn, src)
        total += n
    # subn 也計入沒變的比對；重新計算實際替換數
    if total and 'app_design_tokens.dart' not in src:
        lines = src.split('\n')
        last = max(i for i, l in enumerate(lines) if l.startswith('import '))
        lines.insert(last + 1, IMPORT)
        src = '\n'.join(lines)
    open(path, 'w', encoding='utf-8').write(src)
    print(path)
