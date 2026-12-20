from collections import Counter
from itertools import product

from detailed import cases
from lab import contribute, isolated


def build(late=False):
    inputs = list(cases())
    numbers = contribute('number.py', [str(s.n) for s in inputs])
    policies = contribute('permission.lua', [s.policy for s in inputs])
    assert len(numbers) == len(policies) == len(inputs)
    proposals = [' '.join([('~' if late else '')+s.mode, str(s.n), a, s.policy, b, s.grant])
                 for s, a, b in zip(inputs, numbers, policies)]
    tampered = [
        'once 17 8,0 +;+;+;+ 1,1,1,1 1111',      # wrong remainder
        'once 17 7,1 +;+;+;+ 1,1,1,1 1111',      # wrong quotient
        'once -3 -1,1 +;+;+;+ 1,1,1,1 1111',     # truncation
        'once 1 0,1 +;+;+;+ 1,1,0,1 1111',       # hidden admitted alternative
        'once 0 0,0 e1;+;+;+ 1,1,1,1 1111',      # cycle without basis
        'once 0 0,0 a2,3;+;-;+ 2,1,0,1 1111',    # omitted conjunction
        'once 0 0,0 e2;+;-;+ 0,1,0,1 1111',      # suppressed closure
        'once 0 0,0 +;+;+;+ 1,1,1 1111',         # omitted challenge
        'once 0 0,0 e7;+;+;+ 2,1,1,1 1111',      # bad reference
        'renew 1 0,1 +;+;+;+ 1,1,1,1 111',       # partial authority
        'once 1 0,1 +;+;+;+ 1,1,1,1 1111 old',   # extra evidence
    ]
    out = isolated('establish', proposals + tampered)
    assert out[len(inputs):] == ['invalid']*len(tampered)
    words = out[:len(inputs)]
    for s, w in zip(inputs, words):
        assert w == s.reference(late), (s, w)
    counts = Counter(words)
    expected = {r+s for r in 'LR' for i in (1,2)
                for s in map(''.join, product('01*' if late else '01',repeat=i))}
    assert set(counts) == expected | {'-'}
    print('Private formations', len(inputs), 'admitted', len(inputs)-counts['-'],
          'incomplete coverage', counts['-'], 'corruptions rejected', len(tampered))
    print('Distinct successful publications',len(expected),'maximum bytes',max(map(len,words)))
    print('Contributors and checker exited. All three temporary directories removed.')
    return words
