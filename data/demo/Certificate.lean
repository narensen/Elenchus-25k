theorem certificate : ∃ a b m n : Nat, a ∣ b ∧ ¬ (a ^ m ∣ b ^ n) ∧ ¬ m ≤ n := by
  exact ⟨2, 2, 1, 0, by decide, by decide, by decide⟩
#print axioms certificate
