from itertools import permutations
import json,pathlib
def get(k):return json.loads(pathlib.Path('data/'+k+'.json').read_text())
s=get('story')
assert len(s['memory'])==5 and len(s['opening'])==4
for k in ['opening','memory','book']:
 assert all(w not in str(s[k]).lower() for w in ('cannon','weapon','gun'))
assert [''.join(a) for a in permutations('0123') if a.index('0')<a.index('2')<a.index('3') and a.index('1')==a.index('0')+1]==['0123']
assert ''.join(dict(tree='7',bell='3',gift='5',snow='2')[i] for i in ('bell','tree','snow','gift'))=='3725'
assert len(get('plans'))==len(list(pathlib.Path('docs/maps').glob('*.svg')))==6
for i,d in enumerate(get('plans')):
 assert any(a[0].startswith('hide') for a in d['items'])
 assert len(set(a[0] for a in d['items']))==len(d['items'])
assert 5*12+30+3*10==120
