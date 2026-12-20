from collections import Counter
from itertools import product
from detailed import Full, cases
from lab import isolated


class Run:
    def __init__(self,late=False):
        self.late = late
        self.inbox = []
        self.expected = []
        self.serial = 0

    def event(self, command, outcome):
        self.inbox.append(command)
        self.expected.append(outcome)

    def new(self, pair, other=None):
        word, src = pair
        self.host = {'A': Full(src,self.late)} if word != '-' else {}
        if other:
            other, src = other
            self.host['B'] = Full(src,self.late)
        self.event('NEW '+word+' '+(other or '-'), 'installed')

    def drop(self, k, what):
        self.event(f'DROP {k} {what}', self.host[k].drop(what))

    def call(self, offers='LR', closed=True, fault='ok', k='A', via=None, old=False):
        via = via or k
        if offers in ('L', 'R', 'LR'):
            offers = ''.join(k+v for k in offers for v in '01')
        command = ' '.join(['OLD' if old else 'CALL', k, via, offers,
                            'closed' if closed else 'open'])
        if k not in self.host:
            return self.event(command, 'absent')
        if via != k:
            return self.event(command, 'binding')
        h = self.host[k]
        decision = h.decide(old, offers, closed)
        if len(decision) != 2:
            return self.event(command, decision)
        self.serial += 1
        self.event(command, f'send {k} {decision} {self.serial}')
        route,slot=decision
        owner='B' if fault=='owner' else k
        if fault=='command':
            slot=str(1-int(slot))
        if fault=='route':
            route='L' if route=='R' else 'R'
        stamp=self.serial - (fault=='late')
        check='bad' if fault=='damage' else 'ok'
        ack=f'RET {owner} {route}{slot} {check} {stamp}'
        if fault=='missing':
            ack='TIMEOUT'
        self.event(ack, 'commit' if fault=='ok' else 'failed')
        if fault=='ok':
            h.count+=1

    def size(self, n):
        self.event('SIZE A', str(n))

    def verify(self):
        actual = isolated('receiver', self.inbox)
        for i, (want, got) in enumerate(zip(self.expected, actual)):
            assert want == got, (i,self.inbox[max(0,i-4):i+1],want,got)
        print('Exact agreement on',len(actual),'receiver events')
        totals = Counter(x.split()[0] for x in actual)
        print(' '.join(f'{k}={v}' for k,v in sorted(totals.items())))


def exercise(words,late=False):
    # Regenerate full subjects only in the independent comparator.
    t = Run(late)
    variants={}
    for word, s in zip(words, cases()):
        pair=(word,s)
        t.new(pair)
        t.call()
        if word!='-':
            variants.setdefault(word, pair)
            t.call()
    assert len(variants)==(24 if late else 12)
    masks=[''.join(k for j,k in enumerate(('L0','L1','R0','R1')) if m & (1<<j)) or '-'
           for m in range(16)]
    for word, pair in sorted(variants.items()):
        # Every offer and completeness status at each initial reading.
        for offer,closed in product(masks,(False,True)):
            t.new(pair)
            t.call(offer,closed)
            t.call()
            t.call(old=True)
        for fault in ('owner','route','command','late','damage','missing'):
            t.new(pair,pair)
            t.call(via='B')
            t.call(fault=fault)
            t.call()               # retry after failure
            t.call(old=True)       # stale original
            t.call(k='B')          # same publication, different owner
        for losses in product([False,True],repeat=3):
            t.new(pair,pair)
            for lost,resource in zip(losses,['L','R','permit']):
                if lost: t.drop('A',resource)
            t.call()
            t.call()
            t.call(k='B')
        if len(word)==2:
            t.new(pair)
            t.call()
            t.size(0)
    # Keep two equal services apart while changing the live circumstances.
    pair = variants['R10']
    t.new(pair,pair)
    t.call()
    t.drop('A','R')
    t.call()
    t.call()
    t.call(k='B')
    t.call(k='B')
    t.drop('B','permit')
    t.call(k='B')
    # The catalogue changes without reissuing the subject.
    t.new(pair)
    t.call('-',False)
    t.call('-',True)
    t.call('R')
    t.call('R')
    t.call('L')
    # One successful trace, far longer than the number of residual states.
    t.new(pair)
    for _ in range(1024):
        t.call()
        t.size(10)
    t.call(old=True)
    t.verify()
    print('One-shot final rows 0. Renewing live rows 10 after each of 1024 calls.')
    return variants
