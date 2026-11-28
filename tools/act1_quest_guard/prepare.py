from pathlib import Path
import re,json,hashlib,argparse
r=Path(__file__).parent
parser=argparse.ArgumentParser();parser.add_argument('--project',type=Path,required=True);args=parser.parse_args()
src=(args.project/'scripts/game/game_director.gd').read_text()
fixed=src.replace('func complete_quest(id: String) -> void:\n\tvar q := quest_def(id)\n','func complete_quest(id: String) -> void:\n\tvar q := quest_def(id)\n\t# Deferred or repeated callbacks must not re-award rewards or reset successors.\n\tif q.is_empty() or state.quest_state(id) not in ["active", "ready"]: return\n')
(r/'game_director.gd').write_text(fixed)
q=json.load(open(args.project/'data/quests.json'))['quests'][0]
(r/'quest.json').write_text(json.dumps(q,indent=2))
for name,text in [('original',src),('fixed',fixed)]:
 d=r/name;d.mkdir(exist_ok=True)
 method=re.search(r'^func complete_quest\(.*?(?=^## The quest)',text,re.M|re.S).group(0)
 (d/'host.gd').write_text((r/'host_prelude.gd').read_text()+'\n'+method)
 (d/'project.godot').write_text('config_version=5\n[application]\nconfig/name="AOTL quest guard fixture"\n')
 for f in ['quest.json','test.gd']:(d/f).write_text((r/f).read_text())
(r/'manifest.json').write_text(json.dumps({'base_commit':'376547bc84be5a0a17fae4df4598f65a9e2534f7','source':'game/crownsfall_lootslice/scripts/game/game_director.gd','original_sha256':hashlib.sha256(src.encode()).hexdigest(),'fixed_sha256':hashlib.sha256(fixed.encode()).hexdigest(),'scope':'Exact extracted complete_quest method; stubbed state/UI/world dependencies; not full-world integration'},indent=2))
