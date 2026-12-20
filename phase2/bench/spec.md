Produce the 10 assigned families from phase2/bench/manifest.jsonl for your domain only. Write only phase2/bench/DOMAIN/ including families.jsonl. One JSON per id with string fields id,bind,h,k,c,seed_proof,preserved_proof,flipped_proof,inhabited_proof,joint_proof. Use core lean +v4.37.1 no imports. bind is single binder group e.g. "x y : Nat" (no parentheses). h,k,c are Lean propositions. Proof fields are complete terms starting by. Targets exactly:
seed: ∀ BIND, (H) → (K) → (C) for even id, swap H and K for odd id
preserved: ∀ BIND, (H) → (C)
flipped: ¬ (∀ BIND, (K) → (C))
inhabited: ∃ BIND, (H) ∧ (K)
joint: ∃ BIND, (K) ∧ ¬ (C) ∧ ¬ (H)
Test all 50 proofs locally with a script, no sorry, axiom, unsafe, native_decide, definitions, custom dependencies. One targeted repair per failed family. Keep rejected IDs with reason in rejected.jsonl. Avoid trivialities, near duplicates, merely varying constants, copying paper/pilot controls or dataset/release4_checked claims. Use varied mathematical mechanisms and plausible premises. No tautological conclusions, no assumption identical to conclusion. No subdelegation. Return counts only.
