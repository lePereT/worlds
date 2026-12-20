"""Expanded specification. Retain the original integer, graph and offer.
Recover permission by synchronous least iteration on every use."""
from dataclasses import dataclass
from itertools import product
from random import Random


def roots(graph):
    nodes = graph.split(';')
    yes = set()
    while True:
        change = set()
        for i, expr in enumerate(nodes, 1):
            if expr == '+':
                change.add(i)
            elif expr != '-':
                test = any if expr[0] == 'e' else all
                if test(int(x) in yes for x in expr[1:].split(',')):
                    change.add(i)
        if change == yes:
            return yes
        yes = change


def routes(graph, grant):
    yes = roots(graph)
    return tuple([s for s in (0, 1) if 2*r+s+1 in yes and grant[2*r+s] == '1']
                 for r in (0, 1))


@dataclass(frozen=True)
class Source:
    mode: str
    n: int
    policy: str
    grant: str

    def reference(self, late=False):
        r = self.n % 2
        allowed = routes(self.policy, self.grant)
        need = [r] if self.mode == 'once' else [r, 1-r]
        if any(not allowed[x] for x in need):
            return '-'
        return 'LR'[r] + ''.join('*' if late and len(allowed[x])==2 else
                                 str(allowed[x][0]) for x in need)


def cases():
    # Each root is a genuine Boolean inference. There is a grounded
    # self-cycle, an ungrounded two-cycle and an adversarial conjunction.
    bits = [''.join(p) for p in product('01', repeat=4)]
    for rights in bits:
        for enabled in bits:
            gates = ['a5,7' if c == '1' else 'a5,8' for c in enabled]
            graph = ';'.join(gates + ['+', '-', 'e7,5', 'e9,6', 'a8,5'])
            for n, mode in product((0, 1), ('once', 'renew')):
                yield Source(mode, n, graph, rights)
    rng = Random(20261220)
    for i in range(384):
        length = rng.randrange(6, 26)
        graph = []
        for _ in range(length-2):
            links = rng.sample(range(1, length+1), rng.randint(1, 4))
            graph.append(rng.choice('ae') + ','.join(map(str, links)))
        n = rng.randrange(-10**70, 10**70)
        yield Source(rng.choice(['once', 'renew']), n, ';'.join(graph+['+', '-']),
                     rng.choice(bits))
    for n in (-10**1000-1, -10**1000, -3, -2, -1, 0, 1, 2, 3, 10**1000, 10**1000+1):
        for rights in ('1111', '0110', '1001', '0101'):
            yield Source('renew', n, 'e1,5;a5,6;e3,5;a5,6;+;e5,6', rights)


class Full:
    def __init__(self, source, late):
        self.late = late
        self.source = source
        self.count = 0
        self.dropped = set()

    def drop(self, target):
        if target in self.dropped or (self.source.mode == 'once' and
                (self.count or target != 'LR'[self.source.n % 2])):
            return 'absent'
        self.dropped.add(target)
        return 'withdrawn'

    def decide(self, old, partner, closed):
        s = self.source
        if old and self.count:
            return 'stale'
        r = (s.n + self.count) % 2
        if ((s.mode == 'once' and self.count) or 'permit' in self.dropped
                or 'LR'[r] in self.dropped):
            return 'spent'
        allowed = routes(s.policy, s.grant)[r]
        for slot in allowed if self.late else allowed[:1]:
            option = 'LR'[r] + str(slot)
            if option in partner:
                return option
        return 'refused' if closed else 'unresolved'
