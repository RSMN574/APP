"""Card(... child: Padding(padding: P, child: X)) -> AppCard(..., padding: P, child: X).

用法：python card2app.py <file> <line> [keep_args逗號分隔]
"""
import sys

BACKSLASH = chr(92)


def skip_string(s, j):
    q = s[j]
    j += 1
    while s[j] != q:
        if s[j] == BACKSLASH:
            j += 1
        j += 1
    return j


def match(s, i):
    d = 0
    j = i
    while j < len(s):
        c = s[j]
        if c in "'\"":
            j = skip_string(s, j)
        elif c in '([{':
            d += 1
        elif c in ')]}':
            d -= 1
            if d == 0:
                return j
        j += 1
    raise ValueError('unbalanced')


def args(s, a, b):
    out = []
    d = 0
    start = a + 1
    j = a + 1
    while j < b:
        c = s[j]
        if c in "'\"":
            j = skip_string(s, j)
        elif c in '([{':
            d += 1
        elif c in ')]}':
            d -= 1
        elif c == ',' and d == 0:
            out.append(s[start:j])
            start = j + 1
        j += 1
    if s[start:b].strip():
        out.append(s[start:b])
    return [x.strip() for x in out]


def named(parts):
    return {x.split(':', 1)[0].strip(): x.split(':', 1)[1].strip() for x in parts}


def transform(s, line, keep=('margin', 'color'),
              drop=('elevation', 'shape', 'clipBehavior')):
    lines = s.split('\n')
    off = sum(len(l) + 1 for l in lines[:line - 1])
    i = s.index('Card(', off)
    assert not s[i - 1].isalnum(), 'not a bare Card('
    o = i + 4
    c = match(s, o)
    a = named(args(s, o, c))
    child = a['child']
    extra = {}
    if child.startswith('Padding('):
        po = child.index('(')
        pc = match(child, po)
        assert child[pc + 1:].strip() == '', 'Padding has trailing text'
        pn = named(args(child, po, pc))
        extra['padding'] = pn['padding']
        child = pn['child']
    else:
        extra['padding'] = 'EdgeInsets.zero'
    parts = []
    for k, v in a.items():
        if k == 'child' or k in drop:
            continue
        if k not in keep:
            raise ValueError('unexpected arg ' + k)
        parts.append(f'{k}: {v}')
    parts += [f'{k}: {v}' for k, v in extra.items()]
    parts.append(f'child: {child}')
    return s[:i] + 'AppCard(' + ', '.join(parts) + ',)' + s[c + 1:]


if __name__ == '__main__':
    p = sys.argv[1]
    ln = int(sys.argv[2])
    keep = tuple(sys.argv[3].split(',')) if len(sys.argv) > 3 else ('margin', 'color')
    src = open(p, encoding='utf-8').read()
    open(p, 'w', encoding='utf-8', newline='').write(transform(src, ln, keep))
    print('ok', p, ln)
