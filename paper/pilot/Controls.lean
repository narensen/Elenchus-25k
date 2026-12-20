theorem gap_seed : ∀ a b : Nat, a ≤ b → a < b → 0 < b - a := by intros; omega
#print axioms gap_seed

theorem gap_seed_inhabited : ∃ a b : Nat, (a < b) ∧ (a ≤ b) := by exact ⟨0, 1, by decide⟩
#print axioms gap_seed_inhabited

theorem gap_preserved : ∀ a b : Nat, a < b → 0 < b - a := by intros; omega
#print axioms gap_preserved

theorem gap_flipped : ¬ (∀ a b : Nat, a ≤ b → 0 < b - a) := by intro h; have bad := h 0 0 (by decide); revert bad; decide
#print axioms gap_flipped

theorem gap_flipped_joint : ∃ a b : Nat, (a ≤ b) ∧ ¬ (0 < b - a) ∧ ¬ (a < b) := by exact ⟨0, 0, by decide⟩
#print axioms gap_flipped_joint

theorem distance_seed : ∀ a b : Int, a ≤ b → a ≤ b + 1 → 0 ≤ b - a := by intros; omega
#print axioms distance_seed

theorem distance_seed_inhabited : ∃ a b : Int, (a ≤ b) ∧ (a ≤ b + 1) := by exact ⟨0, 0, by decide⟩
#print axioms distance_seed_inhabited

theorem distance_preserved : ∀ a b : Int, a ≤ b → 0 ≤ b - a := by intros; omega
#print axioms distance_preserved

theorem distance_flipped : ¬ (∀ a b : Int, a ≤ b + 1 → 0 ≤ b - a) := by intro h; have bad := h 1 0 (by decide); revert bad; decide
#print axioms distance_flipped

theorem distance_flipped_joint : ∃ a b : Int, (a ≤ b + 1) ∧ ¬ (0 ≤ b - a) ∧ ¬ (a ≤ b) := by exact ⟨1, 0, by decide⟩
#print axioms distance_flipped_joint

theorem budget_seed : ∀ a b c : Nat, a ≤ c → a + b ≤ c → b ≤ c - a := by intros; omega
#print axioms budget_seed

theorem budget_seed_inhabited : ∃ a b c : Nat, (a + b ≤ c) ∧ (a ≤ c) := by exact ⟨0, 0, 0, by decide⟩
#print axioms budget_seed_inhabited

theorem budget_preserved : ∀ a b c : Nat, a + b ≤ c → b ≤ c - a := by intros; omega
#print axioms budget_preserved

theorem budget_flipped : ¬ (∀ a b c : Nat, a ≤ c → b ≤ c - a) := by intro h; have bad := h 0 1 0 (by decide); revert bad; decide
#print axioms budget_flipped

theorem budget_flipped_joint : ∃ a b c : Nat, (a ≤ c) ∧ ¬ (b ≤ c - a) ∧ ¬ (a + b ≤ c) := by exact ⟨0, 1, 0, by decide⟩
#print axioms budget_flipped_joint

theorem average_seed : ∀ a b c : Int, 2 * c = a + b → a + b ≤ 2 * c → a = 2 * c - b := by intros; omega
#print axioms average_seed

theorem average_seed_inhabited : ∃ a b c : Int, (2 * c = a + b) ∧ (a + b ≤ 2 * c) := by exact ⟨0, 0, 0, by decide⟩
#print axioms average_seed_inhabited

theorem average_preserved : ∀ a b c : Int, 2 * c = a + b → a = 2 * c - b := by intros; omega
#print axioms average_preserved

theorem average_flipped : ¬ (∀ a b c : Int, a + b ≤ 2 * c → a = 2 * c - b) := by intro h; have bad := h 0 0 1 (by decide); revert bad; decide
#print axioms average_flipped

theorem average_flipped_joint : ∃ a b c : Int, (a + b ≤ 2 * c) ∧ ¬ (a = 2 * c - b) ∧ ¬ (2 * c = a + b) := by exact ⟨0, 0, 1, by decide⟩
#print axioms average_flipped_joint

theorem interval_seed : ∀ x y : Int, 0 ≤ y → 0 ≤ x ∧ x ≤ y → x ≤ y + 1 := by intros; omega
#print axioms interval_seed

theorem interval_seed_inhabited : ∃ x y : Int, (0 ≤ x ∧ x ≤ y) ∧ (0 ≤ y) := by exact ⟨0, 0, by decide⟩
#print axioms interval_seed_inhabited

theorem interval_preserved : ∀ x y : Int, 0 ≤ x ∧ x ≤ y → x ≤ y + 1 := by intros; omega
#print axioms interval_preserved

theorem interval_flipped : ¬ (∀ x y : Int, 0 ≤ y → x ≤ y + 1) := by intro h; have bad := h 2 0 (by decide); revert bad; decide
#print axioms interval_flipped

theorem interval_flipped_joint : ∃ x y : Int, (0 ≤ y) ∧ ¬ (x ≤ y + 1) ∧ ¬ (0 ≤ x ∧ x ≤ y) := by exact ⟨2, 0, by decide⟩
#print axioms interval_flipped_joint

theorem parity_seed : ∀ a b : Nat, a = 2*b → a % 2 = 0 → a / 2 = b := by intros; omega
#print axioms parity_seed

theorem parity_seed_inhabited : ∃ a b : Nat, (a = 2*b) ∧ (a % 2 = 0) := by exact ⟨0, 0, by decide⟩
#print axioms parity_seed_inhabited

theorem parity_preserved : ∀ a b : Nat, a = 2*b → a / 2 = b := by intros; omega
#print axioms parity_preserved

theorem parity_flipped : ¬ (∀ a b : Nat, a % 2 = 0 → a / 2 = b) := by intro h; have bad := h 0 1 (by decide); revert bad; decide
#print axioms parity_flipped

theorem parity_flipped_joint : ∃ a b : Nat, (a % 2 = 0) ∧ ¬ (a / 2 = b) ∧ ¬ (a = 2*b) := by exact ⟨0, 1, by decide⟩
#print axioms parity_flipped_joint

theorem remainder_seed : ∀ a b : Nat, b ≤ a → a = 3*b + 1 → a % 3 = 1 := by intros; omega
#print axioms remainder_seed

theorem remainder_seed_inhabited : ∃ a b : Nat, (a = 3*b + 1) ∧ (b ≤ a) := by exact ⟨1, 0, by decide⟩
#print axioms remainder_seed_inhabited

theorem remainder_preserved : ∀ a b : Nat, a = 3*b + 1 → a % 3 = 1 := by intros; omega
#print axioms remainder_preserved

theorem remainder_flipped : ¬ (∀ a b : Nat, b ≤ a → a % 3 = 1) := by intro h; have bad := h 0 0 (by decide); revert bad; decide
#print axioms remainder_flipped

theorem remainder_flipped_joint : ∃ a b : Nat, (b ≤ a) ∧ ¬ (a % 3 = 1) ∧ ¬ (a = 3*b + 1) := by exact ⟨0, 0, by decide⟩
#print axioms remainder_flipped_joint

theorem minimum_seed : ∀ x y z : Int, x ≤ y ∧ x ≤ z → x ≤ y → x ≤ min y z := by intros; omega
#print axioms minimum_seed

theorem minimum_seed_inhabited : ∃ x y z : Int, (x ≤ y ∧ x ≤ z) ∧ (x ≤ y) := by exact ⟨0, 0, 0, by decide⟩
#print axioms minimum_seed_inhabited

theorem minimum_preserved : ∀ x y z : Int, x ≤ y ∧ x ≤ z → x ≤ min y z := by intros; omega
#print axioms minimum_preserved

theorem minimum_flipped : ¬ (∀ x y z : Int, x ≤ y → x ≤ min y z) := by intro h; have bad := h 1 1 0 (by decide); revert bad; decide
#print axioms minimum_flipped

theorem minimum_flipped_joint : ∃ x y z : Int, (x ≤ y) ∧ ¬ (x ≤ min y z) ∧ ¬ (x ≤ y ∧ x ≤ z) := by exact ⟨1, 1, 0, by decide⟩
#print axioms minimum_flipped_joint

theorem triangle_seed : ∀ a b c : Nat, a + b ≥ c → a + b > c → 1 ≤ a + b - c := by intros; omega
#print axioms triangle_seed

theorem triangle_seed_inhabited : ∃ a b c : Nat, (a + b > c) ∧ (a + b ≥ c) := by exact ⟨1, 1, 1, by decide⟩
#print axioms triangle_seed_inhabited

theorem triangle_preserved : ∀ a b c : Nat, a + b > c → 1 ≤ a + b - c := by intros; omega
#print axioms triangle_preserved

theorem triangle_flipped : ¬ (∀ a b c : Nat, a + b ≥ c → 1 ≤ a + b - c) := by intro h; have bad := h 1 1 2 (by decide); revert bad; decide
#print axioms triangle_flipped

theorem triangle_flipped_joint : ∃ a b c : Nat, (a + b ≥ c) ∧ ¬ (1 ≤ a + b - c) ∧ ¬ (a + b > c) := by exact ⟨1, 1, 2, by decide⟩
#print axioms triangle_flipped_joint

theorem scaling_seed : ∀ a b : Nat, 3*a ≤ 2*b → a ≤ b → a + a + a ≤ b + b := by intros; omega
#print axioms scaling_seed

theorem scaling_seed_inhabited : ∃ a b : Nat, (3*a ≤ 2*b) ∧ (a ≤ b) := by exact ⟨0, 0, by decide⟩
#print axioms scaling_seed_inhabited

theorem scaling_preserved : ∀ a b : Nat, 3*a ≤ 2*b → a + a + a ≤ b + b := by intros; omega
#print axioms scaling_preserved

theorem scaling_flipped : ¬ (∀ a b : Nat, a ≤ b → a + a + a ≤ b + b) := by intro h; have bad := h 1 1 (by decide); revert bad; decide
#print axioms scaling_flipped

theorem scaling_flipped_joint : ∃ a b : Nat, (a ≤ b) ∧ ¬ (a + a + a ≤ b + b) ∧ ¬ (3*a ≤ 2*b) := by exact ⟨1, 1, by decide⟩
#print axioms scaling_flipped_joint

theorem translation_seed : ∀ a b c : Nat, a ≤ b → a + c = b → b - a = c := by intros; omega
#print axioms translation_seed

theorem translation_seed_inhabited : ∃ a b c : Nat, (a + c = b) ∧ (a ≤ b) := by exact ⟨0, 0, 0, by decide⟩
#print axioms translation_seed_inhabited

theorem translation_preserved : ∀ a b c : Nat, a + c = b → b - a = c := by intros; omega
#print axioms translation_preserved

theorem translation_flipped : ¬ (∀ a b c : Nat, a ≤ b → b - a = c) := by intro h; have bad := h 0 0 1 (by decide); revert bad; decide
#print axioms translation_flipped

theorem translation_flipped_joint : ∃ a b c : Nat, (a ≤ b) ∧ ¬ (b - a = c) ∧ ¬ (a + c = b) := by exact ⟨0, 0, 1, by decide⟩
#print axioms translation_flipped_joint

theorem radius_seed : ∀ x r : Int, -r ≤ x ∧ x ≤ r → 0 ≤ r → x ≤ r := by intros; omega
#print axioms radius_seed

theorem radius_seed_inhabited : ∃ x r : Int, (-r ≤ x ∧ x ≤ r) ∧ (0 ≤ r) := by exact ⟨0, 0, by decide⟩
#print axioms radius_seed_inhabited

theorem radius_preserved : ∀ x r : Int, -r ≤ x ∧ x ≤ r → x ≤ r := by intros; omega
#print axioms radius_preserved

theorem radius_flipped : ¬ (∀ x r : Int, 0 ≤ r → x ≤ r) := by intro h; have bad := h 1 0 (by decide); revert bad; decide
#print axioms radius_flipped

theorem radius_flipped_joint : ∃ x r : Int, (0 ≤ r) ∧ ¬ (x ≤ r) ∧ ¬ (-r ≤ x ∧ x ≤ r) := by exact ⟨1, 0, by decide⟩
#print axioms radius_flipped_joint
