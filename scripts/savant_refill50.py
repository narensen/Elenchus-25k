"""Bounded continuation of unstarted and rate-limited historical trial records."""

import os
import secrets
import socket
import subprocess as sp
import time
from pathlib import Path

import savant_shared75 as s
from history_audit import read, require, sha
from savant_night import save

root = Path("research/savant_refill50")
sources = [Path("research/savant_" + x) for x in ("trial50", "shared50", "shared75")]


def select():
    manifest = {}
    until = 0
    for src in sources:
        report = read(src / "report.json")
        if report["remaining"]:
            require(report["hold"], "source still dispatching")
        for i, m in read(src / "manifest.json").items():
            d = src / i
            result = d / "result.json"
            if i in report["remaining"]:
                require(not (d / "start.json").exists(), "already launched")
            elif result.exists() and read(result)["delay"]:
                until = max(until, result.stat().st_mtime + read(result)["delay"])
            else:
                continue
            require(
                i not in manifest
                and sha(d / "packet.json") == m["packet"]
                and sha(d / "prompt.txt") == m["prompt"],
                "assignment drift",
            )
            manifest[i] = {
                "source": str(d),
                "task": "refill50-" + i,
                "model": s.model,
                "original": m,
                "training_eligible": False,
                "output": str(root / i),
            }
    return manifest, until


def run(url):
    manifest, until = select()
    root.mkdir()
    s.h.save(root / "manifest.json", manifest)
    queue = list(manifest)
    live = {}
    done = {}
    probe = True
    failures = 0
    deadline = time.time() + 21600
    while queue or live:
        for i, proc in list(live.items()):
            if proc.poll() is None:
                continue
            x = s.finish(root / i, proc.returncode)
            del live[i]
            done[i] = x["status"]
            if x["delay"] or not x["session"]:
                if time.time() >= until:
                    failures += 1
                until = max(
                    until,
                    time.time()
                    + max(x["delay"], min(3600, 300 * 2 ** min(4, failures))),
                )
                probe = True
            elif probe and time.time() >= until and not live and proc.returncode == 0:
                probe = False
                failures = 0
        other = sum(read(d / "report.json")["running"] for d in sources)
        ram, pressure, disk = s.a.capacity()
        slots = min(4, 50 - other - len(live))
        if probe:
            slots = min(slots, 1 - len(live))
        if time.time() >= deadline or (root / "PAUSE").exists():
            slots = 0
        if time.time() >= until and ram >= 4.5 and pressure < 1 and disk >= 4096:
            for _ in range(min(slots, len(queue))):
                i = queue.pop(0)
                m = manifest[i]
                src = Path(m["source"])
                d = root / i
                d.mkdir()
                p = read(src / "packet.json")
                p.update(task=m["task"], output=str(d / "answer.json"))
                s.h.save(d / "packet.json", p)
                work = d / "work"
                work.mkdir()
                prompt = (
                    s.a.context(d, work)
                    + "\nAim for 4000 content tokens across five views only when useful. No padding. This is an unverified research draft."
                )
                (d / "prompt.txt").write_text(prompt)
                with (d / "events.log").open("xb") as log:
                    live[i] = sp.Popen(
                        [
                            "timeout",
                            "-k",
                            "10",
                            "600",
                            s.CLI,
                            "run",
                            "--server",
                            url,
                            "--format",
                            "json",
                            "--model",
                            s.model,
                            "--title",
                            m["task"],
                            prompt,
                        ],
                        env=s.env,
                        cwd=work,
                        stdin=sp.DEVNULL,
                        stdout=log,
                        stderr=sp.STDOUT,
                    )
                s.h.save(d / "start.json", {"pid": live[i].pid, "time": time.time()})
        save(
            root / "report.json",
            {
                "updated": time.ctime(),
                "remaining": queue,
                "active": list(live),
                "other": other,
                "until": until,
                "probe": probe,
                "done": done,
                "ram": ram,
                "training_additions": 0,
            },
        )
        if not live and (
            not queue or time.time() >= deadline or (root / "PAUSE").exists()
        ):
            break
        time.sleep(2 if live or time.time() >= until else min(30, until - time.time()))


if __name__ == "__main__":
    os.umask(0o077)
    with socket.socket() as sock:
        sock.bind(("127.0.0.1", 0))
        port = sock.getsockname()[1]
    s.env["OPENCODE_SERVER_PASSWORD"] = secrets.token_hex(24)
    server = sp.Popen(
        [s.CLI, "serve", "--hostname", "127.0.0.1", "--port", str(port)],
        env=s.env,
        cwd="/tmp",
        stdout=sp.DEVNULL,
    )
    try:
        time.sleep(2)
        require(server.poll() is None, "server")
        run(f"http://127.0.0.1:{port}")
    finally:
        server.terminate()
        server.wait(timeout=10)
