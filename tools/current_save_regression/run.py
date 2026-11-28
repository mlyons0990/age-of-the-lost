#!/usr/bin/env python3
"""Run real save-store regressions in an ephemeral project and user-data directory."""
import argparse, hashlib, json, os, pathlib, shutil, subprocess, tempfile
p=argparse.ArgumentParser()
p.add_argument('--project',type=pathlib.Path,required=True,help='Godot project containing scripts/three_d/aotl_save.gd')
p.add_argument('--output',type=pathlib.Path,required=True,help='Directory for logs, results and source identity')
a=p.parse_args(); here=pathlib.Path(__file__).resolve().parent
source=a.project.resolve()/'scripts/three_d/aotl_save.gd'
if not source.is_file():p.error(f'Missing source: {source}')
a.output.mkdir(parents=True,exist_ok=True)
with tempfile.TemporaryDirectory(prefix='aotl-save-regression-') as tmp:
 root=pathlib.Path(tmp); game=root/'project';(game/'scripts/three_d').mkdir(parents=True)
 shutil.copy2(source,game/'scripts/three_d/aotl_save.gd')
 for name in ['project.godot','review.gd']:shutil.copy2(here/name,game/name)
 env=os.environ.copy()
 for var,sub in [('XDG_DATA_HOME','data'),('XDG_CONFIG_HOME','config'),('XDG_CACHE_HOME','cache')]:
  directory=root/sub;directory.mkdir();env[var]=str(directory)
 proc=subprocess.run(['godot','--headless','--path',str(game),'--script','review.gd'],env=env,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
 (a.output/'run.log').write_text(proc.stdout)
 if (game/'results.json').exists():shutil.copy2(game/'results.json',a.output/'results.json')
 (a.output/'source.json').write_text(json.dumps({'source':str(source),'sha256':hashlib.sha256(source.read_bytes()).hexdigest(),'exit_code':proc.returncode},indent=2)+'\n')
 print(proc.stdout,end='')
 raise SystemExit(proc.returncode)
