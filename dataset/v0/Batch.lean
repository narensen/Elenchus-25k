theorem n44_seed : ∀ a b : Nat, a < b → 0 < b - a := by
  intros
  omega
#print axioms n44_seed

theorem n44_cert : ∃ a b : Nat, ¬ (0 < b - a) ∧ ¬ (a < b) := by
  exact ⟨0, 0, by decide⟩
#print axioms n44_cert

theorem n48_seed : ∀ a b c : Nat, a = c + b → a - b = c := by
  intros
  omega
#print axioms n48_seed

theorem n48_cert : ∃ a b c : Nat, ¬ (a - b = c) ∧ ¬ (a = c + b) := by
  exact ⟨0, 0, 1, by decide⟩
#print axioms n48_cert

theorem n54_seed : ∀ a b c : Nat, b ≤ c → a ≤ c - b → a + b ≤ c := by
  intros
  omega
#print axioms n54_seed

theorem n54_cert : ∃ a b c : Nat, a ≤ c - b ∧ ¬ (a + b ≤ c) ∧ ¬ (b ≤ c) := by
  exact ⟨0, 1, 0, by decide⟩
#print axioms n54_cert

theorem n57_seed : ∀ a b c : Nat, c ≤ a → a < b → a - c < b - c := by
  intros
  omega
#print axioms n57_seed

theorem n57_cert : ∃ a b c : Nat, a < b ∧ ¬ (a - c < b - c) ∧ ¬ (c ≤ a) := by
  exact ⟨0, 1, 1, by decide⟩
#print axioms n57_cert

theorem n59_seed : ∀ a b c : Nat, b ≤ a → c ≤ a → a - b = a - c → b = c := by
  intros
  omega
#print axioms n59_seed

theorem n59_cert : ∃ a b c : Nat, c ≤ a ∧ a - b = a - c ∧ ¬ (b = c) ∧ ¬ (b ≤ a) := by
  exact ⟨0, 1, 0, by decide⟩
#print axioms n59_cert

theorem n69_seed : ∀ a b c : Nat, c ≤ a → a < b + c → a - c < b := by
  intros
  omega
#print axioms n69_seed

theorem n69_cert : ∃ a b c : Nat, a < b + c ∧ ¬ (a - c < b) ∧ ¬ (c ≤ a) := by
  exact ⟨0, 0, 1, by decide⟩
#print axioms n69_cert

theorem n71_seed : ∀ a b c d : Nat, a < c → b < d → a + b < c + d := by
  intros
  omega
#print axioms n71_seed

theorem n71_cert : ∃ a b c d : Nat, b < d ∧ ¬ (a + b < c + d) ∧ ¬ (a < c) := by
  exact ⟨1, 0, 0, 1, by decide⟩
#print axioms n71_cert

theorem n75_seed : ∀ a b c : Nat, 3 * a ≤ b + c → c ≤ 3 * b → a ≤ 3 * b := by
  intros
  omega
#print axioms n75_seed

theorem n75_cert : ∃ a b c : Nat, c ≤ 3 * b ∧ ¬ (a ≤ 3 * b) ∧ ¬ (3 * a ≤ b + c) := by
  exact ⟨1, 0, 0, by decide⟩
#print axioms n75_cert

theorem n77_seed : ∀ a b c : Nat, 3 * a ≤ b + c → b < 2 * c → a + b < 3 * c := by
  intros
  omega
#print axioms n77_seed

theorem n77_cert : ∃ a b c : Nat, b < 2 * c ∧ ¬ (a + b < 3 * c) ∧ ¬ (3 * a ≤ b + c) := by
  exact ⟨2, 1, 1, by decide⟩
#print axioms n77_cert

theorem n79_seed : ∀ a b c : Nat, a < b → b ≤ c → a < c := by
  intros
  omega
#print axioms n79_seed

theorem n79_cert : ∃ a b c : Nat, b ≤ c ∧ ¬ (a < c) ∧ ¬ (a < b) := by
  exact ⟨0, 0, 0, by decide⟩
#print axioms n79_cert
