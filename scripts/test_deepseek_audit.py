import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import deepseek_audit as a
import history_audit as h
import profile_history_audit as profile


class TestQueue(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        root = Path(tmp.name)
        for key in ["CACHE", "RUN"]:
            p = patch.object(a, key, root)
            p.start()
            self.addCleanup(p.stop)
        self.base = root / "b002" / "id" / "recover"
        self.base.mkdir(parents=True)
        self.log = root / "events.log"
        self.guard = a.Guard()
        self.original = root / "in.json"
        h.save(self.original, {"x": True})
        self.row = {
            "id": "id",
            "route": "recover",
            "file": str(self.original),
            "source": str(self.original),
            "sha256": h.sha(self.original),
            "source_sha256": h.sha(self.original),
        }
        h.prepare(root / "b002", {"id": self.row})

    def test_duplicate(self):
        a.reserve(self.base)
        before = h.sha(self.base / "dispatch.json")
        a.reserve(self.base)
        self.assertEqual(before, h.sha(self.base / "dispatch.json"))
        with self.assertRaises(ValueError):
            h.finish(self.base, "timeout")

    def test_service_restart(self):
        a.reserve(self.base)
        d = a.directory(self.base)
        d.mkdir()
        self.assertEqual(a.directory(self.base), d)
        self.guard.defer(d, 700, "rate limit")
        self.assertNotEqual(a.directory(self.base), d)
        self.assertGreaterEqual(a.Guard().state["until"], a.time.time() + 699)

    def test_backoff(self):
        self.log.write_text(
            json.dumps({"type": "text", "part": {"text": "quota exceeded, retry-after: 600"}})
            + "\n"
        )
        self.guard.observe(self.log.parent)
        self.assertEqual(self.guard.state["until"], 0)
        with self.log.open("a") as f:
            f.write(
                json.dumps({"type": "retry", "error": {"status": 429, "retry-after": 601}}) + "\n"
            )
        self.guard.observe(self.log.parent)
        self.guard.success()
        self.assertGreaterEqual(self.guard.state["until"], a.time.time() + 600)
        self.assertEqual(self.guard.state["limit"], 1)

    def test_model_identity(self):
        with a.closing(a.sqlite3.connect(":memory:")) as db:
            db.executescript(
                "create table session_v2(id,title,directory,model,parent_id,fork_session_id);create table session_message(session_id,type,data);"
            )
            model = {"providerID": "opencode-go", "id": "deepseek-v4.1-flash"}
            db.execute(
                'insert into session_v2 values (1,"t","d",?,NULL,NULL)', (json.dumps(model),)
            )
            db.execute(
                'insert into session_message values (1,"assistant",?)',
                (json.dumps({"model": model}),),
            )
            a.confirm(db, 1, "t", "d")
            model["id"] += "-fast"
            db.execute(
                'insert into session_message values (1,"assistant",?)',
                (json.dumps({"model": model}),),
            )
            with self.assertRaises(ValueError):
                a.confirm(db, 1, "t", "d")

    def test_slots(self):
        for free, burst in [(4.5, 1), (5.5, 2), (7, 4)]:
            self.assertEqual(a.slots(0, 0, 20, free, 0, 5000, False), burst)
        self.assertEqual(a.slots(0, 0, 1, 9, 0, 5000, False), 1)
        for active in range(21):
            self.assertLessEqual(active + a.slots(active, 0, 30, 9, 0, 5000, False), 20)
        self.assertEqual(a.slots(15, 4, 20, 6, 0, 5000, False), 1)
        for conditions in [
            (3, 0, 5000, False),
            (8, 2, 5000, False),
            (8, 0, 300, False),
            (8, 0, 5000, True),
        ]:
            self.assertEqual(a.slots(0, 0, 20, *conditions), 0)

    def test_long_chains_start_early(self):
        short = a.work_size(dict(self.row, route="rewrite"))
        recovery = a.work_size(self.row)
        self.assertLess(a.priority("recover", recovery), a.priority("rewrite", short))
        self.assertLess(a.priority("rewrite", short), a.priority("review", short))
        self.assertLess(a.priority("review", recovery), a.priority("rewrite", short))
        self.assertLess(a.priority("repair", short), a.priority("review2", short))

    def test_simulation_respects_stage_dependencies_and_slots(self):
        chains = {"a": [("rewrite", 10), ("review", 10)], "b": [("recover", 30)]}
        sizes = {"a": 1, "b": 2}
        self.assertEqual(profile.simulate(chains, sizes, burst=1), 30)
        self.assertEqual(profile.simulate(chains, sizes, burst=1, old_order=True), 32)
        with patch.object(a, "CAP", 1):
            self.assertEqual(profile.simulate(chains, sizes), 50)

    def test_timeout_is_local_and_still_needs_repair(self):
        a.reserve(self.base)
        d = a.directory(self.base)
        d.mkdir()
        h.save(d / "start.json", {"time": a.time.time()})
        self.guard.success()
        with patch.object(a.time, "time", return_value=a.time.time() + 620):
            a.collect(self.base, d, self.guard, None)
        self.assertEqual(self.guard.state["until"], 0)
        self.assertEqual(self.guard.state["invalid"], 1)
        state = h.advance(self.base.parent.parent, self.row, audit=True)
        self.assertEqual((state["status"], state["stage"]), ("ready", "repair"))

    def test_simultaneous_provider_errors(self):
        for i in range(4):
            self.guard.defer(a.RUN / str(i), 300, "429")
        self.assertEqual(self.guard.state["failures"], 1)
        self.guard.state["until"] = 0
        self.guard.defer(a.RUN / "probe", 300, "429")
        self.assertEqual(self.guard.state["failures"], 2)

    def test_one_bad_response_does_not_block_refill(self):
        self.guard.success()
        self.guard.invalid()
        self.assertEqual(self.guard.state["limit"], 20)
        self.guard.invalid()
        self.guard.invalid()
        self.assertEqual(self.guard.state["limit"], 1)

    def test_refill_resumes_workers_and_counts_external_sessions(self):
        first = self.base.parent.parent
        second = first.with_name("b003")
        third = first.with_name("b004")
        groups = {
            first: {"id": self.row},
            second: {"b": dict(self.row, id="b")},
            third: {"c": dict(self.row, id="c")},
        }
        a.reserve(self.base)
        first_unit = a.directory(self.base)
        first_unit.mkdir()
        live = {first_unit.name}
        self.guard.success()

        def launch(base, title):
            self.assertEqual(base, second / "b/recover")
            self.assertNotIn(title, live)
            live.add(title)
            (a.CACHE / title).mkdir()

        with (
            patch.object(a, "checkpoint"),
            patch.object(a, "launch", side_effect=launch) as start,
            patch.object(a, "available", return_value=True),
            patch.object(a, "database", return_value=unittest.mock.MagicMock()),
            patch.object(a, "external", return_value=18),
            patch.object(a, "units", side_effect=lambda: live.copy()),
            patch.object(a, "capacity", return_value=(10, 0, 9000)),
            patch.object(a.time, "sleep", side_effect=StopIteration),
        ):
            for _ in range(2):
                with self.assertRaises(StopIteration):
                    a.process(groups, {}, set(), a.collections.Counter(), self.guard)
            self.assertEqual(start.call_count, 1)
            report = h.read(a.RUN / "report.json")
            self.assertEqual(set(report["batches"]), {"b002", "b003"})
            self.assertEqual(report["running"] + report["external"], 20)
            self.assertFalse(third.exists())

    def test_end_to_end_research_seal(self):
        folder = self.base.parent.parent
        rows = {"id": dict(self.row, baseline_text_match=False)}
        folder = folder.with_name("b003")
        later = folder.with_name("b004")
        extra = {i: dict(rows["id"], id=i) for i in ("duplicate", "unique")}
        inventory = rows | extra
        h.save(a.CACHE / "plan.json", {"records": inventory})
        self.guard.success()
        stages = []
        slow = set()

        def units():
            # Both later notes finish review before the initial writer returns.
            if len(stages) == 5 and (later / "unique/review/result.json").exists():
                self.assertFalse((later / "CLOSED.json").exists())
                slow.clear()
            return slow.copy()

        def fake_launch(base, title):
            stages.append((base.parent.name, base.name))
            if stages == [("id", "recover")]:
                slow.add(title)
            self.assertLessEqual(len(stages), 6)
            p = h.read(base / "packet.json")
            d = a.CACHE / title
            d.mkdir()
            h.save(
                d / "request.json",
                {"packet": h.sha(base / "packet.json"), "model": a.MODEL, "files": {}},
            )
            h.save(d / "exit.json", {"rc": 0})
            body = {"id": p["id"], "input_sha256": p["input_sha256"]}
            if base.name == "recover":
                body.update(
                    statement="different" if p["id"] == "unique" else "example",
                    status="proof_draft",
                    evidence="example",
                    locator="p.1",
                    **{k: "Derived " + k for k in h.VIEWS},
                )
            else:
                body.update(
                    decision="pass", checks={k: "Example " + k for k in h.CHECKS}, issues=[]
                )
            events = [
                (
                    "tool_use",
                    {"tool": "read", "state": {"status": "completed", "input": {"path": key}}},
                )
                for key in ("input.json", "source.lean")
            ]
            events.extend(
                [("text", {"text": json.dumps(body)}), ("step_finish", {"reason": "stop"})]
            )
            (d / "events.log").write_text(
                "".join(
                    json.dumps({"sessionID": title, "type": t, "part": p}) + "\n" for t, p in events
                )
            )

        with (
            patch.object(a, "R", a.CACHE),
            patch.object(h, "PLAN_HASH", h.sha(a.CACHE / "plan.json")),
            patch.object(h, "inventory", return_value=inventory),
            patch.object(a, "checkpoint"),
            patch.object(a, "launch", side_effect=fake_launch),
            patch.object(a, "available", return_value=True),
            patch.object(a, "database", return_value=unittest.mock.MagicMock()),
            patch.object(a, "external", return_value=0),
            patch.object(a, "units", side_effect=units),
            patch.object(a, "capacity", return_value=(10, 0, 9000)),
            patch.object(a, "confirm", return_value=None),
            patch.object(a.time, "sleep", side_effect=[None] * 4),
        ):
            a.process({folder: rows, later: extra}, {}, set(), a.collections.Counter(), self.guard)
        self.assertEqual(stages[-1], ("id", "review"))
        second = h.read(later / "CLOSED.json")
        self.assertEqual(second["counts"], {"reviewed_note": 1, "quarantine": 1})
        self.assertEqual(second["dispositions"]["duplicate"]["match"], "id")
        score = h.read(folder / "CLOSED.json")
        self.assertEqual(score["counts"], {"reviewed_note": 1})
        self.assertFalse(score["training_eligible"])

    def test_final_text_only(self):
        events = [
            ("text", {"text": "working"}),
            ("step_start", {}),
            ("text", {"text": "{}"}),
            ("step_finish", {"reason": "stop"}),
        ]
        self.log.write_text(
            "".join(json.dumps({"sessionID": "s", "type": t, "part": p}) + "\n" for t, p in events)
        )
        self.assertEqual(a.inspect_log(self.log), ("s", "{}", True, 0))

    def test_local_receipt(self):
        a.reserve(self.base)
        h.save(
            self.base / "answer.json",
            {
                "id": "id",
                "input_sha256": self.row["sha256"],
                "status": "unresolved",
                "evidence": "source",
                "gap": "lemma",
            },
        )
        receipt = {
            "task": h.read(self.base / "dispatch.json")["task"],
            "model": h.MODEL,
            "session": "abc",
            "answer_sha256": h.sha(self.base / "answer.json"),
        }
        h.finish(self.base, receipt=receipt)
        self.assertEqual(
            h.advance(self.base.parent.parent, self.row, audit=True)["status"], "quarantine"
        )
        with self.assertRaises(ValueError):
            h.finish(self.base, receipt=receipt)


if __name__ == "__main__":
    unittest.main()
