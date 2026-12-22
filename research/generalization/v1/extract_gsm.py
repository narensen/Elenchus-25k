#!/usr/bin/env python3
"""Deterministic GSM8K TRAIN extractor for Elenchus research pilot.

Pinned source: openai/grade-school-math
Revision: 3101c7d5072418e28b9008a6636bde82a006892c
License: MIT

Reads work/gsm/train.jsonl relative to this script and writes
work/gsm_pool.jsonl using Python stdlib only.
"""

from __future__ import annotations

from collections import Counter
from fractions import Fraction
import hashlib
import json
from pathlib import Path
import re

SOURCE_REPO = "openai/grade-school-math"
SOURCE_REV = "3101c7d5072418e28b9008a6636bde82a006892c"
SOURCE_LICENSE = "MIT"

BASE_DIR = Path(__file__).resolve().parent
INPUT_PATH = BASE_DIR / "work" / "gsm" / "train.jsonl"
OUTPUT_PATH = BASE_DIR / "work" / "gsm_pool.jsonl"

ANN_RE = re.compile(r"<<([^<>]*)>>")
HASH_RE = re.compile(r"(?m)^####\s*(.+?)\s*$")
NUM_LITERAL_RE = re.compile(r"^-?(?:\d+(?:\.\d+)?|\.\d+)$")
FORMATTED_NUM_RE = re.compile(
    r"^(-?(?:(?:\d{1,3}(?:,\d{3})+|\d+)(?:\.\d+)?|\.\d+))$"
)
DISP_NUM_RE = re.compile(
    r"(-?(?:(?:\d{1,3}(?:,\d{3})+|\d+)(?:\.\d+)?|\.\d+))"
)
DISP_CONTINUATION_RE = re.compile(r"(?:\d|\.\d|,\d|/\d)")
TOKEN_RE = re.compile(r"\s*(?:(\d+(?:\.\d+)?|\.\d+)|([+\-*/()]))")
MAX_PAREN_DEPTH = 64


class ExprError(ValueError):
    """Raised when an annotation expression is unsupported or malformed."""


def eval_rational(expr: str) -> Fraction:
    """Safely evaluate restricted rational arithmetic (+ - * / parens, decimals)."""
    if not expr or not expr.strip():
        raise ExprError("empty_expression")

    tokens: list[tuple[str, Fraction | str]] = []
    pos = 0
    length = len(expr)
    while pos < length:
        match = TOKEN_RE.match(expr, pos)
        if match is None:
            if expr[pos:].isspace():
                break
            raise ExprError("unsupported_token")
        num_str, op_str = match.group(1), match.group(2)
        if num_str is not None:
            tokens.append(("NUM", Fraction(num_str)))
        else:
            tokens.append(("OP", op_str))
        pos = match.end()

    if not tokens:
        raise ExprError("empty_expression")

    idx = 0

    def peek() -> tuple[str | None, Fraction | str | None]:
        if idx < len(tokens):
            return tokens[idx]
        return (None, None)

    def consume() -> tuple[str, Fraction | str]:
        nonlocal idx
        tok = tokens[idx]
        idx += 1
        return tok

    def parse_expr(depth: int) -> Fraction:
        val = parse_term(depth)
        while True:
            kind, tok = peek()
            if kind == "OP" and tok in ("+", "-"):
                consume()
                rhs = parse_term(depth)
                val = val + rhs if tok == "+" else val - rhs
            else:
                break
        return val

    def parse_term(depth: int) -> Fraction:
        val = parse_factor(depth)
        while True:
            kind, tok = peek()
            if kind == "OP" and tok in ("*", "/"):
                consume()
                rhs = parse_factor(depth)
                if tok == "/":
                    if rhs == 0:
                        raise ExprError("division_by_zero")
                    val = val / rhs
                else:
                    val = val * rhs
            else:
                break
        return val

    def parse_factor(depth: int) -> Fraction:
        if depth > MAX_PAREN_DEPTH:
            raise ExprError("max_depth_exceeded")
        kind, tok = peek()
        if kind == "OP" and tok in ("+", "-"):
            consume()
            val = parse_factor(depth + 1)
            return val if tok == "+" else -val
        if kind == "OP" and tok == "(":
            consume()
            val = parse_expr(depth + 1)
            if peek() != ("OP", ")"):
                raise ExprError("unclosed_paren")
            consume()
            return val
        if kind == "NUM":
            consume()
            assert isinstance(tok, Fraction)
            return tok
        raise ExprError("unexpected_token")

    result = parse_expr(0)
    if idx != len(tokens):
        raise ExprError("trailing_tokens")
    return result


def parse_formatted_num(text: str) -> Fraction:
    if not FORMATTED_NUM_RE.fullmatch(text):
        raise ExprError("invalid_formatted_number")
    return Fraction(text.replace(",", ""))


def verify_solution(answer: str) -> tuple[bool, str, list[str]]:
    """Verify calculator annotations, displayed values, and final #### value.

    Returns (ok, reason, expressions).
    """
    if answer.count("<<") != answer.count(">>"):
        return (False, "unbalanced_annotations", [])

    anns = list(ANN_RE.finditer(answer))
    if len(anns) != answer.count("<<"):
        return (False, "malformed_annotations", [])
    if len(anns) < 2:
        return (False, "fewer_than_two_annotations", [])

    hash_matches = list(HASH_RE.finditer(answer))
    if len(hash_matches) != 1:
        return (False, "invalid_final_marker", [])
    final_match = hash_matches[0]
    if answer[final_match.end() :].strip():
        return (False, "trailing_after_final", [])
    try:
        final_val = parse_formatted_num(final_match.group(1))
    except ExprError:
        return (False, "invalid_final_number", [])

    expressions: list[str] = []
    last_val: Fraction | None = None

    for match in anns:
        body = match.group(1)
        if body.count("=") != 1:
            return (False, "malformed_annotation_body", [])
        expr_str, res_str = body.split("=", 1)
        if not NUM_LITERAL_RE.fullmatch(res_str):
            return (False, "invalid_annotation_result", [])
        try:
            expr_val = eval_rational(expr_str)
            res_val = Fraction(res_str)
        except ExprError as exc:
            return (False, f"expr_error:{exc}", [])

        if expr_val != res_val:
            return (False, "annotation_value_mismatch", [])

        after = answer[match.end() :]
        disp_match = DISP_NUM_RE.match(after)
        if disp_match is None:
            return (False, "missing_displayed_result", [])
        tail = after[disp_match.end() : disp_match.end() + 4]
        if DISP_CONTINUATION_RE.match(tail):
            return (False, "ambiguous_displayed_result", [])
        disp_val = Fraction(disp_match.group(1).replace(",", ""))
        if disp_val != res_val:
            return (False, "displayed_result_mismatch", [])

        expressions.append(expr_str)
        last_val = res_val

    assert last_val is not None
    if final_val != last_val:
        return (False, "final_mismatch_last_annotation", [])

    return (True, "ok", expressions)


TOPIC_RULES: list[tuple[str, re.Pattern[str]]] = [
    (
        "percentage",
        re.compile(
            r"%|\bpercent(?:age)?\b|\bdiscount\b|\btip\b|\btax\b|\bcommission\b|\binterest\b",
            re.IGNORECASE,
        ),
    ),
    (
        "distance_speed",
        re.compile(
            r"\b(?:miles?|kilometers?|meters?|km|mph|speed|velocity|fast|drove|drive|travel(?:ed|s|ing)?|distance)\b",
            re.IGNORECASE,
        ),
    ),
    (
        "geometry",
        re.compile(
            r"\b(?:area|perimeter|square|rectangle|rectangular|triangle|circle|radius|diameter|volume|cubic|feet|foot|inches?|yard|yards|length|width|height)\b",
            re.IGNORECASE,
        ),
    ),
    (
        "age",
        re.compile(
            r"\b(?:years?\s+old|age|older|younger|born|birthday)\b",
            re.IGNORECASE,
        ),
    ),
    (
        "average",
        re.compile(r"\b(?:average|mean)\b", re.IGNORECASE),
    ),
    (
        "ratio_rate",
        re.compile(
            r"\b(?:ratio|proportion|rate|per\s+(?:hour|minute|second|day|week|month|year|gallon|mile|pound|kg|oz|liter|pack|box))\b",
            re.IGNORECASE,
        ),
    ),
    (
        "fractions",
        re.compile(
            r"\b(?:half|halves|third|thirds|quarter|quarters|fourth|fifths?|sixths?|eighths?|tenths?|fraction|1/[2-9]|2/3|3/4|1/4|1/3)\b",
            re.IGNORECASE,
        ),
    ),
    (
        "money",
        re.compile(
            r"[$€£]|\b(?:dollars?|cents?|cost|costs|price|paid|pay|pays|spend|spent|earn|earns|earned|profit|revenue|salary|wage|savings?|wallet|buy|buys|bought|sell|sells|sold|change|budget|bill)\b",
            re.IGNORECASE,
        ),
    ),
    (
        "time_schedule",
        re.compile(
            r"\b(?:hours?|minutes?|seconds?|days?|weeks?|months?|years?|a\.?m\.?|p\.?m\.?|clock|schedule|midnight|noon)\b",
            re.IGNORECASE,
        ),
    ),
]


def classify_topic(question: str) -> str:
    for topic, pattern in TOPIC_RULES:
        if pattern.search(question):
            return topic
    return "arithmetic"


TRANSLATION_RE = re.compile(
    r"\b(?:"
    r"ratio\s+of|"
    r"(?:twice|thrice|double|triple|half|one[- ]half|one[- ]third|two[- ]thirds|one[- ]fourth|three[- ]fourths|quarter)\s+as\s+(?:many|much|old|long|tall|big|fast|heavy|far|high|wide|expensive|cheap)|"
    r"\d+\s+times\s+(?:as\s+(?:many|much|old|long|tall|big|fast|heavy|far|high|wide)|more\s+than|less\s+than|the\s+number|the\s+amount|the\s+age)|"
    r"(?:more|less|fewer|older|younger|longer|shorter|taller|heavier|faster)\s+than\s+(?:twice|thrice|half|\d+\s+times)|"
    r"(?:percent|%)\s+(?:of|more|less|increase|decrease|discount|off|tax|tip)|"
    r"sum\s+of|difference\s+between|product\s+of|combined\s+total|in\s+proportion|"
    r"if\s+the\s+total|altogether.*how\s+(?:many|much)\s+(?:more|less|each|did|does|was|were)|"
    r"equation|express|model"
    r")\b",
    re.IGNORECASE,
)


def classify_task(question: str) -> str:
    if TRANSLATION_RE.search(question):
        return "translation"
    return "multi"


def classify_method(question: str, expressions: list[str]) -> str:
    ops = set()
    has_parens = False
    for expr in expressions:
        for ch in expr:
            if ch in "+-*/":
                ops.add(ch)
            elif ch in "()":
                has_parens = True

    if "%" in question or re.search(
        r"\b(?:percent(?:age)?|discount|tax|tip|commission|interest)\b",
        question,
        re.IGNORECASE,
    ):
        return "percentage_scaling"
    if re.search(r"\b(?:average|mean)\b", question, re.IGNORECASE) and "/" in ops:
        return "average_computation"
    if re.search(
        r"\b(?:ratio|proportion|twice|thrice|times\s+as|half\s+as|third\s+as|quarter\s+as)\b",
        question,
        re.IGNORECASE,
    ):
        if "-" in ops:
            return "relational_comparison"
        return "proportional_scaling"
    if has_parens:
        return "grouped_expression"
    if ops == {"+"}:
        return "cumulative_sum"
    if ops == {"-"}:
        return "sequential_subtraction"
    if ops == {"*"}:
        return "chained_multiplication"
    if ops == {"*", "+"}:
        return "weighted_sum"
    if ops == {"*", "-"} or ops == {"+", "-", "*"}:
        return "total_and_remainder"
    if "/" in ops and "*" in ops:
        return "unit_rate_conversion"
    if "/" in ops and "-" in ops:
        return "partition_and_remainder"
    if "/" in ops and "+" in ops:
        return "partition_and_sum"
    if ops == {"+", "-"}:
        return "addition_subtraction"
    if ops == {"/"}:
        return "chained_division"
    return "multi_step_arithmetic"


def main() -> int:
    if not INPUT_PATH.is_file():
        raise SystemExit(f"Missing pinned input file: {INPUT_PATH}")

    raw_bytes = INPUT_PATH.read_bytes()
    input_sha256 = hashlib.sha256(raw_bytes).hexdigest()
    lines = raw_bytes.splitlines(keepends=True)

    skip_reasons: Counter[str] = Counter()
    topic_counts: Counter[str] = Counter()
    method_counts: Counter[str] = Counter()
    task_counts: Counter[str] = Counter()
    step_counts: Counter[int] = Counter()

    OUTPUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    kept = 0
    seen_questions: set[str] = set()

    with OUTPUT_PATH.open("w", encoding="utf-8", newline="\n") as out:
        for line_no, line_bytes in enumerate(lines, start=1):
            try:
                record = json.loads(line_bytes.decode("utf-8"))
            except (UnicodeDecodeError, json.JSONDecodeError):
                skip_reasons["invalid_json"] += 1
                continue

            if (
                not isinstance(record, dict)
                or not isinstance(record.get("question"), str)
                or not isinstance(record.get("answer"), str)
            ):
                skip_reasons["invalid_schema"] += 1
                continue

            question = record["question"]
            solution = record["answer"]

            ok, reason, expressions = verify_solution(solution)
            if not ok:
                skip_reasons[reason] += 1
                continue

            if question in seen_questions:
                skip_reasons["duplicate_question"] += 1
                continue
            seen_questions.add(question)

            steps = len(expressions)
            topic = classify_topic(question)
            method = classify_method(question, expressions)
            task = classify_task(question)
            raw_sha256 = hashlib.sha256(line_bytes).hexdigest()

            out_row = {
                "id": f"gsm-{line_no}",
                "question": question,
                "solution": solution,
                "line": line_no,
                "raw_sha256": raw_sha256,
                "steps": steps,
                "topic": topic,
                "method": method,
                "task": task,
            }
            out.write(json.dumps(out_row, ensure_ascii=False) + "\n")

            kept += 1
            topic_counts[topic] += 1
            method_counts[method] += 1
            task_counts[task] += 1
            step_counts[steps] += 1

    output_sha256 = hashlib.sha256(OUTPUT_PATH.read_bytes()).hexdigest()

    print(f"source: {SOURCE_REPO}@{SOURCE_REV} ({SOURCE_LICENSE})")
    print(f"input: {INPUT_PATH} sha256={input_sha256}")
    print(f"output: {OUTPUT_PATH} sha256={output_sha256}")
    print(f"total_lines: {len(lines)}")
    print(f"kept: {kept}")
    print(f"skipped: {sum(skip_reasons.values())}")
    print("skip_reasons:", dict(sorted(skip_reasons.items())))
    print("task_counts:", dict(sorted(task_counts.items())))
    print("topic_counts:", dict(sorted(topic_counts.items())))
    print("method_counts:", dict(sorted(method_counts.items())))
    print("step_range:", (min(step_counts), max(step_counts)) if step_counts else None)
    print("step_counts:", dict(sorted(step_counts.items())))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
