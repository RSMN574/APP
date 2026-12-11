import re,json,pathlib,subprocess
root=pathlib.Path('.')
pats={'AppBar':r'(?<![A-Za-z])AppBar\(|SliverAppBar\(','Card':r'(?<![A-Za-z])Card\(','ListTile':r'(?<![A-Za-z])ListTile\(','SnackBar':r'(?<![A-Za-z])SnackBar\(','AlertDialog':r'(?<![A-Za-z])AlertDialog\(|(?<![A-Za-z])showDialog\(','BottomSheet':r'(?<![A-Za-z])showModalBottomSheet\(','Expansion':r'(?<![A-Za-z])ExpansionTile\(','radius':r'BorderRadius\.circular\(\s*\d','edge':r'EdgeInsets\.(all|symmetric|only|fromLTRB)\(\s*[^)]*\d','font':r'fontSize:\s*\d','colors':r'Colors\.(?!transparent)\w+|Color\(0x'}
rows=[]
for p in sorted(root.glob('lib/**/*.dart')):
    s=p.as_posix()
    if 'l10n/' in s or 'design_system/' in s or s.endswith('.g.dart'): continue
    t=p.read_text(encoding='utf-8',errors='replace')
    c={k:len(re.findall(v,t)) for k,v in pats.items()}
    if sum(c.values()): rows.append((s,c))
rows.sort(key=lambda r:-(sum(r[1][k]*5 for k in ['AppBar','Card','ListTile','SnackBar','AlertDialog','BottomSheet','Expansion'])+r[1]['colors']+r[1]['font']))
keys=list(pats)
print('file',*keys)
for s,c in rows[:60]: print(s.replace('lib/features/',''),*[c[k] for k in keys])
