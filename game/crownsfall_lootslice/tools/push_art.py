"""Push lossless art to the art repository (mlyons0990/age-of-the-lost-art) a few zones at a time (owner 11-28).

The art repo holds what is too big for the game repo, never re-encoded lossily:
  source/act1_zones/<zone>/  master.png (Higgsfield master as generated), upscaled/*.png (the 9 Bytedance 4K
                             sections exactly as downloaded), plan.png, walk.json, sections.json, pick.json
  tiles/<zone>/              the game's streamed tiles (lossless PNG), mounted in the game at res://assets/art/tiles/
Each batch is committed from a throwaway partial clone (no existing blobs are downloaded), pushed, and deleted, so the
local disk only ever holds one batch.
usage: python tools/push_art.py source|tiles zone [zone ...]"""
import json, os, shutil, subprocess, sys, tempfile

REPO = "https://github.com/mlyons0990/age-of-the-lost-art"
ART = os.path.abspath("../../art/higgsfield_2026-11/act1_zones")
TRAILER = "\n\nCo-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>\nClaude-Session: https://claude.ai/code/session_01HXUneWBipxvB69FSMXEcEC"
what, zones = sys.argv[1], sys.argv[2:]

def run(*a, cwd=None):
    r = subprocess.run(list(a), cwd=cwd, capture_output=True, text=True)
    if r.returncode: raise SystemExit(" ".join(a) + "\n" + r.stderr[-2000:])
    return r.stdout

tmp = tempfile.mkdtemp(prefix="artpush_", dir="/home/user")
try:
    run("git", "clone", "-q", "--filter=blob:none", "--depth", "1", "--no-checkout", REPO, tmp)
    run("git", "sparse-checkout", "set", "--no-cone", "/README.md", cwd=tmp)
    run("git", "checkout", "-q", "main", cwd=tmp)
    urls = json.load(open(os.path.join(ART, "upscale_urls.json")))
    for z in zones:
        if what == "source":
            d = os.path.join(tmp, "source/act1_zones", z); os.makedirs(os.path.join(d, "upscaled"), exist_ok=True)
            pick = json.load(open(os.path.join(ART, z, "pick.json")))["master"]
            shutil.copy(os.path.join(ART, pick), os.path.join(d, "master.png"))
            for f in ("walk.json", "walk_seed.json", "pick.json"):
                if os.path.exists(os.path.join(ART, z, f)): shutil.copy(os.path.join(ART, z, f), d)
            shutil.copy(os.path.join(ART, z, "sections", "sections.json"), d)
            shutil.copy(os.path.join(ART, z, f"plan_{z}.png"), os.path.join(d, "plan.png"))
            for n, u in urls.items():
                if n.rsplit("_s", 1)[0] == z:
                    run("curl", "-sf", "-o", os.path.join(d, "upscaled", n + ".png"), u)
        else:
            src = os.path.abspath(f"assets/art/tiles/{z}") if os.path.isdir(f"assets/art/tiles/{z}") else os.path.abspath(f"assets/zones/{z}")
            d = os.path.join(tmp, "tiles", z); os.makedirs(d, exist_ok=True)
            for f in sorted(os.listdir(src)):
                if (f.startswith("t_") or f.startswith("d_")) and f.endswith(".png"): shutil.copy(os.path.join(src, f), d)
    run("git", "sparse-checkout", "disable", cwd=tmp) if False else None
    run("git", "add", "--sparse", "-A", ".", cwd=tmp)
    msg = f"{'Source art' if what == 'source' else 'Lossless game tiles'}: " + ", ".join(zones) + TRAILER
    run("git", "-c", "user.name=Claude", "-c", "user.email=noreply@anthropic.com", "commit", "-q", "-m", msg, cwd=tmp)
    for i in range(4):
        r = subprocess.run(["git", "-c", "push.negotiate=true", "push", "-q", "origin", "main"], cwd=tmp, capture_output=True, text=True)
        if r.returncode == 0: break
        if "rejected" in r.stderr:                 # someone (an earlier batch) moved main: rebase onto it and retry
            run("git", "fetch", "-q", "--filter=blob:none", "--depth", "1", "origin", "main", cwd=tmp)
            run("git", "-c", "user.name=Claude", "-c", "user.email=noreply@anthropic.com", "rebase", "-q", "origin/main", cwd=tmp)
    else:
        raise SystemExit("push failed: " + r.stderr[-1500:])
    print(what, zones, "pushed", run("git", "log", "--oneline", "-1", cwd=tmp).strip())
finally:
    shutil.rmtree(tmp, ignore_errors=True)
