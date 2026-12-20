theorem poly_square_sum_nat : ∀ a b : Nat, (a + b) * (a + b) = a*a + 2*a*b + b*b := by grind
#print axioms poly_square_sum_nat

theorem poly_trinomial_square_nat : ∀ a b c : Nat, (a + b + c) * (a + b + c) = a*a + b*b + c*c + 2*a*b + 2*a*c + 2*b*c := by grind
#print axioms poly_trinomial_square_nat

theorem poly_cube_sum_nat : ∀ a b : Nat, (a + b) * (a + b) * (a + b) = a*a*a + 3*a*a*b + 3*a*b*b + b*b*b := by grind
#print axioms poly_cube_sum_nat

theorem poly_symmetric_cubic_nat : ∀ a b c : Nat, (a + b) * (b + c) * (c + a) + a*b*c = (a + b + c) * (a*b + b*c + c*a) := by grind
#print axioms poly_symmetric_cubic_nat

theorem poly_difference_squares_nat : ∀ a b : Nat, (a + b) * (a - b) = a*a - b*b := by
  intro a b
  by_cases h : b ≤ a
  · rcases Nat.exists_eq_add_of_le h with ⟨d, rfl⟩
    have h1 : (b + d) * (b + d) = b*b + (b + b + d) * d := by grind
    have hsub : b + d - b = d := by omega
    rw [hsub]
    rw [h1, Nat.add_sub_cancel_left]
    have h3 : b + d + b = b + b + d := by omega
    rw [h3]
  · have hab : a ≤ b := by omega
    have hsub : a - b = 0 := Nat.sub_eq_zero_of_le hab
    have hle : a*a ≤ b*b := Nat.mul_le_mul hab hab
    rw [hsub]
    have hr : a*a - b*b = 0 := Nat.sub_eq_zero_of_le hle
    rw [hr]
    simp
#print axioms poly_difference_squares_nat

theorem poly_square_difference_bound_nat : ∀ a b : Nat, b ≤ a → (a - b) * (a - b) + 4*a*b = (a + b) * (a + b) := by
  intro a b h
  rcases Nat.exists_eq_add_of_le h with ⟨d, rfl⟩
  have hsub : b + d - b = d := by omega
  rw [hsub]
  grind
#print axioms poly_square_difference_bound_nat

theorem poly_product_squares_nat : ∀ a b : Nat, (a*b) * (a*b) = (a*a) * (b*b) := by intro a b; ac_rfl
#print axioms poly_product_squares_nat

theorem poly_square_sum_le_nat : ∀ a b : Nat, a*a + b*b ≤ (a + b) * (a + b) := by intro a b; grind
#print axioms poly_square_sum_le_nat

theorem poly_difference_squares_int : ∀ a b : Int, (a - b) * (a + b) = a*a - b*b := by grind
#print axioms poly_difference_squares_int

theorem poly_square_difference_int : ∀ a b : Int, (a - b) * (a - b) = a*a - 2*a*b + b*b := by grind
#print axioms poly_square_difference_int

theorem poly_sum_cubes_factor_int : ∀ a b : Int, (a + b) * (a*a - a*b + b*b) = a*a*a + b*b*b := by grind
#print axioms poly_sum_cubes_factor_int

theorem poly_diff_cubes_factor_int : ∀ a b : Int, (a - b) * (a*a + a*b + b*b) = a*a*a - b*b*b := by grind
#print axioms poly_diff_cubes_factor_int

theorem poly_fourth_difference_int : ∀ a b : Int, (a - b) * (a + b) * (a*a + b*b) = a*a*a*a - b*b*b*b := by grind
#print axioms poly_fourth_difference_int

theorem poly_cube_plus_one_factor_int : ∀ x : Int, (x + 1) * (x*x - x + 1) = x*x*x + 1 := by grind
#print axioms poly_cube_plus_one_factor_int

theorem poly_cube_minus_one_factor_int : ∀ x : Int, (x - 1) * (x*x + x + 1) = x*x*x - 1 := by grind
#print axioms poly_cube_minus_one_factor_int

theorem poly_parallelogram_int : ∀ a b : Int, (a + b) * (a + b) + (a - b) * (a - b) = 2*a*a + 2*b*b := by grind
#print axioms poly_parallelogram_int

theorem poly_square_difference_expansion_int : ∀ a b : Int, (a + b) * (a + b) - (a - b) * (a - b) = 4*a*b := by grind
#print axioms poly_square_difference_expansion_int

theorem poly_sophie_germain_int : ∀ a b : Int, a*a*a*a + 4*b*b*b*b = (a*a - 2*a*b + 2*b*b) * (a*a + 2*a*b + 2*b*b) := by grind
#print axioms poly_sophie_germain_int

theorem poly_cubic_three_terms_int : ∀ a b c : Int, (a + b + c) * (a*a + b*b + c*c - a*b - b*c - c*a) = a*a*a + b*b*b + c*c*c - 3*a*b*c := by grind
#print axioms poly_cubic_three_terms_int

theorem poly_brahmagupta_int : ∀ a b c d : Int, (a*a + b*b) * (c*c + d*d) = (a*c - b*d) * (a*c - b*d) + (a*d + b*c) * (a*d + b*c) := by grind
#print axioms poly_brahmagupta_int

theorem poly_mul_add_distrib_nat : ∀ a b c : Nat, a * (b + c) = a*b + a*c := by intro a b c; exact Nat.mul_add a b c
#print axioms poly_mul_add_distrib_nat

theorem poly_mul_sub_distrib_int : ∀ a b c : Int, a * (b - c) = a*b - a*c := by intro a b c; exact Int.mul_sub a b c
#print axioms poly_mul_sub_distrib_int

theorem poly_mul_left_cancel_nat : ∀ a b c : Nat, a ≠ 0 → a * b = a * c → b = c := by intro a b c ha h; exact Nat.mul_left_cancel (Nat.pos_of_ne_zero ha) h
#print axioms poly_mul_left_cancel_nat

theorem poly_mul_left_cancel_int : ∀ a b c : Int, a ≠ 0 → a * b = a * c → b = c := by
  intro a b c ha h
  have hz : a * (b - c) = 0 := by grind
  rcases Int.mul_eq_zero.mp hz with h0 | hsub
  · exact absurd h0 ha
  · omega
#print axioms poly_mul_left_cancel_int

theorem poly_mul_eq_disjunction_nat : ∀ a b c : Nat, a * b = a * c → a = 0 ∨ b = c := by
  intro a b c h
  by_cases ha : a = 0
  · exact Or.inl ha
  · exact Or.inr (Nat.mul_left_cancel (Nat.pos_of_ne_zero ha) h)
#print axioms poly_mul_eq_disjunction_nat

theorem poly_zero_product_nat : ∀ a b : Nat, a * b = 0 → a = 0 ∨ b = 0 := by intro a b h; exact Nat.mul_eq_zero.mp h
#print axioms poly_zero_product_nat

theorem poly_zero_product_int : ∀ a b : Int, a * b = 0 → a = 0 ∨ b = 0 := by intro a b h; exact Int.mul_eq_zero.mp h
#print axioms poly_zero_product_int

theorem poly_square_eq_square_int : ∀ a b : Int, a*a = b*b → a = b ∨ a = -b := by
  intro a b h
  have hz : (a - b) * (a + b) = 0 := by grind
  rcases Int.mul_eq_zero.mp hz with hsub | hsum
  · exact Or.inl (by omega)
  · exact Or.inr (by omega)
#print axioms poly_square_eq_square_int

theorem poly_idempotent_int : ∀ a : Int, a*a = a → a = 0 ∨ a = 1 := by
  intro a h
  have hz : a * (a - 1) = 0 := by grind
  rcases Int.mul_eq_zero.mp hz with h0 | h1
  · exact Or.inl h0
  · exact Or.inr (by omega)
#print axioms poly_idempotent_int

theorem poly_square_zero_iff_nat : ∀ a : Nat, a*a = 0 ↔ a = 0 := by
  intro a
  constructor
  · intro h; rcases Nat.mul_eq_zero.mp h with h0 | h0 <;> exact h0
  · intro h; subst h; rfl
#print axioms poly_square_zero_iff_nat

theorem poly_square_zero_iff_int : ∀ a : Int, a*a = 0 ↔ a = 0 := by
  intro a
  constructor
  · intro h; rcases Int.mul_eq_zero.mp h with h0 | h0 <;> exact h0
  · intro h; subst h; rfl
#print axioms poly_square_zero_iff_int

theorem poly_square_positive_nonzero_int : ∀ a : Int, a ≠ 0 → 0 < a*a := by
  intro a ha
  have hnn : 0 ≤ a*a := by have := Int.sq_nonneg a; grind
  have hne : a*a ≠ 0 := by intro h; rcases Int.mul_eq_zero.mp h with h0 | h0 <;> exact ha h0
  omega
#print axioms poly_square_positive_nonzero_int

theorem poly_square_injective_nat : ∀ a b : Nat, a*a = b*b → a = b := by
  have sq_lt : ∀ {x y : Nat}, x < y → x*x < y*y := by
    intro x y hxy
    by_cases hx : x = 0
    · subst hx
      have hy : 0 < y := by omega
      have : 0 < y*y := Nat.mul_pos hy hy
      simpa using this
    · have hxpos : 0 < x := Nat.pos_of_ne_zero hx
      have h1 : x*x < x*y := Nat.mul_lt_mul_of_pos_left hxy hxpos
      have hypos : 0 < y := by omega
      have h2 : x*y < y*y := Nat.mul_lt_mul_of_pos_right hxy hypos
      exact Nat.lt_trans h1 h2
  intro a b h
  by_cases hlt : a < b
  · have := sq_lt hlt; omega
  · by_cases hgt : b < a
    · have := sq_lt hgt; omega
    · omega
#print axioms poly_square_injective_nat

theorem poly_square_monotone_nat : ∀ a b : Nat, a ≤ b → a*a ≤ b*b := by intro a b h; exact Nat.mul_le_mul h h
#print axioms poly_square_monotone_nat

theorem poly_square_nonneg_int : ∀ a : Int, 0 ≤ a*a := by intro a; have := Int.sq_nonneg a; grind
#print axioms poly_square_nonneg_int

theorem poly_square_plus_one_pos_int : ∀ a : Int, 0 < a*a + 1 := by intro a; have h := Int.sq_nonneg a; grind
#print axioms poly_square_plus_one_pos_int

theorem poly_square_plus_one_pos_nat : ∀ a : Nat, 0 < a*a + 1 := by intro a; grind
#print axioms poly_square_plus_one_pos_nat

theorem poly_le_square_int : ∀ a : Int, a ≤ a*a := by
  intro a
  by_cases h : 0 ≤ a
  · have hsq : 0 ≤ a*a := by have := Int.sq_nonneg a; grind
    by_cases h0 : a = 0
    · subst h0; decide
    · have h1 : 1 ≤ a := by omega
      have hm : a * 1 ≤ a * a := Int.mul_le_mul_of_nonneg_left h1 h
      have : a * 1 = a := by grind
      omega
  · have hsq : 0 ≤ a*a := by have := Int.sq_nonneg a; grind
    omega
#print axioms poly_le_square_int

theorem poly_quadratic_plus_pos_int : ∀ x : Int, 0 < x*x + x + 1 := by
  intro x
  have h := Int.sq_nonneg (2*x + 1)
  grind
#print axioms poly_quadratic_plus_pos_int

theorem poly_quadratic_minus_pos_int : ∀ x : Int, 0 < x*x - x + 1 := by
  intro x
  have h := Int.sq_nonneg (2*x - 1)
  grind
#print axioms poly_quadratic_minus_pos_int

theorem poly_quadratic_nonneg_int : ∀ x : Int, 0 ≤ x*x + x := by
  intro x
  have h := Int.sq_nonneg (2*x + 1)
  grind
#print axioms poly_quadratic_nonneg_int

theorem poly_square_plus_one_ge_two_int : ∀ x : Int, 2*x ≤ x*x + 1 := by
  intro x
  have h := Int.sq_nonneg (x - 1)
  grind
#print axioms poly_square_plus_one_ge_two_int

theorem poly_amgm_int : ∀ x y : Int, 2*x*y ≤ x*x + y*y := by
  intro x y
  have h := Int.sq_nonneg (x - y)
  grind
#print axioms poly_amgm_int

theorem poly_square_sum_ineq_int : ∀ x y : Int, (x + y) * (x + y) ≤ 2*(x*x + y*y) := by
  intro x y
  have h := Int.sq_nonneg (x - y)
  grind
#print axioms poly_square_sum_ineq_int

theorem poly_sum_squares_zero_int : ∀ x y : Int, x*x + y*y = 0 → x = 0 ∧ y = 0 := by
  intro x y h
  have hx : 0 ≤ x*x := by have := Int.sq_nonneg x; grind
  have hy : 0 ≤ y*y := by have := Int.sq_nonneg y; grind
  have hx0 : x*x = 0 := by omega
  have hy0 : y*y = 0 := by omega
  constructor
  · rcases Int.mul_eq_zero.mp hx0 with h0 | h0 <;> exact h0
  · rcases Int.mul_eq_zero.mp hy0 with h0 | h0 <;> exact h0
#print axioms poly_sum_squares_zero_int

theorem poly_sum_squares_zero_nat : ∀ x y : Nat, x*x + y*y = 0 → x = 0 ∧ y = 0 := by
  intro x y h
  have hx0 : x*x = 0 := by omega
  have hy0 : y*y = 0 := by omega
  constructor
  · rcases Nat.mul_eq_zero.mp hx0 with h0 | h0 <;> exact h0
  · rcases Nat.mul_eq_zero.mp hy0 with h0 | h0 <;> exact h0
#print axioms poly_sum_squares_zero_nat

theorem poly_sum_squares_linear_ineq_int : ∀ x y : Int, x + y ≤ x*x + y*y + 1 := by
  have key : ∀ z : Int, z ≤ z*z := by
    intro z
    by_cases h : 0 ≤ z
    · have hsq : 0 ≤ z*z := by have := Int.sq_nonneg z; grind
      by_cases h0 : z = 0
      · subst h0; decide
      · have hz1 : 1 ≤ z := by omega
        have hm : z * 1 ≤ z * z := Int.mul_le_mul_of_nonneg_left hz1 h
        have hz : z * 1 = z := by grind
        omega
    · have hsq : 0 ≤ z*z := by have := Int.sq_nonneg z; grind
      omega
  intro x y
  have hx := key x
  have hy := key y
  omega
#print axioms poly_sum_squares_linear_ineq_int

theorem poly_square_lt_succ_nat : ∀ x : Nat, x*x < (x + 1) * (x + 1) := by intro x; grind
#print axioms poly_square_lt_succ_nat

theorem poly_le_square_plus_one_nat : ∀ x : Nat, x ≤ x*x + 1 := by
  intro x
  by_cases h : x = 0
  · subst h; decide
  · have hx1 : 1 ≤ x := by omega
    have hm : x * 1 ≤ x * x := Nat.mul_le_mul_left x hx1
    have hx : x * 1 = x := by grind
    omega
#print axioms poly_le_square_plus_one_nat

theorem poly_square_eq_one_int : ∀ x : Int, x*x = 1 → x = 1 ∨ x = -1 := by
  intro x h
  have hz : (x - 1) * (x + 1) = 0 := by grind
  rcases Int.mul_eq_zero.mp hz with h1 | h2
  · exact Or.inl (by omega)
  · exact Or.inr (by omega)
#print axioms poly_square_eq_one_int

theorem poly_square_missing_cross_nat : ¬ (∀ a b : Nat, (a + b) * (a + b) = a*a + b*b) := by intro h; exact absurd (h 1 1) (by decide)
#print axioms poly_square_missing_cross_nat

theorem poly_trinomial_square_missing_term_nat : ¬ (∀ a b c : Nat, (a + b + c) * (a + b + c) = a*a + b*b + c*c + 2*a*b + 2*a*c) := by intro h; exact absurd (h 1 1 1) (by decide)
#print axioms poly_trinomial_square_missing_term_nat

theorem poly_cube_sum_missing_term_nat : ¬ (∀ a b : Nat, (a + b) * (a + b) * (a + b) = a*a*a + 3*a*a*b + b*b*b) := by intro h; exact absurd (h 1 1) (by decide)
#print axioms poly_cube_sum_missing_term_nat

theorem poly_symmetric_cubic_wrong_sign_nat : ¬ (∀ a b c : Nat, (a + b) * (b + c) * (c + a) = (a + b + c) * (a*b + b*c + c*a) + a*b*c) := by intro h; exact absurd (h 1 1 1) (by decide)
#print axioms poly_symmetric_cubic_wrong_sign_nat

theorem poly_difference_squares_wrong_plus_nat : ¬ (∀ a b : Nat, (a + b) * (a - b) = a*a + b*b) := by intro h; exact absurd (h 2 1) (by decide)
#print axioms poly_difference_squares_wrong_plus_nat

theorem poly_square_difference_missing_bound_nat : ¬ (∀ a b : Nat, (a - b) * (a - b) + 4*a*b = (a + b) * (a + b)) := by intro h; exact absurd (h 1 2) (by decide)
#print axioms poly_square_difference_missing_bound_nat

theorem poly_difference_squares_wrong_plus_int : ¬ (∀ a b : Int, (a - b) * (a + b) = a*a + b*b) := by intro h; exact absurd (h 2 1) (by decide)
#print axioms poly_difference_squares_wrong_plus_int

theorem poly_square_difference_missing_cross_int : ¬ (∀ a b : Int, (a - b) * (a - b) = a*a - b*b) := by intro h; exact absurd (h 2 1) (by decide)
#print axioms poly_square_difference_missing_cross_int

theorem poly_sum_cubes_wrong_factor_sign_int : ¬ (∀ a b : Int, (a + b) * (a*a + a*b + b*b) = a*a*a + b*b*b) := by intro h; exact absurd (h 1 1) (by decide)
#print axioms poly_sum_cubes_wrong_factor_sign_int

theorem poly_fourth_difference_missing_mixed_int : ¬ (∀ a b : Int, (a - b) * (a - b) * (a + b) * (a + b) = a*a*a*a - b*b*b*b) := by intro h; exact absurd (h 2 1) (by decide)
#print axioms poly_fourth_difference_missing_mixed_int

theorem poly_cube_plus_one_wrong_factor_sign_int : ¬ (∀ x : Int, (x + 1) * (x*x + x + 1) = x*x*x + 1) := by intro h; exact absurd (h 1) (by decide)
#print axioms poly_cube_plus_one_wrong_factor_sign_int

theorem poly_cube_minus_one_wrong_factor_sign_int : ¬ (∀ x : Int, (x - 1) * (x*x - x + 1) = x*x*x - 1) := by intro h; exact absurd (h 2) (by decide)
#print axioms poly_cube_minus_one_wrong_factor_sign_int

theorem poly_parallelogram_missing_factor_int : ¬ (∀ a b : Int, (a + b) * (a + b) + (a - b) * (a - b) = a*a + b*b) := by intro h; exact absurd (h 1 1) (by decide)
#print axioms poly_parallelogram_missing_factor_int

theorem poly_square_diff_wrong_coeff_int : ¬ (∀ a b : Int, (a + b) * (a + b) - (a - b) * (a - b) = 2*a*b) := by intro h; exact absurd (h 1 1) (by decide)
#print axioms poly_square_diff_wrong_coeff_int

theorem poly_sophie_germain_missing_cross_int : ¬ (∀ a b : Int, a*a*a*a + 4*b*b*b*b = (a*a + 2*b*b) * (a*a + 2*b*b)) := by intro h; exact absurd (h 1 1) (by decide)
#print axioms poly_sophie_germain_missing_cross_int

theorem poly_cubic_three_missing_abc_int : ¬ (∀ a b c : Int, (a + b + c) * (a*a + b*b + c*c - a*b - b*c - c*a) = a*a*a + b*b*b + c*c*c) := by intro h; exact absurd (h 1 1 1) (by decide)
#print axioms poly_cubic_three_missing_abc_int

theorem poly_brahmagupta_wrong_sign_int : ¬ (∀ a b c d : Int, (a*a + b*b) * (c*c + d*d) = (a*c + b*d) * (a*c + b*d) + (a*d + b*c) * (a*d + b*c)) := by intro h; exact absurd (h 1 1 1 1) (by decide)
#print axioms poly_brahmagupta_wrong_sign_int

theorem poly_mul_add_missing_factor_nat : ¬ (∀ a b c : Nat, a * (b + c) = a*b + c) := by intro h; exact absurd (h 2 3 4) (by decide)
#print axioms poly_mul_add_missing_factor_nat

theorem poly_mul_sub_missing_factor_int : ¬ (∀ a b c : Int, a * (b - c) = a*b - c) := by intro h; exact absurd (h 2 3 1) (by decide)
#print axioms poly_mul_sub_missing_factor_int

theorem poly_mul_left_cancel_missing_nonzero_nat : ¬ (∀ a b c : Nat, a * b = a * c → b = c) := by intro h; exact absurd (h 0 1 0 (by decide)) (by decide)
#print axioms poly_mul_left_cancel_missing_nonzero_nat

theorem poly_mul_left_cancel_missing_nonzero_int : ¬ (∀ a b c : Int, a * b = a * c → b = c) := by intro h; exact absurd (h 0 1 0 (by decide)) (by decide)
#print axioms poly_mul_left_cancel_missing_nonzero_int

theorem poly_mul_right_cancel_missing_nonzero_nat : ¬ (∀ a b c : Nat, a * c = b * c → a = b) := by intro h; exact absurd (h 2 3 0 (by decide)) (by decide)
#print axioms poly_mul_right_cancel_missing_nonzero_nat

theorem poly_square_product_cancel_missing_zero_nat : ¬ (∀ a b : Nat, a*a = a*b → a = b) := by intro h; exact absurd (h 0 2 (by decide)) (by decide)
#print axioms poly_square_product_cancel_missing_zero_nat

theorem poly_square_product_cancel_missing_zero_int : ¬ (∀ a b : Int, a*a = a*b → a = b) := by intro h; exact absurd (h 0 3 (by decide)) (by decide)
#print axioms poly_square_product_cancel_missing_zero_int

theorem poly_zero_product_missing_right_nat : ¬ (∀ a b : Nat, a * b = 0 → a = 0) := by intro h; exact absurd (h 3 0 (by decide)) (by decide)
#print axioms poly_zero_product_missing_right_nat

theorem poly_zero_product_missing_left_int : ¬ (∀ a b : Int, a * b = 0 → b = 0) := by intro h; exact absurd (h 0 5 (by decide)) (by decide)
#print axioms poly_zero_product_missing_left_int

theorem poly_square_injective_missing_sign_int : ¬ (∀ a b : Int, a*a = b*b → a = b) := by intro h; exact absurd (h 2 (-2) (by decide)) (by decide)
#print axioms poly_square_injective_missing_sign_int

theorem poly_idempotent_missing_one_int : ¬ (∀ a : Int, a*a = a → a = 0) := by intro h; exact absurd (h 1 (by decide)) (by decide)
#print axioms poly_idempotent_missing_one_int

theorem poly_idempotent_missing_zero_nat : ¬ (∀ a : Nat, a*a = a → a = 1) := by intro h; exact absurd (h 0 (by decide)) (by decide)
#print axioms poly_idempotent_missing_zero_nat

theorem poly_square_eq_one_missing_negative_int : ¬ (∀ a : Int, a*a = 1 → a = 1) := by intro h; exact absurd (h (-1) (by decide)) (by decide)
#print axioms poly_square_eq_one_missing_negative_int

theorem poly_square_positive_missing_nonzero_int : ¬ (∀ x : Int, x*x > 0) := by intro h; exact absurd (h 0) (by decide)
#print axioms poly_square_positive_missing_nonzero_int

theorem poly_square_plus_one_strictly_gt_one_nat : ¬ (∀ x : Nat, x*x + 1 > 1) := by intro h; exact absurd (h 0) (by decide)
#print axioms poly_square_plus_one_strictly_gt_one_nat

theorem poly_quadratic_plus_missing_zero_int : ¬ (∀ x : Int, 0 < x*x + x) := by intro h; exact absurd (h 0) (by decide)
#print axioms poly_quadratic_plus_missing_zero_int

theorem poly_square_le_self_wrong_direction_int : ¬ (∀ x : Int, x*x ≤ x) := by intro h; exact absurd (h 2) (by decide)
#print axioms poly_square_le_self_wrong_direction_int

theorem poly_square_strictly_gt_self_int : ¬ (∀ x : Int, x*x > x) := by intro h; exact absurd (h 0) (by decide)
#print axioms poly_square_strictly_gt_self_int

theorem poly_quadratic_minus_missing_zero_int : ¬ (∀ x : Int, 0 < x*x - x) := by intro h; exact absurd (h 0) (by decide)
#print axioms poly_quadratic_minus_missing_zero_int

theorem poly_square_plus_one_strict_2x_int : ¬ (∀ x : Int, x*x + 1 > 2*x) := by intro h; exact absurd (h 1) (by decide)
#print axioms poly_square_plus_one_strict_2x_int

theorem poly_amgm_strict_int : ¬ (∀ x y : Int, x*x + y*y > 2*x*y) := by intro h; exact absurd (h 0 0) (by decide)
#print axioms poly_amgm_strict_int

theorem poly_sum_squares_eq_one_product_int : ¬ (∀ x y : Int, x*x + y*y = 1 → x*y = 1) := by intro h; exact absurd (h 1 0 (by decide)) (by decide)
#print axioms poly_sum_squares_eq_one_product_int

theorem poly_sum_squares_eq_one_first_zero_int : ¬ (∀ x y : Int, x*x + y*y = 1 → x = 0) := by intro h; exact absurd (h 1 0 (by decide)) (by decide)
#print axioms poly_sum_squares_eq_one_first_zero_int

theorem poly_sum_squares_eq_one_first_one_nat : ¬ (∀ x y : Nat, x*x + y*y = 1 → x = 1) := by intro h; exact absurd (h 0 1 (by decide)) (by decide)
#print axioms poly_sum_squares_eq_one_first_one_nat

theorem poly_square_monotone_missing_order_nat : ¬ (∀ a b : Nat, a*a ≤ b*b) := by intro h; exact absurd (h 2 1) (by decide)
#print axioms poly_square_monotone_missing_order_nat

theorem poly_square_monotone_missing_nonneg_int : ¬ (∀ a b : Int, a ≤ b → a*a ≤ b*b) := by intro h; exact absurd (h (-2) 1 (by decide)) (by decide)
#print axioms poly_square_monotone_missing_nonneg_int

theorem poly_square_order_converse_int : ¬ (∀ a b : Int, a*a ≤ b*b → a ≤ b) := by intro h; exact absurd (h 2 (-3) (by decide)) (by decide)
#print axioms poly_square_order_converse_int

theorem poly_square_strictly_gt_self_nat : ¬ (∀ x : Nat, x*x > x) := by intro h; exact absurd (h 1) (by decide)
#print axioms poly_square_strictly_gt_self_nat

theorem poly_two_var_ineq_missing_constant_int : ¬ (∀ x y : Int, x*x + y*y + 1 ≥ 2*x + 2*y) := by intro h; exact absurd (h 1 1) (by decide)
#print axioms poly_two_var_ineq_missing_constant_int

theorem poly_perfect_square_strictly_pos_int : ¬ (∀ x : Int, x*x - 2*x + 1 > 0) := by intro h; exact absurd (h 1) (by decide)
#print axioms poly_perfect_square_strictly_pos_int

theorem poly_square_sum_upper_wrong_nat : ¬ (∀ x y : Nat, (x + y) * (x + y) ≤ x*x + y*y) := by intro h; exact absurd (h 1 1) (by decide)
#print axioms poly_square_sum_upper_wrong_nat

theorem poly_consecutive_lt_square_plus_one_nat : ¬ (∀ x : Nat, x * (x + 1) < x * x + 1) := by intro h; exact absurd (h 1) (by decide)
#print axioms poly_consecutive_lt_square_plus_one_nat

theorem poly_square_sum_ge_components_int : ¬ (∀ x y : Int, (x + y) * (x + y) ≥ x*x + y*y) := by intro h; exact absurd (h 1 (-1)) (by decide)
#print axioms poly_square_sum_ge_components_int

