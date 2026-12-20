"""Try all identifications under one common distinguishing experiment."""
from itertools import combinations, product
from detailed import cases, routes
from lab import isolated


def trial(words):
    # No catalogue differences can rescue a missing decision. Force each
    # needed command uniquely by policy with every grant available.
    force = {}
    for w,s in zip(words,cases()):
        if w=='-' or s.grant!='1111':
            continue
        need=[s.n%2] if s.mode=='once' else [0,1]
        if all(len(routes(s.policy,s.grant)[r])==1 for r in need):
            force[w]=s
    assert len(force)==12
    script=[]
    points={}
    stamp=0
    # The partner is deliberately ignorant of the integer and graph.
    # Both routes always offered. Echo genuine commands and try a second call.
    for w in sorted(force):
        script.append('NEW '+w+' -')
        points[w]=[]
        for step in [0,1]:
            points[w].append(len(script))
            script.append('CALL A A L0L1R0R1 closed')
            if step==0 or len(w)==3:
                r=w[0] if step==0 else ('R' if w[0]=='L' else 'L')
                stamp+=1
                script.append(f'RET A {r}{w[step+1]} ok {stamp}')
    replies=isolated('receiver',script)

    def read(i):
        if replies[i]=='spent':
            return 'spent'
        assert replies[i].startswith('send A ') and replies[i+1]=='commit'
        return replies[i].split()[2]

    observed={w:tuple(read(i) for i in pos) for w,pos in points.items()}
    first=second=0
    # Destructive substitution. For every pair use the same surviving
    # word for both. At the first discrepancy all preceding replies agree.
    # Compare with the full private obligation, even if the host would
    # accept both routes. A different slot can fail with equal public ack.
    for x,y in combinations(force,2):
        def first_bad(source, surviving):
            s=force[source]
            both=routes(s.policy,s.grant)
            for i,answer in enumerate(observed[surviving]):
                if s.mode=='once' and i==1:
                    if answer!='spent': return i
                else:
                    r=(s.n+i)%2
                    if answer!='LR'[r]+str(both[r][0]): return i
        assert first_bad(x,x) is None and first_bad(y,y) is None
        loss=first_bad(x,y)
        assert loss is not None and first_bad(y,x)==loss
        first+=loss==0
        second+=loss==1
    assert first+second==66
    print('Pair collapses exposed',first+second,'of 66. First call',first,'second call',second)
    for a,b in [('L00','R00'),('L00','L10'),('L00','L01'),('L00','L0')]:
        print('Merge rejected',a,observed[a],b,observed[b])

    # In the weaker private-choice contract there are two incomparable
    # minimal two-class partitions, although every public answer is yes.
    allowed=[{'L'},{'L','R'},{'R'}]
    ok=[]
    for x,y in product((0,1),repeat=2):
        labels=(0,x,y)
        if all(set.intersection(*(allowed[j] for j in range(3) if labels[j]==label))
               for label in set(labels)):
            ok.append(labels)
    assert ok==[(0,0,1),(0,1,1)]
    print('One-class strategy impossible. Incomparable two-class choices',ok)

    # Changing the contract to late substitution after revocation is
    # unsound. The published decision is the same before the edit.
    a,b='+;-;+;+','+;+;+;+'
    assert [routes(g,'1111')[0][0] for g in (a,b)]==[0,0]
    after=[bool(routes(g,'0111')[0]) for g in (a,b)]
    assert after==[False,True]
    print('Wider contract fails as expected. Substitute after withdrawal:',after)


def delayed(words, original):
    # Distinguish all delayed readings by offering an adversarial subset
    # of command slots, either immediately or after one full success.
    from traces import Run
    all_commands = 'L0L1R0R1'
    variants={}
    for word,s in zip(words,cases()):
        if word!='-' and s.grant=='1111':
            variants[word]=(word,s)
    assert len(variants)==24
    t=Run(True)
    tests={}
    for word,pair in sorted(variants.items()):
        tests[word]=[]
        for step,offer in product([0,1],['L0R0','L1R1',all_commands]):
            t.new(pair)
            if step:
                t.call()
            tests[word].append(len(t.inbox))
            t.call(offer)
    actual=isolated('receiver',t.inbox)
    assert actual==t.expected
    def answer(index):
        value=actual[index]
        return value.split()[2] if value.startswith('send ') else value
    def result(w):
        return [answer(index) for index in tests[w]]
    early=late=0
    for a,b in combinations(variants,2):
        x,y=result(a),result(b)
        assert x!=y
        if x[:3]==y[:3]: late+=1
        else: early+=1
    print('Delayed pair collapses exposed',early+late,'of 276. First call',early,
          'second call',late)
    # Find two genuinely published subjects. Before late selection their
    # route is the same, but only one admits the remaining partner.
    found={}
    for s,x,y in zip(cases(),original,words):
        if s.grant=='1111' and x=='L00' and y in ('L00','L*0'):
            found[y]=s
    assert len(found)==2
    for delayed_choice in (False,True):
        t=Run(delayed_choice)
        at=[]
        for word in ('L00','L*0'):
            s=found[word]
            t.new((word if delayed_choice else 'L00',s))
            at.append(len(t.inbox))
            t.call('L1')
            t.call('L0L1R0R1')
        answers=isolated('receiver',t.inbox)
        assert t.expected==answers
        print('Partner now offers L1 only. Delayed selection', delayed_choice,
              'outcomes', [answers[i] for i in at])
