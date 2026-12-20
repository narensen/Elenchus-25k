theorem geom_refl_x_involution : ∀ p : Int × Int, ((p.1, -p.2).1, -((p.1, -p.2).2)) = p := by intro p; ext <;> simp

#print axioms geom_refl_x_involution

theorem geom_refl_y_involution : ∀ p : Int × Int, (-(-p.1), p.2) = p := by intro p; ext <;> simp

#print axioms geom_refl_y_involution

theorem geom_refl_origin_involution : ∀ p : Int × Int, (-(-p.1), -(-p.2)) = p := by intro p; ext <;> simp

#print axioms geom_refl_origin_involution

theorem geom_refl_diag_involution : ∀ p : Int × Int, ((p.2, p.1).2, (p.2, p.1).1) = p := by intro p; ext <;> simp

#print axioms geom_refl_diag_involution

theorem geom_refl_x_preserves_distance : ∀ p q : Int × Int, Int.natAbs (p.1 - q.1) + Int.natAbs (-p.2 - -q.2) = Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) := by intro p q; have h : -p.2 - -q.2 = -(p.2 - q.2) := (by omega); rw [h, Int.natAbs_neg]

#print axioms geom_refl_x_preserves_distance

theorem geom_refl_origin_preserves_distance : ∀ p q : Int × Int, Int.natAbs (-p.1 - -q.1) + Int.natAbs (-p.2 - -q.2) = Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) := by intro p q; have h1 : -p.1 - -q.1 = -(p.1 - q.1) := (by omega); have h2 : -p.2 - -q.2 = -(p.2 - q.2) := (by omega); rw [h1, h2, Int.natAbs_neg, Int.natAbs_neg]

#print axioms geom_refl_origin_preserves_distance

theorem geom_refl_diag_preserves_distance : ∀ p q : Int × Int, Int.natAbs (p.2 - q.2) + Int.natAbs (p.1 - q.1) = Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) := by intro p q; exact Nat.add_comm _ _

#print axioms geom_refl_diag_preserves_distance

theorem geom_refl_origin_fixes_iff : ∀ p : Int × Int, (-p.1, -p.2) = p ↔ p.1 = 0 ∧ p.2 = 0 := by
  intro p
  constructor
  · intro h
    have h1 := congrArg Prod.fst h
    have h2 := congrArg Prod.snd h
    simp at h1 h2
    omega
  · intro hp
    rcases hp with ⟨h1, h2⟩
    ext <;> simp [h1, h2]

#print axioms geom_refl_origin_fixes_iff

theorem geom_refl_x_fixed_line : ∀ p : Int × Int, (p.1, -p.2) = p ↔ p.2 = 0 := by
  intro p
  constructor
  · intro h
    have h2 := congrArg Prod.snd h
    simp at h2 <;> omega
  · intro h2
    ext <;> simp [h2]

#print axioms geom_refl_x_fixed_line

theorem geom_refl_x_preserves_midpoint : ∀ p q r : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → (2 * r.1 = p.1 + q.1 ∧ 2 * (-r.2) = -p.2 + -q.2) := by intro p q r h; rcases h with ⟨h1, h2⟩; constructor <;> omega

#print axioms geom_refl_x_preserves_midpoint

theorem geom_br_refl_x_not_identity : ¬ (∀ p : Int × Int, (p.1, -p.2) = p) := by intro h; have h0 := h ((0:Int), 1); have h2 := congrArg Prod.snd h0; simp at h2 <;> omega

#print axioms geom_br_refl_x_not_identity

theorem geom_br_refl_origin_fixed_from_x_zero : ¬ (∀ p : Int × Int, p.1 = 0 → (-p.1, -p.2) = p) := by intro h; have hc := h ((0:Int), 1) (by omega); have h2 := congrArg Prod.snd hc; simp at h2 <;> omega

#print axioms geom_br_refl_origin_fixed_from_x_zero

theorem geom_br_refl_x_fix_axis_only : ¬ (∀ p : Int × Int, (p.1, -p.2) = p → p.1 = 0) := by intro h; have hc := h ((1:Int), 0) (by ext <;> simp); simp at hc <;> omega

#print axioms geom_br_refl_x_fix_axis_only

theorem geom_br_refl_diag_fix_axis_only : ¬ (∀ p : Int × Int, (p.2, p.1) = p → p.1 = 0) := by intro h; have hc := h ((1:Int), 1) (by ext <;> simp); simp at hc <;> omega

#print axioms geom_br_refl_diag_fix_axis_only

theorem geom_br_refl_x_distance_plus_one : ¬ (∀ p q : Int × Int, Int.natAbs (p.1 - q.1) + Int.natAbs (-p.2 - -q.2) = Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) + 1) := by intro h; have hc := h ((0:Int), 0) ((0:Int), 0); simp at hc <;> omega

#print axioms geom_br_refl_x_distance_plus_one

theorem geom_br_refl_xy_composition_id : ¬ (∀ p : Int × Int, (-p.1, -p.2) = p) := by intro h; have hc := h ((1:Int), 0); have h1 := congrArg Prod.fst hc; simp at h1 <;> omega

#print axioms geom_br_refl_xy_composition_id

theorem geom_br_refl_diag_conjugate_id : ¬ (∀ p : Int × Int, ((p.1, -p.2).2, (p.1, -p.2).1) = p) := by intro h; have hc := h ((1:Int), 0); have h1 := congrArg Prod.fst hc; simp at h1 <;> omega

#print axioms geom_br_refl_diag_conjugate_id

theorem geom_br_refl_x_midpoint_endpoints_only : ¬ (∀ p q r : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = -p.2 + -q.2)) := by intro h; have hc := h ((0:Int), 0) ((0:Int), 2) ((0:Int), 1) (by omega); omega

#print axioms geom_br_refl_x_midpoint_endpoints_only

theorem geom_br_refl_x_midpoint_midpoint_only : ¬ (∀ p q r : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → (2 * r.1 = p.1 + q.1 ∧ 2 * (-r.2) = p.2 + q.2)) := by intro h; have hc := h ((0:Int), 0) ((0:Int), 2) ((0:Int), 1) (by omega); omega

#print axioms geom_br_refl_x_midpoint_midpoint_only

theorem geom_br_refl_origin_doubles_distance : ¬ (∀ p q : Int × Int, Int.natAbs (-p.1 - -q.1) + Int.natAbs (-p.2 - -q.2) = 2 * (Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2))) := by intro h; have hc := h ((0:Int), 0) ((1:Int), 0); simp at hc <;> omega

#print axioms geom_br_refl_origin_doubles_distance

theorem geom_trans_zero_identity : ∀ p : Int × Int, (p.1 + 0, p.2 + 0) = p := by intro p; ext <;> simp

#print axioms geom_trans_zero_identity

theorem geom_trans_inverse_cancel : ∀ a b : Int, ∀ p : Int × Int, ((p.1 + a) + -a, (p.2 + b) + -b) = p := by intro a b p; ext <;> omega

#print axioms geom_trans_inverse_cancel

theorem geom_trans_commute : ∀ a b c d : Int, ∀ p : Int × Int, ((p.1 + a) + c, (p.2 + b) + d) = ((p.1 + c) + a, (p.2 + d) + b) := by intro a b c d p; ext <;> omega

#print axioms geom_trans_commute

theorem geom_trans_composition_add : ∀ a b c d : Int, ∀ p : Int × Int, ((p.1 + a) + c, (p.2 + b) + d) = (p.1 + (a + c), p.2 + (b + d)) := by intro a b c d p; ext <;> omega

#print axioms geom_trans_composition_add

theorem geom_trans_preserves_distance : ∀ a b : Int, ∀ p q : Int × Int, Int.natAbs (p.1 + a - (q.1 + a)) + Int.natAbs (p.2 + b - (q.2 + b)) = Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) := by intro a b p q; have h1 : p.1 + a - (q.1 + a) = p.1 - q.1 := (by omega); have h2 : p.2 + b - (q.2 + b) = p.2 - q.2 := (by omega); rw [h1, h2]

#print axioms geom_trans_preserves_distance

theorem geom_trans_injective : ∀ a b : Int, ∀ p q : Int × Int, (p.1 + a, p.2 + b) = (q.1 + a, q.2 + b) → p = q := by intro a b p q h; have hx := congrArg Prod.fst h; have hy := congrArg Prod.snd h; simp at hx hy; ext <;> omega

#print axioms geom_trans_injective

theorem geom_trans_preserves_midpoint : ∀ a b : Int, ∀ p q r : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → (2 * (r.1 + a) = p.1 + a + (q.1 + a) ∧ 2 * (r.2 + b) = p.2 + b + (q.2 + b)) := by intro a b p q r h; rcases h with ⟨h1, h2⟩; constructor <;> omega

#print axioms geom_trans_preserves_midpoint

theorem geom_trans_conjugates_diag : ∀ a b : Int, ∀ p : Int × Int, ((p.1 + a, p.2 + b).2, (p.1 + a, p.2 + b).1) = ((p.2, p.1).1 + b, (p.2, p.1).2 + a) := by intro a b p; ext <;> simp

#print axioms geom_trans_conjugates_diag

theorem geom_trans_conjugates_origin_reflection : ∀ a b : Int, ∀ p : Int × Int, (-(p.1 + a), -(p.2 + b)) = (-p.1 + -a, -p.2 + -b) := by intro a b p; ext <;> omega

#print axioms geom_trans_conjugates_origin_reflection

theorem geom_trans_fixed_only_zero : ∀ a b : Int, ∀ p : Int × Int, (p.1 + a, p.2 + b) = p → a = 0 ∧ b = 0 := by intro a b p h; have hx := congrArg Prod.fst h; have hy := congrArg Prod.snd h; simp at hx hy; constructor <;> omega

#print axioms geom_trans_fixed_only_zero

theorem geom_br_trans_nonzero_fixed : ¬ (∃ a b : Int, a ≠ 0 ∧ ∀ p : Int × Int, (p.1 + a, p.2 + b) = p) := by intro h; rcases h with ⟨a, b, ha, hfix⟩; have hx := congrArg Prod.fst (hfix ((0:Int), 0)); simp at hx; exact ha hx

#print axioms geom_br_trans_nonzero_fixed

theorem geom_br_trans_equal_all_shifts : ¬ (∀ a b : Int, ∀ p : Int × Int, (p.1 + a, p.2 + b) = (p.1 + b, p.2 + a)) := by intro h; have hc := h 1 0 ((0:Int), 0); have h2 := congrArg Prod.snd hc; simp at h2 <;> omega

#print axioms geom_br_trans_equal_all_shifts

theorem geom_br_trans_double_restore : ¬ (∀ a b : Int, ∀ p : Int × Int, ((p.1 + a) + a, (p.2 + b) + b) = p) := by intro h; have hc := h 1 0 ((0:Int), 0); have h1 := congrArg Prod.fst hc; simp at h1 <;> omega

#print axioms geom_br_trans_double_restore

theorem geom_br_trans_preserves_vertical_line : ¬ (∀ a b c : Int, ∀ p : Int × Int, p.1 = c → (p.1 + a, p.2 + b).1 = c) := by intro h; have hc := h 1 0 0 ((0:Int), 0) rfl; omega

#print axioms geom_br_trans_preserves_vertical_line

theorem geom_br_trans_midpoint_p_only : ¬ (∀ a b : Int, ∀ p q r : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → (2 * r.1 = (p.1 + a) + q.1 ∧ 2 * r.2 = (p.2 + b) + q.2)) := by intro h; have hc := h 1 0 ((0:Int), 0) ((0:Int), 0) ((0:Int), 0) (by omega); omega

#print axioms geom_br_trans_midpoint_p_only

theorem geom_br_trans_fixed_iff_sum_zero : ¬ (∀ a b : Int, (∃ p : Int × Int, (p.1 + a, p.2 + b) = p) ↔ a + b = 0) := by intro h; have hfix := (h 1 (-1)).mpr (by omega); rcases hfix with ⟨p, hp⟩; have hx := congrArg Prod.fst hp; simp at hx <;> omega

#print axioms geom_br_trans_fixed_iff_sum_zero

theorem geom_br_trans_commutes_x_reflection : ¬ (∀ a b : Int, ∀ p : Int × Int, (p.1 + a, -(p.2 + b)) = (p.1 + a, -p.2 + b)) := by intro h; have hc := h 0 1 ((0:Int), 0); have h2 := congrArg Prod.snd hc; simp at h2 <;> omega

#print axioms geom_br_trans_commutes_x_reflection

theorem geom_br_trans_preserves_box_all : ¬ (∀ a b x0 x1 y0 y1 : Int, ∀ p : Int × Int, (x0 ≤ p.1 ∧ p.1 ≤ x1 ∧ y0 ≤ p.2 ∧ p.2 ≤ y1) → (x0 ≤ p.1 + a ∧ p.1 + a ≤ x1 ∧ y0 ≤ p.2 + b ∧ p.2 + b ≤ y1)) := by intro h; have hc := h 1 0 0 0 0 0 ((0:Int), 0) (by omega); rcases hc with ⟨h1, h2, h3, h4⟩; omega

#print axioms geom_br_trans_preserves_box_all

theorem geom_br_trans_commutes_diag_wrong_order : ¬ (∀ a b : Int, ∀ p : Int × Int, (p.2 + b, p.1 + a) = (p.2 + a, p.1 + b)) := by intro h; have hc := h 1 0 ((1:Int), 0); have h1 := congrArg Prod.fst hc; simp at h1 <;> omega

#print axioms geom_br_trans_commutes_diag_wrong_order

theorem geom_br_trans_preserves_origin_distance : ¬ (∀ a b : Int, ∀ p : Int × Int, Int.natAbs (p.1 + a - 0) + Int.natAbs (p.2 + b - 0) = Int.natAbs (p.1 - 0) + Int.natAbs (p.2 - 0)) := by intro h; have hc := h 1 0 ((0:Int), 0); simp at hc <;> omega

#print axioms geom_br_trans_preserves_origin_distance

theorem geom_midpoint_symmetric : ∀ p q r : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → (2 * r.1 = q.1 + p.1 ∧ 2 * r.2 = q.2 + p.2) := by intro p q r h; rcases h with ⟨h1, h2⟩; constructor <;> omega

#print axioms geom_midpoint_symmetric

theorem geom_midpoint_self : ∀ p : Int × Int, (2 * p.1 = p.1 + p.1 ∧ 2 * p.2 = p.2 + p.2) := by intro p; constructor <;> omega

#print axioms geom_midpoint_self

theorem geom_midpoint_unique : ∀ p q r s : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → (2 * s.1 = p.1 + q.1 ∧ 2 * s.2 = p.2 + q.2) → r = s := by intro p q r s hr hs; rcases hr with ⟨hr1, hr2⟩; rcases hs with ⟨hs1, hs2⟩; ext <;> omega

#print axioms geom_midpoint_unique

theorem geom_midpoint_double_sum_dvd : ∀ p q r : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → (2 ∣ p.1 + q.1 ∧ 2 ∣ p.2 + q.2) := by intro p q r h; rcases h with ⟨h1, h2⟩; constructor <;> omega

#print axioms geom_midpoint_double_sum_dvd

theorem geom_midpoint_exists_iff_even : ∀ p q : Int × Int, (∃ r : Int × Int, 2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) ↔ (2 ∣ p.1 + q.1 ∧ 2 ∣ p.2 + q.2) := by
  intro p q
  constructor
  · intro h
    rcases h with ⟨r, hr1, hr2⟩
    exact ⟨⟨r.1, by omega⟩, ⟨r.2, by omega⟩⟩
  · intro h
    rcases h with ⟨⟨u, hu⟩, ⟨v, hv⟩⟩
    refine ⟨(u, v), ?_⟩
    constructor <;> omega

#print axioms geom_midpoint_exists_iff_even

theorem geom_midpoint_origin_reflection : ∀ p q r : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → (2 * (-r.1) = -p.1 + -q.1 ∧ 2 * (-r.2) = -p.2 + -q.2) := by intro p q r h; rcases h with ⟨h1, h2⟩; constructor <;> omega

#print axioms geom_midpoint_origin_reflection

theorem geom_midpoint_coordinate_order : ∀ p q r : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → p.1 ≤ q.1 → p.1 ≤ r.1 ∧ r.1 ≤ q.1 := by intro p q r h hle; rcases h with ⟨h1, h2⟩; constructor <;> omega

#print axioms geom_midpoint_coordinate_order

theorem geom_midpoint_equidistant : ∀ p q r : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → Int.natAbs (p.1 - r.1) + Int.natAbs (p.2 - r.2) = Int.natAbs (q.1 - r.1) + Int.natAbs (q.2 - r.2) := by
  intro p q r h
  rcases h with ⟨h1, h2⟩
  have e1 : p.1 - r.1 = -(q.1 - r.1) := by omega
  have e2 : p.2 - r.2 = -(q.2 - r.2) := by omega
  rw [e1, e2, Int.natAbs_neg, Int.natAbs_neg]

#print axioms geom_midpoint_equidistant

theorem geom_midpoint_doubles_distance : ∀ p q r : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) = 2 * (Int.natAbs (p.1 - r.1) + Int.natAbs (p.2 - r.2)) := by
  intro p q r h
  rcases h with ⟨h1, h2⟩
  have e1 : p.1 - q.1 = 2 * (p.1 - r.1) := by omega
  have e2 : p.2 - q.2 = 2 * (p.2 - r.2) := by omega
  rw [e1, e2, Int.natAbs_mul, Int.natAbs_mul]
  have hn : Int.natAbs (2 : Int) = 2 := by decide
  rw [hn, Nat.mul_add]

#print axioms geom_midpoint_doubles_distance

theorem geom_midpoint_origin_pair : ∀ p : Int × Int, (2 * 0 = p.1 + -p.1 ∧ 2 * 0 = p.2 + -p.2) := by intro p; constructor <;> omega

#print axioms geom_midpoint_origin_pair

theorem geom_br_midpoint_exists_all : ¬ (∀ p q : Int × Int, ∃ r : Int × Int, 2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) := by intro h; rcases h ((0:Int), 0) ((1:Int), 0) with ⟨r, hr1, hr2⟩; omega

#print axioms geom_br_midpoint_exists_all

theorem geom_br_midpoint_unique_x_only : ¬ (∀ p q r s : Int × Int, 2 * r.1 = p.1 + q.1 → 2 * s.1 = p.1 + q.1 → r = s) := by intro h; have hc := h ((0:Int), 0) ((0:Int), 0) ((0:Int), 0) ((0:Int), 1) (by omega) (by omega); have h2 := congrArg Prod.snd hc; simp at h2 <;> omega

#print axioms geom_br_midpoint_unique_x_only

theorem geom_br_midpoint_reflection_wrong_sign : ¬ (∀ p q r : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → (2 * r.1 = -(p.1 + q.1) ∧ 2 * r.2 = -(p.2 + q.2))) := by intro h; have hc := h ((2:Int), 0) ((2:Int), 0) ((2:Int), 0) (by omega); omega

#print axioms geom_br_midpoint_reflection_wrong_sign

theorem geom_br_midpoint_endpoints_equal : ¬ (∀ p q r : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → p = q) := by intro h; have hc := h ((0:Int), 0) ((2:Int), 0) ((1:Int), 0) (by omega); have h1 := congrArg Prod.fst hc; simp at h1 <;> omega

#print axioms geom_br_midpoint_endpoints_equal

theorem geom_br_midpoint_equidistant_reverse : ¬ (∀ p q r : Int × Int, Int.natAbs (p.1 - r.1) + Int.natAbs (p.2 - r.2) = Int.natAbs (q.1 - r.1) + Int.natAbs (q.2 - r.2) → (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2)) := by intro h; have hc := h ((0:Int), 0) ((2:Int), 0) ((1:Int), 1) (by omega); omega

#print axioms geom_br_midpoint_equidistant_reverse

theorem geom_br_midpoint_all_sums_even : ¬ (∀ p q : Int × Int, 2 ∣ p.1 + q.1 ∧ 2 ∣ p.2 + q.2) := by intro h; have hc := h ((0:Int), 0) ((1:Int), 0); rcases hc.1 with ⟨k, hk⟩; omega

#print axioms geom_br_midpoint_all_sums_even

theorem geom_br_midpoint_is_endpoint : ¬ (∀ p q r : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → r = p ∨ r = q) := by
  intro h
  have hc := h ((0:Int), 0) ((2:Int), 0) ((1:Int), 0) (by omega)
  rcases hc with h1 | h1
  · have hx := congrArg Prod.fst h1; simp at hx <;> omega
  · have hx := congrArg Prod.fst h1; simp at hx <;> omega

#print axioms geom_br_midpoint_is_endpoint

theorem geom_br_midpoint_scaling_both : ¬ (∀ p q r : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → (2 * r.1 = (2 * p.1) + (2 * q.1) ∧ 2 * r.2 = (2 * p.2) + (2 * q.2))) := by intro h; have hc := h ((0:Int), 0) ((2:Int), 0) ((1:Int), 0) (by omega); omega

#print axioms geom_br_midpoint_scaling_both

theorem geom_br_midpoint_translate_endpoints_only : ¬ (∀ a b : Int, ∀ p q r : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → (2 * r.1 = (p.1 + a) + (q.1 + a) ∧ 2 * r.2 = (p.2 + b) + (q.2 + b))) := by intro h; have hc := h 1 0 ((0:Int), 0) ((0:Int), 0) ((0:Int), 0) (by omega); omega

#print axioms geom_br_midpoint_translate_endpoints_only

theorem geom_br_midpoint_chain_wrong : ¬ (∀ p q r s : Int × Int, (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → (2 * s.1 = q.1 + r.1 ∧ 2 * s.2 = q.2 + r.2) → (2 * s.1 = p.1 + q.1 ∧ 2 * s.2 = p.2 + q.2)) := by intro h; have hc := h ((0:Int), 0) ((4:Int), 0) ((2:Int), 0) ((3:Int), 0) (by omega) (by omega); omega

#print axioms geom_br_midpoint_chain_wrong

theorem geom_dist_symmetric : ∀ p q : Int × Int, Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) = Int.natAbs (q.1 - p.1) + Int.natAbs (q.2 - p.2) := by
  intro p q
  have e1 : p.1 - q.1 = -(q.1 - p.1) := by omega
  have e2 : p.2 - q.2 = -(q.2 - p.2) := by omega
  rw [e1, e2, Int.natAbs_neg, Int.natAbs_neg]

#print axioms geom_dist_symmetric

theorem geom_dist_eq_zero_iff : ∀ p q : Int × Int, Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) = 0 ↔ p = q := by
  intro p q
  constructor
  · intro h
    have hx : Int.natAbs (p.1 - q.1) = 0 := by omega
    have hy : Int.natAbs (p.2 - q.2) = 0 := by omega
    have hx' : p.1 - q.1 = 0 := Int.natAbs_eq_zero.mp hx
    have hy' : p.2 - q.2 = 0 := Int.natAbs_eq_zero.mp hy
    ext <;> omega
  · intro hp
    rw [hp]
    simp

#print axioms geom_dist_eq_zero_iff

theorem geom_dist_triangle : ∀ p q r : Int × Int, Int.natAbs (p.1 - r.1) + Int.natAbs (p.2 - r.2) ≤ (Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2)) + (Int.natAbs (q.1 - r.1) + Int.natAbs (q.2 - r.2)) := by
  intro p q r
  have h1 := Int.natAbs_add_le (p.1 - q.1) (q.1 - r.1)
  have h2 := Int.natAbs_add_le (p.2 - q.2) (q.2 - r.2)
  have e1 : p.1 - q.1 + (q.1 - r.1) = p.1 - r.1 := by omega
  have e2 : p.2 - q.2 + (q.2 - r.2) = p.2 - r.2 := by omega
  rw [e1] at h1
  rw [e2] at h2
  omega

#print axioms geom_dist_triangle

theorem geom_dist_scaling : ∀ k : Int, ∀ p q : Int × Int, Int.natAbs (k * (p.1 - q.1)) + Int.natAbs (k * (p.2 - q.2)) = Int.natAbs k * (Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2)) := by intro k p q; rw [Int.natAbs_mul, Int.natAbs_mul, Nat.mul_add]

#print axioms geom_dist_scaling

theorem geom_dist_coordinate_lower_bound : ∀ p q : Int × Int, Int.natAbs (p.1 - q.1) ≤ Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) ∧ Int.natAbs (p.2 - q.2) ≤ Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) := by
  intro p q
  constructor
  · exact Nat.le_add_right _ _
  · exact Nat.le_add_left _ _

#print axioms geom_dist_coordinate_lower_bound

theorem geom_dist_same_x : ∀ p q : Int × Int, p.1 = q.1 → Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) = Int.natAbs (p.2 - q.2) := by intro p q h; rw [h]; simp

#print axioms geom_dist_same_x

theorem geom_dist_same_y : ∀ p q : Int × Int, p.2 = q.2 → Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) = Int.natAbs (p.1 - q.1) := by intro p q h; rw [h]; simp

#print axioms geom_dist_same_y

theorem geom_dist_nonzero_positive : ∀ p q : Int × Int, p ≠ q → 0 < Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) := by
  intro p q hne
  have h0 : Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) ≠ 0 := by
    intro hz
    apply hne
    have hx : Int.natAbs (p.1 - q.1) = 0 := by omega
    have hy : Int.natAbs (p.2 - q.2) = 0 := by omega
    have hx' : p.1 - q.1 = 0 := Int.natAbs_eq_zero.mp hx
    have hy' : p.2 - q.2 = 0 := Int.natAbs_eq_zero.mp hy
    ext <;> omega
  exact Nat.pos_of_ne_zero h0

#print axioms geom_dist_nonzero_positive

theorem geom_dist_quarter_turn : ∀ p q : Int × Int, Int.natAbs (-p.2 - -q.2) + Int.natAbs (p.1 - q.1) = Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) := by
  intro p q
  have h1 : -p.2 - -q.2 = -(p.2 - q.2) := by omega
  rw [h1, Int.natAbs_neg]
  omega

#print axioms geom_dist_quarter_turn

theorem geom_dist_componentwise_triangle : ∀ p q r : Int × Int, (Int.natAbs (p.1 - r.1) ≤ Int.natAbs (p.1 - q.1) + Int.natAbs (q.1 - r.1) ∧ Int.natAbs (p.2 - r.2) ≤ Int.natAbs (p.2 - q.2) + Int.natAbs (q.2 - r.2)) := by
  intro p q r
  have h1 := Int.natAbs_add_le (p.1 - q.1) (q.1 - r.1)
  have h2 := Int.natAbs_add_le (p.2 - q.2) (q.2 - r.2)
  have e1 : p.1 - q.1 + (q.1 - r.1) = p.1 - r.1 := by omega
  have e2 : p.2 - q.2 + (q.2 - r.2) = p.2 - r.2 := by omega
  rw [e1] at h1
  rw [e2] at h2
  exact ⟨h1, h2⟩

#print axioms geom_dist_componentwise_triangle

theorem geom_br_dist_symmetric_plus_one : ¬ (∀ p q : Int × Int, Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) = Int.natAbs (q.1 - p.1) + Int.natAbs (q.2 - p.2) + 1) := by intro h; have hc := h ((0:Int), 0) ((0:Int), 0); simp at hc <;> omega

#print axioms geom_br_dist_symmetric_plus_one

theorem geom_br_dist_x_eq_zero : ¬ (∀ p q : Int × Int, p.1 = q.1 → Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) = 0) := by intro h; have hc := h ((0:Int), 0) ((0:Int), 1) (by omega); simp at hc <;> omega

#print axioms geom_br_dist_x_eq_zero

theorem geom_br_dist_triangle_reversed : ¬ (∀ p q r : Int × Int, (Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2)) + (Int.natAbs (q.1 - r.1) + Int.natAbs (q.2 - r.2)) ≤ Int.natAbs (p.1 - r.1) + Int.natAbs (p.2 - r.2)) := by intro h; have hc := h ((0:Int), 0) ((1:Int), 0) ((0:Int), 0); simp at hc <;> omega

#print axioms geom_br_dist_triangle_reversed

theorem geom_br_dist_translation_adds_shift : ¬ (∀ a b : Int, ∀ p q : Int × Int, Int.natAbs (p.1 + a - (q.1 + a)) + Int.natAbs (p.2 + b - (q.2 + b)) = Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) + Int.natAbs a + Int.natAbs b) := by intro h; have hc := h 1 0 ((0:Int), 0) ((0:Int), 0); simp at hc <;> omega

#print axioms geom_br_dist_translation_adds_shift

theorem geom_br_dist_scaling_wrong : ¬ (∀ k : Int, ∀ p q : Int × Int, Int.natAbs (k * p.1 - k * q.1) + Int.natAbs (k * p.2 - k * q.2) = (Int.natAbs k + 1) * (Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2))) := by intro h; have hc := h 0 ((0:Int), 0) ((1:Int), 0); simp at hc <;> omega

#print axioms geom_br_dist_scaling_wrong

theorem geom_br_dist_one_sided_reflection : ¬ (∀ p q : Int × Int, Int.natAbs (p.1 - q.1) + Int.natAbs (-p.2 - q.2) = Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2)) := by intro h; have hc := h ((0:Int), 1) ((0:Int), 2); simp at hc <;> omega

#print axioms geom_br_dist_one_sided_reflection

theorem geom_br_dist_triangle_equality : ¬ (∀ p q r : Int × Int, (Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2)) + (Int.natAbs (q.1 - r.1) + Int.natAbs (q.2 - r.2)) = Int.natAbs (p.1 - r.1) + Int.natAbs (p.2 - r.2)) := by intro h; have hc := h ((0:Int), 0) ((1:Int), 1) ((0:Int), 0); simp at hc <;> omega

#print axioms geom_br_dist_triangle_equality

theorem geom_br_dist_ball_one_collapse : ¬ (∀ p q : Int × Int, Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) ≤ 1 → p = q) := by intro h; have hc := h ((0:Int), 0) ((1:Int), 0) (by omega); have h1 := congrArg Prod.fst hc; simp at h1 <;> omega

#print axioms geom_br_dist_ball_one_collapse

theorem geom_br_dist_equals_coord_sum_diff : ¬ (∀ p q : Int × Int, Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) = Int.natAbs ((p.1 + p.2) - (q.1 + q.2))) := by intro h; have hc := h ((1:Int), 0) ((0:Int), 1); simp at hc <;> omega

#print axioms geom_br_dist_equals_coord_sum_diff

theorem geom_br_dist_same_y_abs_dy : ¬ (∀ p q : Int × Int, p.2 = q.2 → Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) = Int.natAbs (p.2 - q.2)) := by intro h; have hc := h ((0:Int), 0) ((1:Int), 0) rfl; simp at hc <;> omega

#print axioms geom_br_dist_same_y_abs_dy

theorem geom_box_corner_member : ∀ x0 x1 y0 y1 : Int, x0 ≤ x1 → y0 ≤ y1 → (x0 ≤ x0 ∧ x0 ≤ x1 ∧ y0 ≤ y0 ∧ y0 ≤ y1) := by intro x0 x1 y0 y1 hx hy; omega

#print axioms geom_box_corner_member

theorem geom_box_midpoint_closed : ∀ x0 x1 y0 y1 : Int, ∀ p q r : Int × Int, (x0 ≤ p.1 ∧ p.1 ≤ x1 ∧ y0 ≤ p.2 ∧ p.2 ≤ y1) → (x0 ≤ q.1 ∧ q.1 ≤ x1 ∧ y0 ≤ q.2 ∧ q.2 ≤ y1) → (2 * r.1 = p.1 + q.1 ∧ 2 * r.2 = p.2 + q.2) → (x0 ≤ r.1 ∧ r.1 ≤ x1 ∧ y0 ≤ r.2 ∧ r.2 ≤ y1) := by
  intro x0 x1 y0 y1 p q r hp hq hm
  rcases hp with ⟨hp1, hp2, hp3, hp4⟩
  rcases hq with ⟨hq1, hq2, hq3, hq4⟩
  rcases hm with ⟨hm1, hm2⟩
  omega

#print axioms geom_box_midpoint_closed

theorem geom_box_translate_membership_iff : ∀ a b x0 x1 y0 y1 : Int, ∀ p : Int × Int, (x0 ≤ p.1 ∧ p.1 ≤ x1 ∧ y0 ≤ p.2 ∧ p.2 ≤ y1) ↔ (x0 + a ≤ p.1 + a ∧ p.1 + a ≤ x1 + a ∧ y0 + b ≤ p.2 + b ∧ p.2 + b ≤ y1 + b) := by
  intro a b x0 x1 y0 y1 p
  constructor
  · intro h; rcases h with ⟨h1, h2, h3, h4⟩; omega
  · intro h; rcases h with ⟨h1, h2, h3, h4⟩; omega

#print axioms geom_box_translate_membership_iff

theorem geom_box_swap_axes_membership : ∀ x0 x1 y0 y1 : Int, ∀ p : Int × Int, (x0 ≤ p.1 ∧ p.1 ≤ x1 ∧ y0 ≤ p.2 ∧ p.2 ≤ y1) ↔ (y0 ≤ p.2 ∧ p.2 ≤ y1 ∧ x0 ≤ p.1 ∧ p.1 ≤ x1) := by
  intro x0 x1 y0 y1 p
  constructor
  · intro h; rcases h with ⟨h1, h2, h3, h4⟩; omega
  · intro h; rcases h with ⟨h1, h2, h3, h4⟩; omega

#print axioms geom_box_swap_axes_membership

theorem geom_box_origin_reflection_symmetric : ∀ a b : Int, ∀ p : Int × Int, (-a ≤ p.1 ∧ p.1 ≤ a ∧ -b ≤ p.2 ∧ p.2 ≤ b) → (-a ≤ -p.1 ∧ -p.1 ≤ a ∧ -b ≤ -p.2 ∧ -p.2 ≤ b) := by
  intro a b p h
  rcases h with ⟨h1, h2, h3, h4⟩
  omega

#print axioms geom_box_origin_reflection_symmetric

theorem geom_box_distance_le_width_height : ∀ x0 x1 y0 y1 : Int, ∀ p q : Int × Int, (x0 ≤ p.1 ∧ p.1 ≤ x1 ∧ y0 ≤ p.2 ∧ p.2 ≤ y1) → (x0 ≤ q.1 ∧ q.1 ≤ x1 ∧ y0 ≤ q.2 ∧ q.2 ≤ y1) → ((Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) : Nat) : Int) ≤ (x1 - x0) + (y1 - y0) := by
  intro x0 x1 y0 y1 p q hp hq
  rcases hp with ⟨hp1, hp2, hp3, hp4⟩
  rcases hq with ⟨hq1, hq2, hq3, hq4⟩
  omega

#print axioms geom_box_distance_le_width_height

theorem geom_box_corner_distance_equals_span : ∀ x0 x1 y0 y1 : Int, x0 ≤ x1 → y0 ≤ y1 → ((Int.natAbs (x0 - x1) + Int.natAbs (y0 - y1) : Nat) : Int) = (x1 - x0) + (y1 - y0) := by intro x0 x1 y0 y1 hx hy; omega

#print axioms geom_box_corner_distance_equals_span

theorem geom_box_intersection_member : ∀ x0 x1 y0 y1 u0 u1 v0 v1 : Int, ∀ p : Int × Int, (x0 ≤ p.1 ∧ p.1 ≤ x1 ∧ y0 ≤ p.2 ∧ p.2 ≤ y1) → (u0 ≤ p.1 ∧ p.1 ≤ u1 ∧ v0 ≤ p.2 ∧ p.2 ≤ v1) → (max x0 u0 ≤ p.1 ∧ p.1 ≤ min x1 u1 ∧ max y0 v0 ≤ p.2 ∧ p.2 ≤ min y1 v1) := by
  intro x0 x1 y0 y1 u0 u1 v0 v1 p hp hq
  rcases hp with ⟨hp1, hp2, hp3, hp4⟩
  rcases hq with ⟨hq1, hq2, hq3, hq4⟩
  omega

#print axioms geom_box_intersection_member

theorem geom_box_horizontal_segment_closed : ∀ x0 x1 y0 y1 : Int, ∀ p q r : Int × Int, (x0 ≤ p.1 ∧ p.1 ≤ x1 ∧ y0 ≤ p.2 ∧ p.2 ≤ y1) → (x0 ≤ q.1 ∧ q.1 ≤ x1 ∧ y0 ≤ q.2 ∧ q.2 ≤ y1) → p.2 = q.2 → p.1 ≤ r.1 → r.1 ≤ q.1 → r.2 = p.2 → (x0 ≤ r.1 ∧ r.1 ≤ x1 ∧ y0 ≤ r.2 ∧ r.2 ≤ y1) := by
  intro x0 x1 y0 y1 p q r hp hq hsame hpr hrq hr2
  rcases hp with ⟨hp1, hp2, hp3, hp4⟩
  rcases hq with ⟨hq1, hq2, hq3, hq4⟩
  omega

#print axioms geom_box_horizontal_segment_closed

theorem geom_box_strict_interior_east_neighbor : ∀ x0 x1 y0 y1 : Int, ∀ p : Int × Int, (x0 < p.1 ∧ p.1 < x1 ∧ y0 < p.2 ∧ p.2 < y1) → (x0 ≤ p.1 + 1 ∧ p.1 + 1 ≤ x1 ∧ y0 ≤ p.2 ∧ p.2 ≤ y1) := by
  intro x0 x1 y0 y1 p h
  rcases h with ⟨h1, h2, h3, h4⟩
  omega

#print axioms geom_box_strict_interior_east_neighbor

theorem geom_br_box_midpoint_missing_y : ¬ (∀ x0 x1 y0 y1 : Int, ∀ p q r : Int × Int, (x0 ≤ p.1 ∧ p.1 ≤ x1 ∧ y0 ≤ p.2 ∧ p.2 ≤ y1) → (x0 ≤ q.1 ∧ q.1 ≤ x1 ∧ y0 ≤ q.2 ∧ q.2 ≤ y1) → 2 * r.1 = p.1 + q.1 → (x0 ≤ r.1 ∧ r.1 ≤ x1 ∧ y0 ≤ r.2 ∧ r.2 ≤ y1)) := by
  intro h
  have hc := h 0 2 0 2 ((0:Int), 0) ((2:Int), 2) ((1:Int), 5) (by omega) (by omega) (by omega)
  rcases hc with ⟨hc1, hc2, hc3, hc4⟩
  omega

#print axioms geom_br_box_midpoint_missing_y

theorem geom_br_box_contains_everything : ¬ (∀ x0 x1 y0 y1 : Int, ∀ p q : Int × Int, (x0 ≤ p.1 ∧ p.1 ≤ x1 ∧ y0 ≤ p.2 ∧ p.2 ≤ y1) → (x0 ≤ q.1 ∧ q.1 ≤ x1 ∧ y0 ≤ q.2 ∧ q.2 ≤ y1)) := by
  intro h
  have hc := h 0 0 0 0 ((0:Int), 0) ((1:Int), 0) (by omega)
  rcases hc with ⟨hc1, hc2, hc3, hc4⟩
  omega

#print axioms geom_br_box_contains_everything

theorem geom_br_box_diameter_always_span : ¬ (∀ x0 x1 y0 y1 : Int, ∀ p q : Int × Int, (x0 ≤ p.1 ∧ p.1 ≤ x1 ∧ y0 ≤ p.2 ∧ p.2 ≤ y1) → (x0 ≤ q.1 ∧ q.1 ≤ x1 ∧ y0 ≤ q.2 ∧ q.2 ≤ y1) → ((Int.natAbs (p.1 - q.1) + Int.natAbs (p.2 - q.2) : Nat) : Int) = (x1 - x0) + (y1 - y0)) := by
  intro h
  have hc := h 0 1 0 1 ((0:Int), 0) ((0:Int), 0) (by omega) (by omega)
  simp at hc <;> omega

#print axioms geom_br_box_diameter_always_span

theorem geom_br_box_origin_reflection_all : ¬ (∀ x0 x1 y0 y1 : Int, ∀ p : Int × Int, (x0 ≤ p.1 ∧ p.1 ≤ x1 ∧ y0 ≤ p.2 ∧ p.2 ≤ y1) → (x0 ≤ -p.1 ∧ -p.1 ≤ x1 ∧ y0 ≤ -p.2 ∧ -p.2 ≤ y1)) := by
  intro h
  have hc := h 0 1 0 1 ((1:Int), 1) (by omega)
  rcases hc with ⟨hc1, hc2, hc3, hc4⟩
  omega

#print axioms geom_br_box_origin_reflection_all

theorem geom_br_box_overlap_same_lower_left : ¬ (∀ x0 x1 y0 y1 u0 u1 v0 v1 : Int, ∀ p : Int × Int, (x0 ≤ p.1 ∧ p.1 ≤ x1 ∧ y0 ≤ p.2 ∧ p.2 ≤ y1) → (u0 ≤ p.1 ∧ p.1 ≤ u1 ∧ v0 ≤ p.2 ∧ p.2 ≤ v1) → x0 = u0 ∧ y0 = v0) := by
  intro h
  have hc := h 0 2 0 2 1 3 0 2 ((1:Int), 0) (by omega) (by omega)
  rcases hc with ⟨hc1, hc2⟩
  omega

#print axioms geom_br_box_overlap_same_lower_left

theorem geom_br_box_upper_right_closure : ¬ (∀ x0 x1 y0 y1 : Int, ∀ p q : Int × Int, (x0 ≤ p.1 ∧ p.1 ≤ x1 ∧ y0 ≤ p.2 ∧ p.2 ≤ y1) → p.1 ≤ q.1 → p.2 ≤ q.2 → (x0 ≤ q.1 ∧ q.1 ≤ x1 ∧ y0 ≤ q.2 ∧ q.2 ≤ y1)) := by
  intro h
  have hc := h 0 1 0 1 ((0:Int), 0) ((2:Int), 2) (by omega) (by omega) (by omega)
  rcases hc with ⟨hc1, hc2, hc3, hc4⟩
  omega

#print axioms geom_br_box_upper_right_closure

theorem geom_br_box_distance_to_origin_bound_width : ¬ (∀ w z : Int, ∀ p : Int × Int, (0 ≤ p.1 ∧ p.1 ≤ w ∧ 0 ≤ p.2 ∧ p.2 ≤ z) → ((Int.natAbs p.1 + Int.natAbs p.2 : Nat) : Int) ≤ w) := by
  intro h
  have hc := h 0 1 ((0:Int), 1) (by omega)
  simp at hc <;> omega

#print axioms geom_br_box_distance_to_origin_bound_width

theorem geom_br_box_shift_without_margin : ¬ (∀ x0 x1 y0 y1 : Int, ∀ p : Int × Int, (x0 ≤ p.1 ∧ p.1 ≤ x1 ∧ y0 ≤ p.2 ∧ p.2 ≤ y1) → (x0 ≤ p.1 + 1 ∧ p.1 + 1 ≤ x1 ∧ y0 ≤ p.2 + 1 ∧ p.2 + 1 ≤ y1)) := by
  intro h
  have hc := h 0 1 0 1 ((1:Int), 1) (by omega)
  rcases hc with ⟨hc1, hc2, hc3, hc4⟩
  omega

#print axioms geom_br_box_shift_without_margin

theorem geom_br_box_boundary_strict_interior : ¬ (∀ x0 x1 y0 y1 : Int, ∀ p : Int × Int, (x0 ≤ p.1 ∧ p.1 ≤ x1 ∧ y0 ≤ p.2 ∧ p.2 ≤ y1) → (x0 < p.1 ∧ p.1 < x1 ∧ y0 < p.2 ∧ p.2 < y1)) := by
  intro h
  have hc := h 0 1 0 1 ((0:Int), 0) (by omega)
  rcases hc with ⟨hc1, hc2, hc3, hc4⟩
  omega

#print axioms geom_br_box_boundary_strict_interior

theorem geom_br_box_same_dimensions_overlap : ¬ (∀ x0 x1 y0 y1 u0 u1 v0 v1 : Int, x1 - x0 = u1 - u0 → y1 - y0 = v1 - v0 → (∃ p : Int × Int, (x0 ≤ p.1 ∧ p.1 ≤ x1 ∧ y0 ≤ p.2 ∧ p.2 ≤ y1) ∧ (u0 ≤ p.1 ∧ p.1 ≤ u1 ∧ v0 ≤ p.2 ∧ p.2 ≤ v1))) := by
  intro h
  have hc := h 0 1 0 1 5 6 5 6 (by omega) (by omega)
  rcases hc with ⟨p, hp, hq⟩
  rcases hp with ⟨hp1, hp2, hp3, hp4⟩
  rcases hq with ⟨hq1, hq2, hq3, hq4⟩
  omega

#print axioms geom_br_box_same_dimensions_overlap
