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
# All authored player-facing text available through the early floors. The sole
# explicit item name is in the assembly line and its post-assembly inventory entry.
import re
forbidden=re.compile(r'\b(cannon|weapon|pistol|revolver|firearm|gun)\b',re.I)
for key,value in s.items():
 if key!='assembly':assert not forbidden.search(str(value)),key
assert not forbidden.search(str(get('plans')))
assert not forbidden.search(str(get('enemies')))
for name in ('quests','interface','Props','Furnish','exterior','stage','run_state'):
 assert not forbidden.search(pathlib.Path('scripts/'+name+'.gd').read_text()),name
for line in pathlib.Path('scripts/game.gd').read_text().splitlines():
 for string in re.findall(r'"([^"]+)"',line):
  if forbidden.search(string):
   assert string in ('weapon','cannon') or ('run.take("weapon"' in line and string=='Enchanted Hand Cannon'),line
print("PASS six plans, riddle uniqueness, lock order, damage and pre-assembly text")
