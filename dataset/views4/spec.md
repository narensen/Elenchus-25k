Read dataset/release3/{manifest,train}.jsonl zipped in order. For your assigned domain only, group by id. Write only dataset/views4/DOMAIN/ (create it), final rows.jsonl one JSON per id. Include id and these string fields for EACH target:
statement = faithful self-contained natural mathematical English with inline $LaTeX$ including all quantifiers/types, definitions and assumptions (no verdict, no Lean dump).
solution = concise textbook proof or concrete refutation with $LaTeX$, check reasoning against certificate.
prompt = specific mathematical context and motivation to formulate this conjecture, without giving the answer or verdict. Must make sense independently.
extension = precise useful generalization or special case of the conjecture, explain its truth or falsity with a short valid argument. Distinguish changed assumptions.
alternative = genuinely distinct proof or refutation method in mathematical English with $LaTeX$, justified, or null if no sound alternative. Avoid mere paraphrase.
issues = list of specific errors in existing views, empty if none. Include optional fixes object keyed by original angle number as string with corrected assistant prose only for angles 2,3,5 when needed.
Cover all IDs. Write individual mathematical content, no boilerplate, no raw Lean restatements or automated transliterations. Use compact batches to avoid output truncation. No edits to originals. No subdelegation. Check JSON parse and coverage. These are drafts for independent review. Return counts only.
