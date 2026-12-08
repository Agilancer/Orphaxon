# Builds the browser version into play/, which GitHub Pages serves (the repo's root index.html sends visitors there).
#   python tools/web_build.py <godot console exe>
# The build is single-threaded, because GitHub Pages does not send the headers a threaded one needs.
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
godot = sys.argv[1]
out = os.path.join(ROOT, "play")
os.makedirs(out, exist_ok=True)
open(os.path.join(out, ".gdignore"), "a").close()
subprocess.run([godot, "--headless", "--path", ROOT, "--import"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
r = subprocess.run([godot, "--headless", "--path", ROOT, "--export-release", "Web", os.path.join(out, "index.html")],
                   capture_output=True, text=True)
for line in (r.stdout + r.stderr).splitlines():
    if "ERROR" in line or "rror:" in line:
        print(line)
for f in sorted(os.listdir(out)):
    print("%10.2f MB  %s" % (os.path.getsize(os.path.join(out, f)) / 1e6, f))
