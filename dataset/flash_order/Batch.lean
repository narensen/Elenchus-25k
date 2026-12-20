theorem n45_seed : ∀ a b c : Nat, a < b → a - c < b := by
  intros
  omega
#print axioms n45_seed

theorem n45_cert : ∃ a b c : Nat, ¬ (a - c < b) ∧ ¬ (a < b) := by
  exact ⟨0, 0, 0, by decide⟩
#print axioms n45_cert

theorem n50_seed : ∀ a b c d : Nat, a + d = c + b → a - b = c - d := by
  intros
  omega
#print axioms n50_seed

theorem n50_cert : ∃ a b c d : Nat, ¬ (a - b = c - d) ∧ ¬ (a + d = c + b) := by
  exact ⟨0, 0, 1, 0, by decide⟩
#print axioms n50_cert

theorem n51_seed : ∀ a b c : Nat, a - b < c → a < b + c := by
  intros
  omega
#print axioms n51_seed

theorem n51_cert : ∃ a b c : Nat, ¬ (a < b + c) ∧ ¬ (a - b < c) := by
  exact ⟨0, 0, 0, by decide⟩
#print axioms n51_cert

theorem n58_seed : ∀ a b c : Nat, a < b → c ≤ a → a - c < b - c := by
  intros
  omega
#print axioms n58_seed

theorem n58_cert : ∃ a b c : Nat, c ≤ a ∧ ¬ (a - c < b - c) ∧ ¬ (a < b) := by
  exact ⟨0, 0, 0, by decide⟩
#print axioms n58_cert

theorem n61_seed : ∀ a b c : Nat, a - b = a - c → b ≤ a → c ≤ a → b = c := by
  intros
  omega
#print axioms n61_seed

theorem n61_cert : ∃ a b c : Nat, b ≤ a ∧ c ≤ a ∧ ¬ (b = c) ∧ ¬ (a - b = a - c) := by
  exact ⟨1, 0, 1, by decide⟩
#print axioms n61_cert

theorem n62_seed : ∀ x y : Nat, x < y → x + 1 ≤ y := by
  intros
  omega
#print axioms n62_seed

theorem n62_cert : ∃ x y : Nat, ¬ (x + 1 ≤ y) ∧ ¬ (x < y) := by
  exact ⟨0, 0, by decide⟩
#print axioms n62_cert

theorem n70_seed : ∀ a b c : Nat, a < b + c → c ≤ a → a - c < b := by
  intros
  omega
#print axioms n70_seed

theorem n70_cert : ∃ a b c : Nat, c ≤ a ∧ ¬ (a - c < b) ∧ ¬ (a < b + c) := by
  exact ⟨0, 0, 0, by decide⟩
#print axioms n70_cert

theorem n73_seed : ∀ s t u : Nat, s ≤ t → s - u ≤ t - u := by
  intros
  omega
#print axioms n73_seed

theorem n73_cert : ∃ s t u : Nat, ¬ (s - u ≤ t - u) ∧ ¬ (s ≤ t) := by
  exact ⟨1, 0, 0, by decide⟩
#print axioms n73_cert

theorem n76_seed : ∀ a b c : Nat, c ≤ 3 * b → 3 * a ≤ b + c → a ≤ 3 * b := by
  intros
  omega
#print axioms n76_seed

theorem n76_cert : ∃ a b c : Nat, 3 * a ≤ b + c ∧ ¬ (a ≤ 3 * b) ∧ ¬ (c ≤ 3 * b) := by
  exact ⟨1, 0, 3, by decide⟩
#print axioms n76_cert

theorem n78_seed : ∀ a b c : Nat, b < 2 * c → 3 * a ≤ b + c → a + b < 3 * c := by
  intros
  omega
#print axioms n78_seed

theorem n78_cert : ∃ a b c : Nat, 3 * a ≤ b + c ∧ ¬ (a + b < 3 * c) ∧ ¬ (b < 2 * c) := by
  exact ⟨0, 0, 0, by decide⟩
#print axioms n78_cert
