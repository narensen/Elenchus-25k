"""Offline history coordinator. Only the coordinator writes the audit ledger."""

import argparse
import collections
import fcntl
import hashlib
import json
import os
import re
import subprocess
import tempfile
import time
import unicodedata
from pathlib import Path

ROOT = Path("research/history_audit/v1")
NIGHT = Path("research/history_night")
REC = Path("research/history_recovery/v1")
MODEL = "opencode-go/deepseek-v4.1-flash"
VIEWS = ("argument", "method", "hypotheses", "intuition", "exercise")
CHECKS = ("scope", "evidence", "logic", "dependencies", "views", "formatting", "family", "rights")
PINS = {
    REC / "coverage.json": "414514439b083f977d767a45d9c0c432c4afbc1754c5f69d631cad83a6345d18",
    REC / "ledger.json": "64c0b4dadebea488e42c7d8efd10a21a90203b45595b9e0f177c6c3298fa06cf",
    NIGHT / "plan.json": "0f9d40f37152ac309f2e82508762b953d39ae5c4e6bebe61679aa20c269d8fe0",
    Path(
        "reports/tokens/b009/summary.json"
    ): "94da3c9de556fc6e98f6ece136389d533793e04fab98bd670482f5cf31b4cb31",
}


def require(ok, message):
    if not ok:
        raise ValueError(str(message))


def read(path):
    def unique(pairs):
        obj = dict(pairs)
        require(len(pairs) == len(obj), f"duplicate key in {path}")
        return obj

    return json.loads(path.read_bytes(), object_pairs_hook=unique)


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def digest(text):
    return hashlib.sha256(text.encode()).hexdigest()


def save(path, obj):
    data = json.dumps(obj, ensure_ascii=False, sort_keys=True, indent=2, allow_nan=False) + "\n"
    if path.exists():
        require(path.read_text() == data, f"immutable file changed: {path}")
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as f:
        f.write(data.encode())
        f.flush()
        os.fsync(f.fileno())
    try:
        os.link(f.name, path)
    finally:
        os.unlink(f.name)


def norm(text):
    # Keep case and mathematical operators. This is only an exact text screen.
    return " ".join(unicodedata.normalize("NFC", text).split())


def baseline():
    report = read(Path("reports/tokens/b009/summary.json"))
    for name, expected in report["inputs"].items():
        require(sha(Path(name)) == expected, name)
    targets = set()
    prompts = set()
    rows = 0
    for name in report["batches"]:
        with (
            (Path(name) / "train.manifest.jsonl").open() as meta,
            (Path(name) / "train.jsonl").open() as data,
        ):
            for a, b in zip(meta, data, strict=True):
                rows += 1
                m = json.loads(a)
                if m["angle"] == 1:
                    t = m["target_sha256"]
                    require(t not in targets, t)
                    targets.add(t)
                    q = json.loads(b)["messages"][1]["content"]
                    prompts.add(
                        norm(
                            q.split("def promptCheck : Prop := ")[-1]
                            if "def promptCheck : Prop := " in q
                            else q.partition("\n")[2]
                        )
                    )
    require((len(targets), rows) == (2320, 19892), "baseline drift")
    return prompts


def inventory():
    for p, expected in PINS.items():
        require(sha(p) == expected, p)
    prompts = baseline()
    coverage = read(REC / "coverage.json")["records"]
    repairs = read(REC / "ledger.json")
    jobs = read(NIGHT / "jobs.json")
    records = {}
    groups = collections.defaultdict(list)
    for module, expected in sorted(read(NIGHT / "plan.json").items()):
        folder = NIGHT / module
        require(sha(folder / "manifest.json") == expected, module)
        manifest = read(folder / "manifest.json")
        seal = read(folder / "DONE")
        require(seal.keys() == manifest.keys(), module)
        source = folder / "source.lean"
        source_hash = sha(source)
        lines = source.read_text().splitlines()
        for i, m in manifest.items():
            entry = coverage[i]
            path = Path(entry["file"])
            require(i not in records and m["id"] == i == digest(m["url"])[:24], i)
            require(
                m["family"] == m["path"]
                and m["category"] == "solved"
                and m["split"] == "research_only",
                i,
            )
            require("research solved" in lines[m["line"] - 1], i)
            require(any(z["job"] == entry["job"] and i in z["ids"] for z in jobs[module]), i)
            if i in repairs:
                r = repairs[i]
                require(
                    seal[i] == "held"
                    and r["output"] == str(path)
                    and sha(Path(r["input"])) == r["input_sha256"]
                    and r["sha256"] == entry["sha256"],
                    i,
                )
            else:
                require(seal[i] == entry["sha256"] and str(path) == m["output"], i)
            require(sha(path) == entry["sha256"], i)
            x = read(path)
            require(
                x["id"] == i
                and x["url"] == m["url"]
                and x["status"] == entry["status"]
                and x["source_sha256"] == source_hash == m["source_sha256"]
                and x["training_eligible"] is False
                and x["reviewed"] is False,
                i,
            )
            statement = norm(x["statement"])
            require(statement, i)
            groups[statement].append(i)
            route = "recover" if x["status"] == "unresolved" else "rewrite"
            records[i] = dict(
                entry,
                id=i,
                module=module,
                family=m["family"],
                name=m["name"],
                source=str(source),
                source_sha256=source_hash,
                url=m["url"],
                line=m["line"],
                original_model=m["model"],
                recovery=repairs.get(i),
                route=route,
                statement_sha256=digest(statement),
                baseline_text_match=statement in prompts,
            )
    require(records.keys() == coverage.keys(), "missing IDs")
    for ids in groups.values():
        for i in ids:
            records[i]["same_statement"] = sorted(set(ids) - {i})
    return records


def batches(records, limit=50):
    # Connected components prevent splitting exact repeats across modules.
    parent = {x["family"]: x["family"] for x in records.values()}

    def find(key):
        while key != parent[key]:
            key = parent[key]
        return key

    for x in records.values():
        for i in x["same_statement"]:
            parent[find(x["family"])] = find(records[i]["family"])
    units = collections.defaultdict(list)
    for i, x in records.items():
        units[find(x["family"])].append(i)
    pilot = next(
        key for key, ids in units.items() if any(records[i]["module"] == "r0012" for i in ids)
    )
    yield units.pop(pilot)
    chunk = []
    for ids in units.values():
        if chunk and len(chunk) + len(ids) > limit:
            yield chunk
            chunk = []
        chunk.extend(ids)
    if chunk:
        yield chunk


def plan():
    records = inventory()
    schedule = list(batches(records))
    summary = {
        "routes": collections.Counter(x["route"] for x in records.values()),
        "records": len(records),
        "batches": len(schedule),
        "exact_statement_flags": sum(bool(x["same_statement"]) for x in records.values()),
        "baseline_text_flags": sum(x["baseline_text_match"] for x in records.values()),
        "verified_training_claims": 2320,
        "verified_training_rows": 19892,
    }
    save(
        ROOT / "plan.json",
        {
            "summary": summary,
            "records": records,
            "batches": schedule,
            "pins": {str(p): h for p, h in PINS.items()},
        },
    )
    print(summary)
    print(sha(ROOT / "plan.json"))


PLAN_HASH = "4ba6a0065c588bc8047bb70a45a22cc99ab1257ef4f7f6dbf3e466f570195cfa"
WORKER = Path("scripts/HISTORY_WORKER.md")


def packet(folder, row, stage, source, feedback=None):
    base = folder / row["id"] / stage
    return {
        "record": row,
        "id": row["id"],
        "stage": stage,
        "input": str(source),
        "input_sha256": sha(source),
        "instructions": str(WORKER),
        "instructions_sha256": sha(WORKER),
        "model": MODEL,
        "provider": "opencode",
        "budget_seconds": 600,
        "feedback": feedback,
        "output": str(base / "answer.json"),
        "split": "research_only",
        "training_eligible": False,
    }


def prepare(folder, rows):
    save(folder / "manifest.json", rows)
    for i, row in rows.items():
        s = row["route"]
        save(folder / i / s / "packet.json", packet(folder, row, s, Path(row["file"])))


def register(base, task, model, revision=None, *, local=False):
    prefix = "local:opencode:" if local else "node:delegated-task:"
    require(model == MODEL and task.startswith(prefix), "wrong model or task")
    require(not (base / "dispatch.json").exists(), "already assigned")
    save(
        base / "dispatch.json",
        {
            "task": task,
            "model": model,
            "provider": "opencode",
            "revision": revision,
            "packet_sha256": sha(base / "packet.json"),
            "registered": int(time.time()),
        },
    )


def text_fields(x, keys):
    for k in keys:
        require(isinstance(x.get(k), str) and x[k].strip(), f"missing string {k}")
        require(not re.search(r"[\x00-\x09\x0b-\x1f]", x[k]), f"control character in {k}")


def math_check(texts):
    spans = []
    for s in texts:
        chunks = re.split(r"(?<!\\)(\$\$?)", s)
        require(len(chunks) % 4 == 1, "unpaired dollar delimiter")
        for j in range(1, len(chunks), 4):
            require(chunks[j] == chunks[j + 2] and chunks[j + 1].strip(), "bad math span")
            spans.append(chunks[j + 1])
    if spans:
        js = """const k=require(process.argv[1]);
        if(k.version!=='0.16.22')process.exit(2);
        for(const s of JSON.parse(require('fs').readFileSync(0,'utf8'))){
        try{k.renderToString(s,{trust:false,throwOnError:true,strict:'ignore',maxExpand:1000})}
        catch(e){console.log(e.message.slice(0,250));process.exit(1)}}"""
        pkg = Path.home() / ".cache/elenchus/history-math/node_modules/katex"
        p = subprocess.run(
            ["node", "-e", js, str(pkg)],
            input=json.dumps(spans),
            text=True,
            capture_output=True,
            check=False,
            timeout=20,
        )
        if p.returncode != 0 and not p.stdout:
            raise RuntimeError("KaTeX unavailable or incompatible: " + p.stderr[:200])
        require(not p.returncode, p.stdout)
    return len(spans)


def validate(p, x):
    require(
        isinstance(x, dict)
        and x.get("id") == p["id"]
        and x.get("input_sha256") == p["input_sha256"],
        "wrong ID or input hash",
    )
    keys = set(x) - {"id", "input_sha256"}
    if p["stage"].startswith("review"):
        require(keys == {"decision", "checks", "issues"}, "review keys")
        require(
            isinstance(x["checks"], dict) and set(x["checks"]) == set(CHECKS),
            "missing audit checks",
        )
        text_fields(x["checks"], CHECKS)
        require(x["decision"] in ("pass", "repair", "quarantine"), "review decision")
        require(
            isinstance(x["issues"], list)
            and all(isinstance(s, str) and s.strip() for s in x["issues"])
            and bool(x["issues"]) == (x["decision"] != "pass"),
            "issues contradict decision",
        )
        return x["decision"], 0
    if x.get("status") == "unresolved":
        require(keys == {"status", "evidence", "gap"}, "unresolved keys")
        text_fields(x, keys)
        return "unresolved", 0
    require(x.get("status") in ("proof_draft", "disproof_draft"), "candidate status")
    require(keys == {"status", "statement", "locator", "evidence", *VIEWS}, "candidate keys")
    text_fields(x, keys)
    require(len({norm(x[k]) for k in VIEWS}) == len(VIEWS), "duplicated views")
    require("derived" in x["exercise"].lower(), "label the derived exercise")
    return "candidate", math_check([x[k] for k in ("statement", *VIEWS)])


def finish(base, failure=None, *, receipt=None):
    p = read(base / "packet.json")
    dispatch = read(base / "dispatch.json")
    answer = base / "answer.json"
    require(dispatch["packet_sha256"] == sha(base / "packet.json"), "packet changed")
    require(not (base / "result.json").exists(), "already recorded")
    require(dispatch["task"].startswith("local:opencode:") == bool(receipt), "wrong task owner")
    h = sha(answer) if answer.exists() else None
    count = 0
    if failure:
        verdict = "failed"
    else:
        require(h, "no answer; record a failure after confirmed termination")
        try:
            verdict, count = validate(p, read(answer))
        except ValueError as exc:
            verdict, failure = "invalid", str(exc)[:500]
    save(
        base / "result.json",
        {
            "decision": verdict,
            "error": failure,
            "output_sha256": h,
            "dispatch_sha256": sha(base / "dispatch.json"),
            "math_spans": count,
            **({"receipt": receipt} if receipt else {}),
        },
    )


def advance(folder, row, *, audit=False):
    stage = row["route"]
    source = Path(row["file"])
    require(
        sha(source) == row["sha256"] and sha(Path(row["source"])) == row["source_sha256"], row["id"]
    )
    feedback = None
    tasks = []
    sessions = set()
    chain = {}
    repaired = False
    while True:
        base = folder / row["id"] / stage
        save(base / "packet.json", packet(folder, row, stage, source, feedback))
        state = {"stage": stage, "tasks": tasks, "chain": chain}
        dispatch = base / "dispatch.json"
        result = base / "result.json"
        answer = base / "answer.json"
        if not dispatch.exists():
            require(not result.exists(), f"unbound result {base}")
            return dict(state, status="unbound" if answer.exists() else "ready")
        d = read(dispatch)
        require(
            d["model"] == MODEL
            and d["provider"] == "opencode"
            and d["task"] not in tasks
            and d["packet_sha256"] == sha(base / "packet.json"),
            "bad dispatch binding",
        )
        tasks.append(d["task"])
        if not result.exists():
            return dict(state, status="assigned", deadline=d["registered"] + 600)
        r = read(result)
        require(
            r["dispatch_sha256"] == sha(dispatch)
            and r["output_sha256"] == (sha(answer) if answer.exists() else None),
            f"changed bytes {base}",
        )
        chain[stage] = sha(result)
        decision = r["decision"]
        if d["task"].startswith("local:opencode:"):
            receipt = r["receipt"]
            require(receipt["task"] == d["task"] and receipt["model"] == MODEL, "wrong receipt")
            if decision != "failed":
                require(
                    receipt["session"] and receipt["answer_sha256"] == r["output_sha256"],
                    "unconfirmed local answer",
                )
                require(receipt["session"] not in sessions, "reused worker session")
                sessions.add(receipt["session"])
        if audit and decision not in ("failed", "invalid"):
            require(
                validate(read(base / "packet.json"), read(answer)) == (decision, r["math_spans"]),
                f"changed validation {base}",
            )
        if decision == "candidate":
            source, feedback = answer, None
            stage = "review2" if repaired else "review"
            continue
        if decision == "pass":
            require(
                stage.startswith("review") and read(answer)["input_sha256"] == sha(source),
                "review binding",
            )
            hold = base / "hold.json"
            if hold.exists():
                report = read(hold)
                require(
                    report["candidate"] == sha(source)
                    and report["review"] == sha(answer)
                    and report["reason"].strip(),
                    "incorrect hold",
                )
                chain["hold"] = sha(hold)
                return dict(state, status="quarantine", reason=report["reason"])
            return dict(
                state,
                status="reviewed_note",
                path=str(source),
                sha256=sha(source),
                statement_sha256=digest(norm(read(source)["statement"])),
            )
        require(decision in ("unresolved", "quarantine", "invalid", "failed", "repair"), decision)
        feedback = {
            "result": str(result),
            "sha256": sha(result),
            "answer": str(answer) if answer.exists() else None,
        }
        if repaired or decision in ("quarantine", "unresolved"):
            return dict(state, status="quarantine", reason=decision, diagnostics=feedback)
        stage, repaired = "repair", True


def reconcile(folder, rows, prior, tasks, *, audit=False):
    prepare(folder, rows)
    states = {}
    for i, row in rows.items():
        state = advance(folder, row, audit=audit)
        for task in state["tasks"]:
            require(task not in tasks, f"duplicate task: {task}")
            tasks.add(task)
        states[i] = state
    for i, state in states.items():
        if state["status"] != "reviewed_note":
            continue
        key = state["statement_sha256"]
        if key in prior or rows[i]["baseline_text_match"]:
            state.update(
                status="quarantine", reason="possible duplicate", match=prior.get(key, "baseline")
            )
        else:
            prior[key] = i
    return states


def closure(folder, states):
    counts = collections.Counter(x["status"] for x in states.values())
    require(set(counts) <= {"reviewed_note", "quarantine"}, "unfinished assignments")
    manifest = read(folder / "manifest.json")
    require(states.keys() == manifest.keys(), "missing dispositions")
    outcomes = collections.Counter()
    for i, state in states.items():
        route = manifest[i]["route"]
        label = (
            read(Path(state["path"]))["status"]
            if state["status"] == "reviewed_note"
            else "quarantine"
        )
        outcomes[route + "/" + label] += 1
    return {
        "assigned": len(states),
        "counts": counts,
        "split": "research_only",
        "training_eligible": False,
        "outcomes": outcomes,
        "repaired": sum("repair" in s["chain"] for s in states.values()),
        "verified_training_additions": 0,
        "plan_sha256": PLAN_HASH,
        "manifest_sha256": sha(folder / "manifest.json"),
        "dispositions": states,
    }


def run(args):
    if args.action == "plan":
        plan()
        return
    require(sha(ROOT / "plan.json") == PLAN_HASH, "plan changed")
    data = read(ROOT / "plan.json")
    tasks = set()
    totals = collections.Counter()
    full = args.action in ("close", "check")
    if full:
        require(data["records"] == inventory(), "source drift")
    prior = {digest(x): "baseline" for x in baseline()}
    open_group = False
    for n, ids in enumerate(data["batches"], 1):
        folder = ROOT / f"b{n:03}"
        rows = {i: data["records"][i] for i in ids}
        seal = folder / "CLOSED.json"
        if seal.exists():
            require(not open_group, "out-of-order seal")
            saved = read(seal)
            require(set(saved["dispositions"]) == set(ids), "incomplete seal")
            totals.update(saved["outcomes"])
            if full:
                states = reconcile(folder, rows, prior, tasks, audit=args.action == "check")
                require(saved == closure(folder, states), f"closure changed {folder}")
            else:
                for i, state in saved["dispositions"].items():
                    tasks.update(state["tasks"])
                    if state["status"] == "reviewed_note":
                        prior[state["statement_sha256"]] = i
            continue
        if not (folder / "manifest.json").exists() and args.action != "open":
            require(args.action in ("status", "check"), "no active batch")
            print("Closed research IDs", sum(totals.values()), dict(totals))
            print("Next unopened batch", folder)
            return
        states = reconcile(folder, rows, prior, tasks, audit=full)
        open_group = True
        if args.action == "close":
            require(args.batch == folder.name, "pass current --batch to close")
            save(seal, closure(folder, states))
            totals.update(read(seal)["outcomes"])
            print("Closed research batch", folder, sha(seal))
        if args.action in ("bind", "finish", "fail", "hold"):
            require(args.id in rows, "not in active batch")
            current = states[args.id]
            require(current["stage"] == args.stage, "stale stage")
            base = folder / args.id / args.stage
            if args.action == "hold":
                require(
                    current["status"] == "reviewed_note" and args.reason and args.reason.strip(),
                    "hold requires a reviewed note and a reason",
                )
                save(
                    base / "hold.json",
                    {
                        "reason": args.reason,
                        "candidate": current["sha256"],
                        "review": sha(base / "answer.json"),
                    },
                )
            elif args.action == "bind":
                require(
                    current["status"] in ("ready", "unbound")
                    and args.task
                    and args.task not in tasks,
                    "duplicate task",
                )
                require(
                    sum(s["status"] == "assigned" for s in states.values()) < 20, "20-worker cap"
                )
                register(base, args.task, args.model, args.revision)
            else:
                require(
                    current["status"] == "assigned" and args.task == current["tasks"][-1],
                    "wrong task",
                )
                if args.action == "fail":
                    require(args.reason and args.reason.strip(), "missing failure reason")
                finish(base, args.reason if args.action == "fail" else None)
            updated = advance(folder, rows[args.id])
            if updated["status"] == "reviewed_note" and (
                updated["statement_sha256"] in prior or rows[args.id]["baseline_text_match"]
            ):
                updated.update(status="quarantine", reason="possible duplicate")
            states[args.id] = updated
        if args.action not in ("status", "check"):
            print("Closed research IDs", sum(totals.values()), dict(totals))
        print(folder, dict(collections.Counter(s["status"] for s in states.values())))
        active = sum(s["status"] == "assigned" for s in states.values())
        free = 20 - active
        for i, s in states.items():
            if s["status"] == "ready" and free and args.action not in ("status", "check"):
                print("ready", folder / i / s["stage"] / "packet.json")
                free -= 1
            if s["status"] == "assigned":
                print(
                    "overdue" if s["deadline"] < time.time() else "assigned",
                    i,
                    s["stage"],
                    s["tasks"][-1],
                )
            if s["status"] == "unbound":
                print("unbound, reconcile original dispatch", i, s["stage"])
        if args.action not in ("status", "check"):
            return
    if open_group:
        print("Closed research IDs", sum(totals.values()), dict(totals))
    else:
        print("All historical batches closed. No training export.", dict(totals))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "action",
        choices=["plan", "open", "status", "bind", "finish", "fail", "hold", "check", "close"],
    )
    for flag in ("id", "stage", "task", "model", "revision", "reason", "batch"):
        parser.add_argument("--" + flag)
    args = parser.parse_args()
    ROOT.mkdir(parents=True, exist_ok=True)
    if args.action not in ("status", "check", "plan"):
        owner = (ROOT / ".automation.lock").open("a")
        fcntl.flock(owner, fcntl.LOCK_EX | fcntl.LOCK_NB)
    with (ROOT / ".coordinator.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        run(args)
