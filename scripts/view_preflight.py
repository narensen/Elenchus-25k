"""Cheap checks before sealing a record. Does not confer approval."""
import re

_FORBIDDEN_CODE = re.compile(
    r'#|\b(sorry|admit|native_decide|axiom|unsafe|extern|implemented_by|run_tac|macro|elab|run_meta|set_option)\b'
)

def issues(record):
    if record["verdict"] == "UNSOLVED":
        return [] if record.get("reason") else ["missing reason"]
    views = record.get("views", {})
    target = record.get("explicit_target") or record.get("target")
    errors = []
    code = record.get("code", "")
    screened = re.sub(r'(?m)^set_option maxHeartbeats 1000000$', '', code, count=1)
    if not code.startswith("import Mathlib\n") or _FORBIDDEN_CODE.search(screened):
        errors.append("code: forbidden syntax/header (use .card instead of #(...))")
    for key in ("reasoning", "method", "hypothesis", "intuition", "textbook",
                "translation", "conjecture", "extension"):
        text = views.get(key)
        if not isinstance(text, str) or not text.strip():
            errors.append(f"{key}: missing text")
            continue
        if any(ord(c) < 32 and c != '\n' for c in text):
            errors.append(f"{key}: control character")
        # Inspect decoded math, preserving row breaks in arrays and aligned equations.
        for span in re.findall(r'(\$\$?)(.*?)\1', text, re.S):
            math = span[1]
            depth = 0
            for char in re.sub(r'\\.', '', math, flags=re.S):
                depth += (char == '{') - (char == '}')
                if depth < 0:
                    break
            if depth:
                errors.append(f"{key}: unbalanced LaTeX braces")
                break
            if (r'\begin{' not in math and
                    re.search(r'(?<!\\)\\\\[A-Za-z]+', math)):
                errors.append(f"{key}: doubled LaTeX command backslash")
                break
        if text.count('$') % 2:
            errors.append(f"{key}: check math delimiters")
        if key == "conjecture" and not text.startswith("Formulate a precise conjecture for investigation.\n"):
            errors.append("conjecture: must start with 'Formulate a precise conjecture for investigation.\\n'")
        if key == "translation" and (not target or not text.endswith(target)):
            errors.append("translation: copy exact target including whitespace")
    return errors
