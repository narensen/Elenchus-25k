# Qwen Math pilot

The qwen-math-pilot user service runs run.sh. Check run.log and systemctl --user is-active qwen-math-pilot before any recovery. If interrupted, start.sh resumes saved checkpoints and evaluation batches. Never run two copies.

Model metadata in model.json pins Qwen2.5-Math-1.5B-Instruct. One LoRA epoch on all checked release views with seed 42, lr 0.00005, 1536-token windows. No GRPO for Qwen. Compare original instruction checkpoint, Qwen + SFT, Kimina-Prover-Preview-Distill-1.5B and the prior Kimina + SFT + GRPO adapter. The latter two are contextual comparisons. Only the Qwen pair isolates this training intervention.

MATH-500 test data pinned in dataset.json from HuggingFaceH4/MATH-500. No literal whitespace-normalized full question matches in training messages. No guarantee of semantic disjointness or pretraining independence. Matched English prompt, one greedy response up to 2048 new tokens, native chat templates. Score final boxed answer by exact string or Math-Verify 0.9.0 equivalence. Record missing boxes and truncation. This measures answer accuracy, not proof validity. No frontier calls. No tuning on test outputs.
