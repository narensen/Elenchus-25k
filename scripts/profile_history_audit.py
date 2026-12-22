"""Read-only timing and scheduling counterfactuals for closed local audit batches."""

import argparse
import collections
import json

import deepseek_audit as a
import history_audit as h


def simulate(chains, sizes, *, old_order=False, tick=a.TICK_SECONDS, burst=2):
    """Replay observed stage durations, with neither outages nor resource holds."""
    queues = {i: collections.deque(chain) for i, chain in chains.items()}
    ends = {}
    now = 0
    while True:
        ends = {i: end for i, end in ends.items() if end > now}
        ready = [i for i, queue in queues.items() if queue and i not in ends]
        if not ends and not ready:
            return now

        def rank(i):
            stage = queues[i][0][0]
            if old_order:
                return not stage.startswith("review"), stage != "repair"
            return a.priority(stage, sizes[i])

        for i in sorted(ready, key=rank)[: min(burst, a.CAP - len(ends))]:
            _, duration = queues[i].popleft()
            ends[i] = now + duration
        now += tick


def profile(plan, n):
    folder = a.R / f"b{n:03}"
    seal = folder / "CLOSED.json"
    closed = h.read(seal)
    ids = plan["batches"][n - 1]
    h.require(set(ids) == closed["dispositions"].keys(), "assignment mismatch")
    chains, sizes = {}, {}
    events = []
    for i in ids:
        sizes[i] = a.work_size(plan["records"][i])
        steps = []
        for stage, digest in closed["dispositions"][i]["chain"].items():
            if stage == "hold":
                continue
            path = folder / i / stage / "result.json"
            h.require(h.sha(path) == digest, "changed stage result")
            receipt = h.read(path)["receipt"]
            start = h.read(a.CACHE / receipt["attempt"] / "start.json")["time"]
            end = (receipt["exit"] or {}).get("ended", path.stat().st_mtime)
            h.require(start <= end, "invalid duration")
            events.extend([(start, 1), (end, -1)])
            steps.append((start, stage, end - start))
        chains[i] = [(stage, elapsed) for _, stage, elapsed in sorted(steps)]

    events.sort()
    first = last = events[0][0]
    active = low = busy = 0
    for moment, delta in events + [(seal.stat().st_mtime, 0)]:
        if active < 5:
            low += moment - last
        busy += active * (moment - last)
        active += delta
        last = moment
    return {
        "batch": folder.name,
        "ids": len(ids),
        **closed["counts"],
        "worker_sessions": len(events) // 2,
        "observed_s": round(last - first),
        "mean_workers": round(busy / (last - first), 2),
        "under_five_s": round(low),
        "longest_chain_s": round(max(sum(t for _, t in chain) for chain in chains.values())),
        "old_sim_s": simulate(chains, sizes, old_order=True, tick=5),
        "new_sim_s": simulate(chains, sizes),
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("batches", nargs="+", type=int, help="Closed batch numbers, starting at 2")
    args = parser.parse_args()
    h.require(h.sha(a.R / "plan.json") == h.PLAN_HASH, "plan drift")
    plan = h.read(a.R / "plan.json")
    for n in args.batches:
        h.require(2 <= n <= len(plan["batches"]), "expected local batch number")
        print(json.dumps(profile(plan, n)))
