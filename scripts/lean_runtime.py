"""Resolve Lake once per replay invocation. Never reuse a Lean process."""
import json
import os
from pathlib import Path
import subprocess
import sys

PROJECT = Path.home() / "ElenchusPilot"
# Resolve the full environment inside the pinned project, not the caller's
# PATH. Keep it in memory only and refresh it on every verifier invocation.
_env = json.loads(subprocess.check_output(
    ["lake", "env", sys.executable, "-c",
     "import json,os;print(json.dumps(dict(os.environ)))"],
    cwd=PROJECT, timeout=60,
))

def run_lean(source, timeout):
    return subprocess.run(["lean", "--stdin"], cwd=PROJECT, env=_env,
                          input=source, text=True, capture_output=True,
                          timeout=timeout)

def workers():
    available = int(Path('/proc/meminfo').read_text().split('MemAvailable:')[1].split()[0])
    return max(1, min(4, int(os.getenv('ELEN_REPLAY_WORKERS', '2')),
                      len(os.sched_getaffinity(0)), available // 1048576 - 2))
