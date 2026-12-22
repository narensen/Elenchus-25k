# /// script
# dependencies = ["tokenizers==1.0.0"]
# ///
"""Score the separate research pilot. Never publish to training."""

import hashlib
import json
from pathlib import Path
from tokenizers import Tokenizer

root = Path("research/savant_review_trial01")
views = {"argument", "method", "hypotheses", "intuition", "exercise"}
cap = 1000


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


path = Path.home() / ".cache/elenchus/inkling.json"
if sha(path) != "7f332727f9a3f093dd452a39cc978e6757627e5dad1b0673aa4e75174f236dd6":
    raise ValueError("tokenizer drift")
tok = Tokenizer.from_file(str(path)).compile()


def unique(pairs):
    if len(dict(pairs)) != len(pairs):
        raise ValueError("duplicate key")
    return dict(pairs)


def validate(raw):
    n = len(tok.encode(raw, add_special_tokens=False).ids)
    if n > cap:
        raise ValueError(f"over cap {n}")
    x = json.loads(raw, object_pairs_hook=unique)
    if not isinstance(x, dict) or set(x) != views | {"decision", "issues"}:
        raise ValueError("keys")
    if not all(isinstance(x[k], str) and x[k].strip() for k in views):
        raise ValueError("missing view")
    d = x["decision"]
    issues = x["issues"]
    if (
        d not in ("pass", "repair", "quarantine")
        or not isinstance(issues, list)
        or bool(issues) == (d == "pass")
        or not all(isinstance(i, str) and i.strip() for i in issues)
    ):
        raise ValueError("verdict mismatch")
    return d, n


if __name__ == "__main__":
    for item in json.loads((root / "manifest.json").read_text()):
        folder = root / str(item["slot"])
        ref = Path("research/history_audit/v1/b002") / item["id"] / "review/answer.json"
        old = json.loads(ref.read_text())
        if (
            sha(folder / "candidate.json") != item["sha"]
            or sha(folder / "source.lean") != item["source"]
            or old["input_sha256"] != item["sha"]
        ):
            raise ValueError("input drift")
        p = folder / "review.json"
        try:
            print(
                item["slot"],
                old["decision"],
                *validate(p.read_bytes().decode()),
                sha(p),
            )
        except (ValueError, FileNotFoundError) as e:
            print(item["slot"], "rejected", e)
