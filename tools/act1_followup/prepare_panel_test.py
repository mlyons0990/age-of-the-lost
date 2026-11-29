from pathlib import Path
import argparse,re,shutil
p=argparse.ArgumentParser();p.add_argument('--source',type=Path,required=True);p.add_argument('--output',type=Path,required=True);a=p.parse_args()
s=a.source.read_text();a.output.mkdir(parents=True,exist_ok=True)
methods=re.search(r'^func _place(?:_later)?\(.*?(?=^func close_panel)',s,re.M|re.S).group(0)
schedule=re.search(r'^\t_place(?:_later)?\.call_deferred\(.*$',s,re.M).group(0)
(a.output/'host.gd').write_text('extends Node\nvar root: Control\nfunc schedule(pc: Control, kind: String):\n'+schedule+'\n\n'+methods)
(a.output/'project.godot').write_text('config_version=5\n[application]\nconfig/name="AOTL panel lifecycle regression"\n')
shutil.copy2(Path(__file__).parent/'test.gd',a.output/'test.gd')
