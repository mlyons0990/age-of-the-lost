import json,argparse
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('--project',type=Path,default=Path(__file__).parent);p.add_argument('--output',type=Path,required=True);a=p.parse_args();r=a.project
read=lambda n:json.loads((r/n).read_text())
qs=read('data/quests.json')['quests'];qmap={q['id']:q for q in qs};act={k:v for k,v in qmap.items() if k.startswith('Q_A01_')};built=read('data/campaign_built.json');npcs=read('data/npcs.json');rows=[]
def check(ok,why):rows.append({'passed':bool(ok),'requirement':why})
check(len(qmap)==len(qs),'Quest identifiers are unique')
seen=set();todo=['Q_A01_01']
while todo:
 k=todo.pop()
 if k in seen or k not in qmap:continue
 seen.add(k);q=qmap[k];todo.extend(q.get('also',[]));todo.extend([q['next']] if q.get('next') else [])
for k,q in act.items():
 check(k in seen,k+' reachable through next/also unlocks')
 for target in q.get('also',[])+([q['next']] if q.get('next') else []):check(target in qmap,k+' target exists: '+target)
 for step in q.get('steps',{}).values():
  for m in step.get('markers',[]):
   z=m.get('zone');check(bool(z) and (r/'assets/zones'/f'{z}.json').exists(),k+' marker zone exists: '+str(z))
   if m.get('npc'):check(any(n['id']==m['npc'] for n in npcs['zones'].get(z,[])),k+' marker NPC exists: '+m['npc'])
zone_ids={z for z,v in built.items() if v.get('zid','').startswith('ACT01_')};zone_ids.add('crownsfall')
zones={z:read(f'assets/zones/{z}.json') for z in zone_ids}
seen_z=set();todo=['crownsfall']
while todo:
 z=todo.pop()
 if z in seen_z or z not in zones:continue
 seen_z.add(z);todo.extend(e['to'] for e in zones[z].get('exits',[]))
for z,d in zones.items():
 check(z in seen_z,z+' reachable by Act 1 exits from Crownsfall')
 for e in d.get('exits',[]):check((r/'assets/zones'/f"{e['to']}.json").exists(),z+' exit destination exists: '+e['to'])
report={'scope':'Static references/reachability only, not quest mechanics, walking, rendering, pacing or campaign acceptance','act1_quests':len(act),'act1_zones':len(zone_ids),'checks':len(rows),'failures':sum(not x['passed'] for x in rows),'results':rows}
a.output.write_text(json.dumps(report,indent=2)+'\n');print({k:v for k,v in report.items() if k!='results'})
for row in rows:
 if not row['passed']:print(row)
