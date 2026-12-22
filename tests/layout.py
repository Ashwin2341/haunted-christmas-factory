"""Authoring source. Coordinates are x,z in metres. North = -Z."""
from pathlib import Path
import json,html
rooms=[
['Naughty Cells','Punishment Room','Cerberus Room','Prison Kitchen'],
['Production Hall','Candy Storage','Mixing & Repair','Oven Room'],
['Assembly Hall','Wooden Storage','Glue Room','Testing Room'],
['Wrapping Hall','Material Storage','Music Control','Secret Presents'],
['Candle Corridor','Frozen Storage','Torch Chamber','Frozen Relic'],
['Terrace']]
titles=['Naughty Kids’ Prison','Candy Factory','Toy Manufacturing','Gift Wrapping','Frozen Workshop','Snowbound Terrace']
items=[
'''draw1 -12 4 Count the tree ornaments
draw2 -12 7 Count the bells
draw3 -12 10 Count the bows
draw4 -9 12 Count the snowmen
box -3 10 Drawing lock
kitchen 0 7 Kitchen lock
kitchen2 7 0 Kitchen lock
kitchen3 6 13 Kitchen lock
drawer 12 9 Kitchen drawer
fridge 12 4 Locked fridge
stove 4 11 Behind the stove
dial -11 -7 Punishment machine
fuse -11 -4 Maintenance compartment
hint -4 -11 Hound warning
door 13.5 -7 Chamber lock
book 16 -11 Mira’s book
part1 18 -11 Unknown Fragment I
tiny 16 -9 Under the desk
part2 22 -10 Locked drawer
part3 22 -6 Box on the shelf
part4 18 -4 Loose board
part5 15 -4 Behind the bookcase
note 22 -4 Folded note
return 19 -2 Shortcut bolt
switch -2 15 Power panel''',
'''frame -11 6 Wooden frame
ovenhint -4 11 Baker’s orders
band -11 -5 Elastic band
pliers -4 -11 Pliers
handle 4 -11 Handle and trigger
bench 11 -9 Repair bench
candy 11 -4 Candy dispenser
oven 11 7 Gingerbread oven
vial 8 7 Unknown Enchantment I
diagram 6 15 Wiring diagram
wires 4 15 Cable terminals
lever 2 15 Power lever''',
'''gluenote -10 11 Safety poster
pot -11 -8 Empty container
cabkey -4 -10 Cabinet key
cabinet 4 -10 Adhesive cabinet
vat 11 -7 Glue vat
patch 7 7 Test lane
key 7 7 Uniform key''',
'''remote -11 7 Music remote
ledger -10 -10 Elf’s ledger
ribbon -4 -10 Ribbon key
music 10 -8 Music player
gift 11 7 Untagged parcel
wrong 11 4 Tagged parcel
wrong2 11 10 Untagged parcel
keypad 2 15 Lift keypad''',
'''wick0 -1 14 Entrance candle
wick1 -6 10 Mini candle
wick2 -9 3 Mini candle
wick3 -6 -6 Mini candle
wick4 3 -7 Mini candle
wick5 7 2 Mini candle
wick6 8 10 Mini candle
torch 11 -10 Great torch
ice 11 5 Frozen relic
coldnote -5 15 Frost warning''',
'''tree 0 -12 Ancient seal
notice 3 17 Courier’s last stop''']
hide=[[(-3,4),(-4,-4),(3,4),(4,-11)],[(-3,4),(-4,-4),(3,-4),(4,4)],[(-4,5),(-4,-4),(4,-4),(4,4)],[(-4,5),(-4,10),(-4,-4),(-10,-4),(4,-4),(4,-10),(4,4),(4,10)],[(-4,4),(-4,-10),(4,-11),(4,5)],[(-16,10),(16,10)]]
patrol=[[(10,-7),(11,-10),(9,-6),(11,-4)],[(9,5),(7,-7),(-7,-7),(-7,7),(7,7)],[(7,5),(7,-7),(-7,-7),(-7,7),(7,7)],[(8,6),(7,-6),(-7,-7),(-7,7),(7,8)],[(9,-8),(-6,-10),(-10,7),(5,7)],[(0,-9),(11,-9),(11,10),(-11,10),(-11,-9)]]
result=[]
for i in range(6):
 terrace=i==5
 start=[0,17 if terrace else 14]
 things=[]
 for line in items[i].splitlines():
    a,x,z,name=line.split(' ',3);things.append([a,float(x),float(z),name])
 for j,(x,z) in enumerate(hide[i]):things.append(['hide'+str(j),x,z,['Cabinet','Packing table','Stacked boxes'][j%3]])
 if not terrace:things.append(['lift',0,15.6,'Elevator'])
 rects=[] if terrace else [[-13,1,-1,13],[-13,-13,-1,-1],[1,-13,13,-1],[1,1,13,13],[-8,13,8,16],[-8, -1,-5,1],[5,-1,8,1],[-1,-8,1,-5],[-1,5,1,8]]
 if not terrace: rects.extend([[-8,12,-5,14],[5,12,8,14]])
 if i==0:rects.extend([[13,-8,14,-5],[14,-13,23,-2],[18,-2,21,16],[8,13,18,16]])
 if terrace:rects=[[-20,-20,20,20]]
 # Lift landing accessible only at the two mouths. Store custom geometry in the cell grid.
 cells=set()
 for x,y,X,Y in rects:
    for u in range(x,X):
     for v in range(y,Y):
      if not terrace and v==13 and -5<=u<5:continue
      cells.add((u,v))
 if not terrace:
    # Open the landing centre and run a continuous 3m gallery along the south wall.
    cells.update((u,v) for u in range(-8,8) for v in range(13,16))
 if i==0:cells.update((u,13) for u in range(8,13))
 blocks=[[-9,8,2,1.4],[-8,-4,2,2],[8,-10 if i!=3 else -5,1.5,2],[5,9,2,1.5]]
 if i==0: blocks[2]=[4,-4,2,1.5]
 if i==4:blocks=[[-8,7,2,2],[-9,-4,2,2],[6,-4,2,2],[5,9,2,2]]
 if terrace:blocks=[[0,-15,4,4],[-7,-7,2,3],[7,-7,2,3],[-7,6,2,3],[7,6,2,3],[0,1,3,2],[14,0,3,2],[-14,0,3,2]]
 if not terrace:
    for u in range(-8,13 if i==0 else 8):
        if not (-8<=u<-5 or 5<=u<8):blocks.append([u+.5,13,1,.18])
 plan=dict(title=titles[i],rooms=rooms[i],start=start,items=things,patrol=patrol[i],areas=rects,blocks=blocks)
 result.append(plan)
 svg=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="-22 -24 69 48"><rect x="-22" y="-24" width="69" height="48" fill="#142d2d"/><g font-family="Arial" fill="white" font-size=".82">',f'<text x="-20" y="-21.5" font-size="1.55">{i+1}    {titles[i]}     /     N ↑    ·    one square = 1 m</text>']
 for x,z in sorted(cells):svg.append(f'<rect x="{x}" y="{z}" width="1" height="1" fill="#537469" stroke="#375451" stroke-width=".032"/>')
 for x,z,w,h in blocks:svg.append(f'<rect x="{x-w/2}" y="{z-h/2}" width="{w}" height="{h}" fill="#202b38"/>')
 if i==0:svg.append('<path d="M13,-12 A5,5 0 0 0 13,-2 Z" fill="#bf4749" opacity=".65"/>')
 svg.append('<polyline fill="none" stroke="#fdcb76" stroke-width=".15" stroke-dasharray=".4 .2" points="'+' '.join('%s,%s'%v for v in patrol[i]+patrol[i][:1])+'"/>')
 for j,(a,x,z,name) in enumerate(things+[['start',*start,'Entrance checkpoint']]):
    assert (int(x//1),int(z//1)) in cells
    color='#ffd88c' if not a.startswith('hide') else '#91e6ff'
    svg.append(f'<circle cx="{x}" cy="{z}" r=".55" fill="{color}"/><text x="{x}" y="{z+.22}" text-anchor="middle" fill="#142d2d" font-size=".62">{j+1}</text><text x="25" y="{-19+1.34*j}" fill="{color}">{j+1}   {html.escape(name)}</text>')
 for j,n in enumerate(rooms[i]):
    svg.append(f'<text x="{[-12,-12,2,2][j]}" y="{[2,-12,-12,2][j]}">{html.escape(n)}</text>')
 svg.append('<text x="-20" y="22">Gold dashed patrol   /   Blue hiding places   /   Dark cover   /   Red guard zone   /   Mobile drops marked at encounter</text></g></svg>')
 Path('docs/maps/%d.svg'%i).write_text(''.join(svg))
Path('data/plans.json').write_text(json.dumps(result,indent=1))
