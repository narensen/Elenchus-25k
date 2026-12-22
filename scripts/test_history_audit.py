import tempfile
import unittest
from pathlib import Path

import history_audit as h


class HistoryTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.folder = Path(tmp.name)
        src = self.folder / "original.json"
        h.save(src, {"id": "a"})
        self.row = {
            "id": "a",
            "file": str(src),
            "source": str(src),
            "route": "recover",
            "sha256": h.sha(src),
            "source_sha256": h.sha(src),
            "baseline_text_match": False,
        }

    def state(self):
        return h.advance(self.folder, self.row)

    def submit(self, stage, value, task=None):
        self.assertEqual(self.state()["stage"], stage)
        folder = self.folder / "a" / stage
        h.register(folder, "node:delegated-task:" + (task or stage), h.MODEL)
        p = h.read(folder / "packet.json")
        h.save(folder / "answer.json", dict(id="a", input_sha256=p["input_sha256"], **value))
        h.finish(folder)

    def note(self):
        return dict(
            status="proof_draft",
            statement="A",
            locator="Source p. 1",
            evidence="Checked",
            **{k: "Derived " + k for k in h.VIEWS},
        )

    def review(self, decision):
        return {
            "decision": decision,
            "issues": [] if decision == "pass" else ["fix"],
            "checks": {k: "checked" for k in h.CHECKS},
        }

    def test_repair_needs_new_review(self):
        self.submit("recover", self.note())
        self.submit("review", self.review("repair"))
        self.submit("repair", dict(self.note(), argument="different proof"))
        self.assertEqual(self.state()["status"], "ready")
        self.submit("review2", self.review("pass"))
        self.assertEqual(self.state()["status"], "reviewed_note")
        self.assertEqual(self.state(), self.state())

    def test_retry_bound(self):
        self.submit("recover", {})
        self.submit("repair", {})
        self.assertEqual(self.state()["status"], "quarantine")

    def test_early_output_cannot_queue_a_second_writer(self):
        self.state()
        h.save(self.folder / "a/recover/answer.json", {})
        self.assertEqual(self.state()["status"], "unbound")

    def test_coordinator_can_only_downgrade(self):
        self.submit("recover", self.note())
        self.submit("review", self.review("pass"))
        base = self.folder / "a/review"
        h.save(
            base / "hold.json",
            {
                "reason": "wrong scope",
                "candidate": self.state()["sha256"],
                "review": h.sha(base / "answer.json"),
            },
        )
        self.assertEqual(self.state()["status"], "quarantine")

    def test_terminal_scorecard(self):
        self.submit("recover", self.note())
        self.submit("review", self.review("pass"))
        states = h.reconcile(self.folder, {"a": self.row}, {}, set(), audit=True)
        score = h.closure(self.folder, states)
        self.assertEqual(score["counts"], {"reviewed_note": 1})
        self.assertFalse(score["training_eligible"])
        self.assertEqual(score["outcomes"], {"recover/proof_draft": 1})
        states = h.reconcile(self.folder, {"a": self.row}, {h.digest("A"): "prior"}, set())
        self.assertEqual(states["a"]["status"], "quarantine")

    def test_unresolved(self):
        self.submit(
            "recover", {"status": "unresolved", "evidence": "paper", "gap": "missing lemma"}
        )
        self.assertEqual(self.state()["status"], "quarantine")

    def test_reused_task(self):
        self.submit("recover", self.note())
        self.submit("review", self.review("pass"), task="recover")
        with self.assertRaises(ValueError):
            self.state()

    def test_modified_answer(self):
        self.submit("recover", self.note())
        self.submit("review", self.review("pass"))
        (self.folder / "a/recover/answer.json").write_text("{}")
        with self.assertRaises(ValueError):
            self.state()

    def test_reject_stale_review(self):
        p = {"stage": "review", "id": "a", "input_sha256": "new"}
        with self.assertRaises(ValueError):
            h.validate(p, dict(self.review("pass"), id="a", input_sha256="old"))

    def test_no_partial_closure(self):
        with self.assertRaises(ValueError):
            h.closure(self.folder, {"a": self.state()})

    def test_missing_id_blocks_closure(self):
        h.prepare(self.folder, {"a": self.row})
        with self.assertRaisesRegex(ValueError, "missing dispositions"):
            h.closure(self.folder, {})

    def test_wrong_provider_model(self):
        self.state()
        with self.assertRaises(ValueError):
            h.register(self.folder / "a/recover", "node:delegated-task:1", h.MODEL + "-fast")

    def test_review_requires_every_gate(self):
        self.submit("recover", self.note())
        bad = self.review("pass")
        del bad["checks"]["scope"]
        self.submit("review", bad)
        self.assertEqual(self.state()["stage"], "repair")

    def test_katex(self):
        self.assertEqual(h.math_check(["$x$ and $$y^2$$"]), 2)
        for bad in ["$x", "$$y$", r"$\badcommand$"]:
            with self.assertRaises(ValueError):
                h.math_check([bad])

    def test_duplicate_components(self):
        rows = {
            "i": {"module": "r0012", "family": "a", "same_statement": ["j"]},
            "j": {"module": "r0001", "family": "b", "same_statement": ["i"]},
            "k": {"module": "r0001", "family": "b", "same_statement": []},
        }
        self.assertEqual(list(h.batches(rows, 1)), [["i", "j", "k"]])

    def test_duplicate_key(self):
        f = self.folder / "bad"
        f.write_text('{"id":1,"id":2}')
        with self.assertRaises(ValueError):
            h.read(f)


if __name__ == "__main__":
    unittest.main()
