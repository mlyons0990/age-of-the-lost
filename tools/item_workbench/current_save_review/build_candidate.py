from pathlib import Path
import shutil,difflib,hashlib,json
root=Path(__file__).parent
src=(root/'aotl_save.gd').read_text()
patched=src.replace('if cf.load(PATH) == OK:', 'if cf.load(PATH) == OK and not cf.get_sections().is_empty():').replace('if cf.load(PATH + ".bak") == OK:', 'if cf.load(PATH + ".bak") == OK and not cf.get_sections().is_empty():')
needle='static func commit(cf: ConfigFile) -> bool:\n'
patched=patched.replace(needle,needle+'\t# Refuse future-version data, including a stale caller writing over a newer disk save.\n\tif int(cf.get_value("meta", "version", 0)) > VERSION: return false\n\tvar existing := ConfigFile.new()\n\tif existing.load(PATH) == OK and int(existing.get_value("meta", "version", 0)) > VERSION: return false\n')
(root/'candidate').mkdir(exist_ok=True)
(root/'candidate/aotl_save.gd').write_text(patched)
for name in ['project.godot','review.gd']:shutil.copy2(root/name,root/'candidate'/name)
(root/'proposed_fix.patch').write_text(''.join(difflib.unified_diff(src.splitlines(True),patched.splitlines(True),fromfile='a/game/crownsfall_lootslice/scripts/three_d/aotl_save.gd',tofile='b/game/crownsfall_lootslice/scripts/three_d/aotl_save.gd')))
(root/'source_manifest.json').write_text(json.dumps({'repository':'mlyons0990/age-of-the-lost','branch':'art/higgsfield-phase1-heroes-2026-11-20','commit':'376547bc84be5a0a17fae4df4598f65a9e2534f7','path':'game/crownsfall_lootslice/scripts/three_d/aotl_save.gd','original_sha256':hashlib.sha256(src.encode()).hexdigest(),'candidate_sha256':hashlib.sha256(patched.encode()).hexdigest()},indent=2)+'\n')
