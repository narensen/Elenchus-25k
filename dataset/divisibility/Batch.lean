theorem div_mul_right_factor : ∀ a b c : Nat, a ∣ b → a ∣ b * c := by intro a b c h; exact Nat.dvd_trans h (Nat.dvd_mul_right b c)
#print axioms div_mul_right_factor

theorem div_add_closed : ∀ a b c : Nat, a ∣ b → a ∣ c → a ∣ b + c := by intro a b c hb hc; exact Nat.dvd_add hb hc
#print axioms div_add_closed

theorem div_sub_closed : ∀ a b c : Nat, a ∣ b → a ∣ c → a ∣ b - c := by intro a b c hb hc; exact Nat.dvd_sub hb hc
#print axioms div_sub_closed

theorem div_trans : ∀ a b c : Nat, a ∣ b → b ∣ c → a ∣ c := by intro a b c hab hbc; exact Nat.dvd_trans hab hbc
#print axioms div_trans

theorem div_product_closed : ∀ a b c : Nat, a ∣ b → a ∣ c → a ∣ b * c := by intro a b c hb hc; exact Nat.dvd_trans hb (Nat.dvd_mul_right b c)
#print axioms div_product_closed

theorem div_le_of_pos_multiple : ∀ a b : Nat, 0 < b → a ∣ b → a ≤ b := by intro a b hb hab; exact Nat.le_of_dvd hb hab
#print axioms div_le_of_pos_multiple

theorem divisor_le_nonzero : ∀ a b : Nat, b ∣ a → a ≠ 0 → b ≤ a := by intro a b hba hne; exact Nat.le_of_dvd (Nat.pos_of_ne_zero hne) hba
#print axioms divisor_le_nonzero

theorem div_multiple_zero_or_le : ∀ a b : Nat, a ∣ b → b = 0 ∨ a ≤ b := by
    intro a b hab
    by_cases hb : b = 0
    · exact Or.inl hb
    · exact Or.inr (Nat.le_of_dvd (Nat.pos_of_ne_zero hb) hab)
#print axioms div_multiple_zero_or_le

theorem div_add_multiple_of_divisor : ∀ a b c : Nat, a ∣ b → a ∣ b + c * a := by intro a b c hb; exact Nat.dvd_add hb (Nat.dvd_mul_left a c)
#print axioms div_add_multiple_of_divisor

theorem div_square_left : ∀ a b : Nat, a ∣ b → a * a ∣ a * b := by intro a b h; rcases h with ⟨k, rfl⟩; exact ⟨k, by ac_rfl⟩
#print axioms div_square_left

theorem div_mixed_square : ∀ a b : Nat, a ∣ b → a * b ∣ b * b := by intro a b h; rcases h with ⟨k, rfl⟩; exact ⟨k, by ac_rfl⟩
#print axioms div_mixed_square

theorem factor_drop_left : ∀ a b c : Nat, a * b ∣ c → a ∣ c := by intro a b c h; rcases h with ⟨k, rfl⟩; exact ⟨b * k, by ac_rfl⟩
#print axioms factor_drop_left

theorem div_common_right_scale : ∀ a b c : Nat, a ∣ b → a * c ∣ b * c := by intro a b c h; rcases h with ⟨k, rfl⟩; exact ⟨k, by ac_rfl⟩
#print axioms div_common_right_scale

theorem div_add_missing_right : ¬ (∀ a b c : Nat, a ∣ b → a ∣ b + c) := by intro h; exact (by decide : ¬ (2 ∣ 3)) (h 2 2 1 (by decide))
#print axioms div_add_missing_right

theorem div_sub_missing_right : ¬ (∀ a b c : Nat, a ∣ b → a ∣ b - c) := by intro h; exact (by decide : ¬ (2 ∣ 3)) (h 2 4 1 (by decide))
#print axioms div_sub_missing_right

theorem div_symmetry : ¬ (∀ a b : Nat, a ∣ b → b ∣ a) := by intro h; exact (by decide : ¬ (4 ∣ 2)) (h 2 4 (by decide))
#print axioms div_symmetry

theorem div_equality : ¬ (∀ a b : Nat, a ∣ b → a = b) := by intro h; exact (by decide : ¬ (1 = 2)) (h 1 2 (by decide))
#print axioms div_equality

theorem div_le_multiple : ¬ (∀ a b : Nat, a ∣ b → a ≤ b) := by intro h; exact (by decide : ¬ (2 ≤ 0)) (h 2 0 (by decide))
#print axioms div_le_multiple

theorem divisor_le_multiple : ¬ (∀ a b : Nat, b ∣ a → b ≤ a) := by intro h; exact (by decide : ¬ (2 ≤ 0)) (h 0 2 (by decide))
#print axioms divisor_le_multiple

theorem summand_extract_missing : ¬ (∀ a b c : Nat, a ∣ b + c → a ∣ b) := by intro h; exact (by decide : ¬ (2 ∣ 1)) (h 2 1 1 (by decide))
#print axioms summand_extract_missing

theorem euclid_missing_coprime : ¬ (∀ a b c : Nat, a ∣ b * c → a ∣ b) := by intro h; exact (by decide : ¬ (2 ∣ 1)) (h 2 1 2 (by decide))
#print axioms euclid_missing_coprime

theorem square_root_missing_prime : ¬ (∀ a b : Nat, a ∣ b * b → a ∣ b) := by intro h; exact (by decide : ¬ (4 ∣ 2)) (h 4 2 (by decide))
#print axioms square_root_missing_prime

theorem cancel_factor_zero_left : ¬ (∀ a b c : Nat, a * b ∣ a * c → b ∣ c) := by intro h; exact (by decide : ¬ (2 ∣ 1)) (h 0 2 1 (by decide))
#print axioms cancel_factor_zero_left

theorem cancel_product_zero_right : ¬ (∀ a b c : Nat, a * c ∣ b * c → a ∣ b) := by intro h; exact (by decide : ¬ (2 ∣ 1)) (h 2 1 0 (by decide))
#print axioms cancel_product_zero_right

theorem truncated_sub_missing_bound : ¬ (∀ a b c : Nat, a ∣ b → a ∣ b - c → a ∣ c) := by intro h; exact (by decide : ¬ (2 ∣ 1)) (h 2 0 1 (by decide) (by decide))
#print axioms truncated_sub_missing_bound

theorem mod_two_dichotomy : ∀ n : Nat, n % 2 = 0 ∨ n % 2 = 1 := by intro n; exact Nat.mod_two_eq_zero_or_one n
#print axioms mod_two_dichotomy

theorem even_succ_odd : ∀ n : Nat, n % 2 = 0 → (n + 1) % 2 = 1 := by intro n hn; rw [Nat.add_mod, hn]
#print axioms even_succ_odd

theorem odd_succ_even : ∀ n : Nat, n % 2 = 1 → (n + 1) % 2 = 0 := by intro n hn; rw [Nat.add_mod, hn]
#print axioms odd_succ_even

theorem even_add_even : ∀ m n : Nat, m % 2 = 0 → n % 2 = 0 → (m + n) % 2 = 0 := by intro m n hm hn; rw [Nat.add_mod, hm, hn]
#print axioms even_add_even

theorem even_add_odd : ∀ m n : Nat, m % 2 = 0 → n % 2 = 1 → (m + n) % 2 = 1 := by intro m n hm hn; rw [Nat.add_mod, hm, hn]
#print axioms even_add_odd

theorem odd_add_odd : ∀ m n : Nat, m % 2 = 1 → n % 2 = 1 → (m + n) % 2 = 0 := by intro m n hm hn; rw [Nat.add_mod, hm, hn]
#print axioms odd_add_odd

theorem even_mul_any : ∀ m n : Nat, m % 2 = 0 → (m * n) % 2 = 0 := by intro m n hm; rw [Nat.mul_mod, hm]; simp
#print axioms even_mul_any

theorem square_preserves_parity : ∀ n : Nat, (n * n) % 2 = n % 2 := by intro n; rw [Nat.mul_mod]; rcases Nat.mod_two_eq_zero_or_one n with h | h <;> rw [h] <;> decide
#print axioms square_preserves_parity

theorem mod_two_ne_zero : ∀ n : Nat, n % 2 ≠ 0 → n % 2 = 1 := by
    intro n hn
    rcases Nat.mod_two_eq_zero_or_one n with h | h
    · exact absurd h hn
    · exact h
#print axioms mod_two_ne_zero

theorem even_iff_succ_odd : ∀ n : Nat, n % 2 = 0 ↔ (n + 1) % 2 = 1 := by
    intro n
    constructor
    · intro hn
      rw [Nat.add_mod, hn]
    · intro h1
      rcases Nat.mod_two_eq_zero_or_one n with h | h
      · exact h
      · rw [Nat.add_mod, h] at h1
        exact absurd h1 (by decide)
#print axioms even_iff_succ_odd

theorem succ_flips_parity : ∀ n : Nat, (n + 1) % 2 ≠ n % 2 := by intro n; rcases Nat.mod_two_eq_zero_or_one n with h | h <;> rw [Nat.add_mod, h] <;> decide
#print axioms succ_flips_parity

theorem double_even : ∀ n : Nat, (n + n) % 2 = 0 := by intro n; rw [Nat.add_mod]; rcases Nat.mod_two_eq_zero_or_one n with h | h <;> rw [h] <;> decide
#print axioms double_even

theorem consecutive_product_even : ∀ n : Nat, (n * (n + 1)) % 2 = 0 := by
    intro n
    rcases Nat.mod_two_eq_zero_or_one n with h | h
    · rw [Nat.mul_mod, h]
      simp
    · have h1 : (n + 1) % 2 = 0 := by
        rw [Nat.add_mod, h]
      rw [Nat.mul_mod, h, h1]
#print axioms consecutive_product_even

theorem succ_always_odd : ¬ (∀ n : Nat, (n + 1) % 2 = 1) := by intro h; exact (by decide : ¬ ((1 + 1) % 2 = 1)) (h 1)
#print axioms succ_always_odd

theorem succ_always_even : ¬ (∀ n : Nat, (n + 1) % 2 = 0) := by intro h; exact (by decide : ¬ ((0 + 1) % 2 = 0)) (h 0)
#print axioms succ_always_even

theorem even_left_add_even : ¬ (∀ m n : Nat, m % 2 = 0 → (m + n) % 2 = 0) := by intro h; exact (by decide : ¬ ((0 + 1) % 2 = 0)) (h 0 1 (by decide))
#print axioms even_left_add_even

theorem even_left_add_odd : ¬ (∀ m n : Nat, m % 2 = 0 → (m + n) % 2 = 1) := by intro h; exact (by decide : ¬ ((0 + 0) % 2 = 1)) (h 0 0 (by decide))
#print axioms even_left_add_odd

theorem odd_left_add_odd : ¬ (∀ m n : Nat, m % 2 = 1 → (m + n) % 2 = 1) := by intro h; exact (by decide : ¬ ((1 + 1) % 2 = 1)) (h 1 1 (by decide))
#print axioms odd_left_add_odd

theorem odd_left_add_even : ¬ (∀ m n : Nat, m % 2 = 1 → (m + n) % 2 = 0) := by intro h; exact (by decide : ¬ ((1 + 0) % 2 = 0)) (h 1 0 (by decide))
#print axioms odd_left_add_even

theorem odd_left_mul_odd : ¬ (∀ m n : Nat, m % 2 = 1 → (m * n) % 2 = 1) := by intro h; exact (by decide : ¬ ((1 * 0) % 2 = 1)) (h 1 0 (by decide))
#print axioms odd_left_mul_odd

theorem square_even : ¬ (∀ n : Nat, (n * n) % 2 = 0) := by intro h; exact (by decide : ¬ ((1 * 1) % 2 = 0)) (h 1)
#print axioms square_even

theorem add_two_even : ¬ (∀ n : Nat, (n + 2) % 2 = 0) := by intro h; exact (by decide : ¬ ((1 + 2) % 2 = 0)) (h 1)
#print axioms add_two_even

theorem all_odd : ¬ (∀ n : Nat, n % 2 = 1) := by intro h; exact (by decide : ¬ (0 % 2 = 1)) (h 0)
#print axioms all_odd

theorem even_div2_identity : ¬ (∀ n : Nat, n = 2 * (n / 2)) := by intro h; exact (by decide : ¬ (1 = 2 * (1 / 2))) (h 1)
#print axioms even_div2_identity

theorem odd_div2_identity : ¬ (∀ n : Nat, n = 2 * (n / 2) + 1) := by intro h; exact (by decide : ¬ (0 = 2 * (0 / 2) + 1)) (h 0)
#print axioms odd_div2_identity

theorem div_le_self : ∀ a b : Nat, a / b ≤ a := by intro a b; exact Nat.div_le_self a b
#print axioms div_le_self

theorem div_mul_le_self : ∀ a b : Nat, a / b * b ≤ a := by intro a b; exact Nat.div_mul_le_self a b
#print axioms div_mul_le_self

theorem div_eq_zero_of_lt : ∀ a b : Nat, a < b → a / b = 0 := by intro a b hab; exact Nat.div_eq_of_lt hab
#print axioms div_eq_zero_of_lt

theorem div_monotone_numerator : ∀ a b c : Nat, a ≤ b → a / c ≤ b / c := by intro a b c hab; exact Nat.div_le_div_right hab
#print axioms div_monotone_numerator

theorem div_div_product : ∀ a b c : Nat, a / b / c = a / (b * c) := by intro a b c; exact Nat.div_div_eq_div_mul a b c
#print axioms div_div_product

theorem exact_div_reconstruct : ∀ a b : Nat, a % b = 0 → a / b * b = a := by intro a b hmod; exact Nat.div_mul_cancel (Nat.dvd_of_mod_eq_zero hmod)
#print axioms exact_div_reconstruct

theorem div_zero_implies_lt : ∀ a b : Nat, 0 < b → (a / b = 0 → a < b) := by
    intro a b hb h0
    have hlt : a / b < 1 := by
      rw [h0]
      decide
    have h := (Nat.div_lt_iff_lt_mul (k := b) (x := a) (y := 1) hb).mp hlt
    simpa using h
#print axioms div_zero_implies_lt

theorem add_divisor_quotient : ∀ a b : Nat, 0 < b → (a + b) / b = a / b + 1 := by intro a b hb; exact Nat.add_div_right a hb
#print axioms add_divisor_quotient

theorem add_multiple_quotient : ∀ a b c : Nat, 0 < b → (a + c * b) / b = a / b + c := by intro a b c hb; exact Nat.add_mul_div_right a c hb
#print axioms add_multiple_quotient

theorem mul_div_right_cancel : ∀ a b : Nat, 0 < b → (a * b) / b = a := by intro a b hb; exact Nat.mul_div_left a hb
#print axioms mul_div_right_cancel

theorem div_add_divisor_minus_one : ∀ a b : Nat, a / b = (a + b) / b - 1 := by
    intro a b
    by_cases hb : b = 0
    · subst hb
      simp
    · have hpos : 0 < b := Nat.pos_of_ne_zero hb
      rw [Nat.add_div_right a hpos]
      exact (Nat.add_sub_cancel (a / b) 1).symm
#print axioms div_add_divisor_minus_one

theorem div_le_add_divisor_quotient : ∀ a b : Nat, a / b ≤ (a + b) / b := by
    intro a b
    by_cases hb : b = 0
    · subst hb
      simp
    · have hpos : 0 < b := Nat.pos_of_ne_zero hb
      rw [Nat.add_div_right a hpos]
      omega
#print axioms div_le_add_divisor_quotient

theorem div_add_mod_reconstruct : ∀ a b : Nat, a / b * b + a % b = a := by intro a b; exact Nat.div_add_mod' a b
#print axioms div_add_mod_reconstruct

theorem mul_div_right_missing_pos : ¬ (∀ a b : Nat, (a * b) / b = a) := by intro h; exact (by decide : ¬ ((1 * 0) / 0 = 1)) (h 1 0)
#print axioms mul_div_right_missing_pos

theorem mul_div_left_missing_pos : ¬ (∀ a b : Nat, (a * b) / a = b) := by intro h; exact (by decide : ¬ ((0 * 1) / 0 = 1)) (h 0 1)
#print axioms mul_div_left_missing_pos

theorem div_zero_missing_pos : ¬ (∀ a b : Nat, a / b = 0 → a < b) := by intro h; exact (by decide : ¬ (0 < 0)) (h 0 0 (by decide))
#print axioms div_zero_missing_pos

theorem div_monotone_missing_order : ¬ (∀ a b c : Nat, 0 < c → a / c ≤ b / c) := by intro h; exact (by decide : ¬ (2 / 1 ≤ 0 / 1)) (h 2 0 1 (by decide))
#print axioms div_monotone_missing_order

theorem add_multiple_quotient_no_pos : ¬ (∀ a b c : Nat, (a + c * b) / b = a / b + c) := by intro h; exact (by decide : ¬ ((0 + 1 * 0) / 0 = 0 / 0 + 1)) (h 0 0 1)
#print axioms add_multiple_quotient_no_pos

theorem div_by_positive_eq_self : ¬ (∀ a b : Nat, 0 < b → a / b = a) := by intro h; exact (by decide : ¬ (1 / 2 = 1)) (h 1 2 (by decide))
#print axioms div_by_positive_eq_self

theorem quotient_at_least_one_no_pos : ¬ (∀ a b : Nat, b ≤ a → 1 ≤ a / b) := by intro h; exact (by decide : ¬ (1 ≤ 0 / 0)) (h 0 0 (by decide))
#print axioms quotient_at_least_one_no_pos

theorem quotient_times_divisor_exact : ¬ (∀ a b : Nat, 0 < b → (a / b) * b = a) := by intro h; exact (by decide : ¬ ((1 / 2) * 2 = 1)) (h 1 2 (by decide))
#print axioms quotient_times_divisor_exact

theorem quotient_lt_divisor_no_bound : ¬ (∀ a b : Nat, 0 < b → a / b < b) := by intro h; exact (by decide : ¬ (4 / 2 < 2)) (h 4 2 (by decide))
#print axioms quotient_lt_divisor_no_bound

theorem quotient_symmetry : ¬ (∀ a b : Nat, 0 < a → 0 < b → a / b = b / a) := by intro h; exact (by decide : ¬ (1 / 2 = 2 / 1)) (h 1 2 (by decide) (by decide))
#print axioms quotient_symmetry

theorem succ_div_same_no_carry : ¬ (∀ a b : Nat, 0 < b → (a + 1) / b = a / b) := by intro h; exact (by decide : ¬ ((0 + 1) / 1 = 0 / 1)) (h 0 1 (by decide))
#print axioms succ_div_same_no_carry

theorem quotient_always_zero : ¬ (∀ a b : Nat, 0 < b → a / b = 0) := by intro h; exact (by decide : ¬ (1 / 1 = 0)) (h 1 1 (by decide))
#print axioms quotient_always_zero

theorem mod_le_self : ∀ a b : Nat, a % b ≤ a := by intro a b; exact Nat.mod_le a b
#print axioms mod_le_self

theorem add_mod_congruence : ∀ a b c : Nat, (a + b) % c = (a % c + b % c) % c := by intro a b c; exact Nat.add_mod a b c
#print axioms add_mod_congruence

theorem mul_mod_congruence : ∀ a b c : Nat, (a * b) % c = (a % c * (b % c)) % c := by intro a b c; exact Nat.mul_mod a b c
#print axioms mul_mod_congruence

theorem mod_idempotent : ∀ a b : Nat, a % b % b = a % b := by intro a b; exact Nat.mod_mod a b
#print axioms mod_idempotent

theorem mod_shift_by_divisor : ∀ a b : Nat, a % b = (a + b) % b := by intro a b; rw [Nat.add_mod, Nat.mod_self, Nat.add_zero, Nat.mod_mod]
#print axioms mod_shift_by_divisor

theorem mod_product_factor : ∀ a b c : Nat, a % (b * c) % b = a % b := by intro a b c; exact Nat.mod_mul_right_mod a b c
#print axioms mod_product_factor

theorem dvd_iff_mod_zero : ∀ a b : Nat, b ∣ a ↔ a % b = 0 := by intro a b; exact Nat.dvd_iff_mod_eq_zero
#print axioms dvd_iff_mod_zero

theorem mod_eq_self_iff_lt : ∀ a b : Nat, 0 < b → (a % b = a ↔ a < b) := by intro a b hb; exact Nat.mod_eq_iff_lt (Nat.ne_of_gt hb)
#print axioms mod_eq_self_iff_lt

theorem mod_eq_sub_mul_div : ∀ a b : Nat, a % b = a - b * (a / b) := by intro a b; exact Nat.mod_eq_sub_mul_div
#print axioms mod_eq_sub_mul_div

theorem mul_mod_self_zero : ∀ a b : Nat, (a * b) % a = 0 := by intro a b; exact Nat.mul_mod_right a b
#print axioms mul_mod_self_zero

theorem mod_lt_divisor : ∀ a b : Nat, 0 < b → a % b < b := by intro a b hb; exact Nat.mod_lt a hb
#print axioms mod_lt_divisor

theorem mod_lt_divisor_no_pos : ¬ (∀ a b : Nat, a % b < b) := by intro h; exact (by decide : ¬ (0 % 0 < 0)) (h 0 0)
#print axioms mod_lt_divisor_no_pos

theorem mod_eq_self_iff_lt_no_pos : ¬ (∀ a b : Nat, a % b = a ↔ a < b) := by intro h; exact (by decide : ¬ ((0 % 0 = 0) ↔ (0 < 0))) (h 0 0)
#print axioms mod_eq_self_iff_lt_no_pos

theorem mod_lt_self_missing_bound : ¬ (∀ a b : Nat, 0 < b → a % b < a) := by intro h; exact (by decide : ¬ (1 % 2 < 1)) (h 1 2 (by decide))
#print axioms mod_lt_self_missing_bound

theorem mod_always_zero : ¬ (∀ a b : Nat, a % b = 0) := by intro h; exact (by decide : ¬ (1 % 2 = 0)) (h 1 2)
#print axioms mod_always_zero

theorem mod_always_self : ¬ (∀ a b : Nat, 0 < b → a % b = a) := by intro h; exact (by decide : ¬ (2 % 1 = 2)) (h 2 1 (by decide))
#print axioms mod_always_self

theorem mod_le_divisor_no_pos : ¬ (∀ a b : Nat, a % b ≤ b) := by intro h; exact (by decide : ¬ (1 % 0 ≤ 0)) (h 1 0)
#print axioms mod_le_divisor_no_pos

theorem mod_cancel_without_bounds : ¬ (∀ a b c : Nat, 0 < b → c < b → a % b = c % b → a = c) := by intro h; exact (by decide : ¬ (3 = 1)) (h 3 2 1 (by decide) (by decide) (by decide))
#print axioms mod_cancel_without_bounds

theorem remainder_ignores_overflow : ¬ (∀ a b q r : Nat, 0 < b → a = q * b + r → a % b = r) := by intro h; exact (by decide : ¬ (4 % 2 = 2)) (h 4 2 1 2 (by decide) (by decide))
#print axioms remainder_ignores_overflow

theorem succ_mod_no_carry : ¬ (∀ a b : Nat, 0 < b → (a + 1) % b = a % b + 1) := by intro h; exact (by decide : ¬ ((0 + 1) % 1 = 0 % 1 + 1)) (h 0 1 (by decide))
#print axioms succ_mod_no_carry

theorem succ_mod_always_zero : ¬ (∀ a b : Nat, 0 < b → (a + 1) % b = 0) := by intro h; exact (by decide : ¬ ((0 + 1) % 2 = 0)) (h 0 2 (by decide))
#print axioms succ_mod_always_zero

theorem add_divisor_always_zero_mod : ¬ (∀ a b : Nat, 0 < b → (a + b) % b = 0) := by intro h; exact (by decide : ¬ ((1 + 2) % 2 = 0)) (h 1 2 (by decide))
#print axioms add_divisor_always_zero_mod

theorem predecessor_remainder_no_dvd : ¬ (∀ a b : Nat, 0 < b → a % b = b - 1) := by intro h; exact (by decide : ¬ (0 % 2 = 2 - 1)) (h 0 2 (by decide))
#print axioms predecessor_remainder_no_dvd

theorem add_mod_no_reduction : ¬ (∀ a b c : Nat, (a + b) % c = a % c + b % c) := by intro h; exact (by decide : ¬ ((1 + 1) % 2 = 1 % 2 + 1 % 2)) (h 1 1 2)
#print axioms add_mod_no_reduction

theorem mul_mod_no_reduction : ¬ (∀ a b c : Nat, (a * b) % c = (a % c) * (b % c)) := by intro h; exact (by decide : ¬ ((2 * 2) % 3 = (2 % 3) * (2 % 3))) (h 2 2 3)
#print axioms mul_mod_no_reduction
