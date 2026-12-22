"""Single-use, research-only capacity trial on a frozen group."""

import json
import os
import subprocess as sp
import time
from pathlib import Path

import deepseek_audit as a
import history_audit as h
from savant_night import CLI, save

root = Path("research/savant_shared75")
model = "opencode/subq-savant-1.4-free"
env = dict(
    os.environ,
    OPENCODE_CONFIG_CONTENT=json.dumps(
        {
            "model": model,
            "small_model": model,
            "enabled_providers": ["opencode"],
            "permission": {
                "*": "deny",
                "read": "allow",
                "external_directory": "deny",
                "webfetch": "allow",
            },
        }
    ),
)


def prepare():
    h.require(h.sha(a.R / "plan.json") == h.PLAN_HASH, "plan")
    plan = h.read(a.R / "plan.json")
    ids = (plan["batches"][19] + plan["batches"][20])[:75]
    h.require(
        len(set(ids)) == 75 and not any((a.R / b).exists() for b in ("b020", "b021")),
        "group",
    )
    root.mkdir()
    manifest = {}
    for i in ids:
        row = plan["records"][i]
        h.require(h.sha(Path(row["file"])) == row["sha256"], "input drift")
        p = h.packet(root, row, row["route"], Path(row["file"]))
        p.update(
            model=model, output=str(root / i / "answer.json"), task="shared75-" + i
        )
        d = root / i
        h.save(d / "packet.json", p)
        work = d / "work"
        work.mkdir()
        prompt = (
            a.context(d, work)
            + "\nAim for 4000 content tokens across five views only when useful. No padding. This is an unverified research draft."
        )
        (d / "prompt.txt").write_text(prompt)
        manifest[i] = {
            "packet": h.sha(d / "packet.json"),
            "prompt": h.sha(d / "prompt.txt"),
            "task": p["task"],
            "model": model,
            "training_eligible": False,
        }
    h.save(root / "manifest.json", manifest)
    return list(ids)


def finish(d, rc):
    sid, text, stop, delay = a.inspect_log(d / "events.log")
    result = {
        "session": sid,
        "rc": rc,
        "delay": delay,
        "log_sha256": h.sha(d / "events.log"),
        "training_eligible": False,
    }
    try:
        h.require(rc == 0 and stop and sid, "incomplete")
        (d / "answer.json").write_text(text)
        result["sha256"] = h.sha(d / "answer.json")
        h.require(
            {"source.lean", "input.json"} <= a.completed_reads(d / "events.log"),
            "missing reads",
        )
        result["status"], result["math_spans"] = h.validate(
            h.read(d / "packet.json"), h.read(d / "answer.json")
        )
    except (ValueError, TypeError, KeyError, RuntimeError, sp.TimeoutExpired) as exc:
        result.update(status="held", reason=str(exc)[:240])
    h.save(d / "result.json", result)
    return result


def main():
    os.umask(0o077)
    queue = prepare()
    live = {}
    done = {}
    peak = 0
    hold = False
    start = time.time()
    while live or queue:
        ram, pressure, disk = a.capacity()
        for i, proc in list(live.items()):
            d = root / i
            if proc.poll() is not None:
                done[i] = finish(d, proc.returncode)
                del live[i]
                if done[i]["delay"] or not done[i]["session"]:
                    hold = True
            elif (d / "events.log").stat().st_size:
                with (d / "events.log").open("rb") as f:
                    f.seek(max(0, os.fstat(f.fileno()).st_size - 8192))
                    if any(
                        a.wait_seconds(line.decode(errors="replace"))
                        for line in f
                        if line.startswith((b'{"type":"error"', b'{"type":"retry"'))
                    ):
                        hold = True
        if time.time() - start > 180 or (root / "PAUSE").exists():
            hold = True
        prior = h.read(Path("research/savant_shared50/report.json"))
        if prior["hold"] and prior["remaining"]:
            hold = True
        slots = max(0, 75 - prior["running"] - len(live))
        if not hold and ram >= 3.5 and pressure < 1 and disk >= 4096:
            for _ in range(
                min(slots, len(queue), 5 if ram >= 7 else 2 if ram >= 5.5 else 1)
            ):
                i = queue.pop(0)
                d = root / i
                with (d / "events.log").open("xb") as log:
                    live[i] = sp.Popen(
                        [
                            "timeout",
                            "-k",
                            "10",
                            "600",
                            CLI,
                            "run",
                            "--server",
                            url,
                            "--format",
                            "json",
                            "--model",
                            model,
                            "--title",
                            "shared75-" + i,
                            (d / "prompt.txt").read_text(),
                        ],
                        env=env,
                        cwd=d / "work",
                        stdin=sp.DEVNULL,
                        stdout=log,
                        stderr=sp.STDOUT,
                    )
                h.save(d / "start.json", {"pid": live[i].pid, "time": time.time()})
        peak = max(peak, len(live) + prior["running"])
        save(
            root / "report.json",
            {
                "time": time.ctime(),
                "combined_peak": peak,
                "combined_running": len(live) + prior["running"],
                "running": len(live),
                "active": list(live),
                "remaining": queue,
                "hold": hold,
                "ram": ram,
                "pressure": pressure,
                "counts": dict(
                    a.collections.Counter(x["status"] for x in done.values())
                ),
                "training_additions": 0,
            },
        )
        if not live and (hold or not queue):
            break
        time.sleep(0.7)


if __name__ == "__main__":
    import secrets
    import socket

    with socket.socket() as sock:
        sock.bind(("127.0.0.1", 0))
        port = sock.getsockname()[1]
    url = f"http://127.0.0.1:{port}"
    env["OPENCODE_SERVER_PASSWORD"] = secrets.token_hex(24)
    server = sp.Popen(
        [CLI, "serve", "--hostname", "127.0.0.1", "--port", str(port)],
        env=env,
        cwd="/tmp",
        stdout=sp.DEVNULL,
    )
    try:
        time.sleep(2)
        h.require(server.poll() is None, "server unavailable")
        main()
    finally:
        server.terminate()
        server.wait(timeout=10)
