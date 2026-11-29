# Act 1 engine verification — preparation checkpoint

Status: prepared; import and test execution pending at this checkpoint. No full-engine pass is claimed.
Baseline: 376547bc84be5a0a17fae4df4598f65a9e2534f7, art/higgsfield-phase1-heroes-2026-11-20.
Isolated worktree: /workspace/aotl-act1-engine. No shared branch or real save directory touched.

1,419 images/models restored from Git LFS; each byte length and SHA-256 verified before writing.
This pinned revision has no artwork submodule; it predates the later age-of-the-lost-art layout.
Godot 4.6.3 is importing the restored assets. Nonruntime art/docs/previews/references/backups directories
are locally ignored during import. Headless screenshot waits are skipped; no visual result is implied.

The original verify_campaign_act test force-activates missing quests, teleports and force-kills monsters.
verify_act1_unlocks removes only the forced activation and checks actual main/side unlock transitions.
It STILL teleports and force-kills: neither suite is an unassisted playthrough or balance acceptance.
The 28-row acceptance CSV keeps these distinctions explicit. Objective text sometimes describes more
than the generic data completion handler; those rows need gameplay review before calling Act 1 complete.

Use separate XDG_DATA_HOME, XDG_CONFIG_HOME and XDG_CACHE_HOME directories for engine tests: they create
new characters and can overwrite test saves. Never use the live game's user-data directory.
Copy verify_act1_unlocks.gd into the isolated Godot project's tests directory, then run:

    godot --headless --path /path/to/isolated/project --script tests/verify_act1_unlocks.gd -- --act=1

Set the isolated XDG environment first. Import the project with --headless --editor --import before running.
The test's runtime summary and errors must be inspected; static 196/196 checks do not replace engine results.

Workspace resume: check /workspace/act1-engine-evidence/import.log, suite_status.json and suite logs before
repeating any command. The preparation's process IDs are ephemeral and must not be reused after restart.
Do not restart downloads blindly: all required model/image payloads are already hydrated and verified.
