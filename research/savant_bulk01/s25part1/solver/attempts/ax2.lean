import Mathlib

theorem claim : ∀ {p n k b : ℕ}, Nat.Prime p → Nat.log p n < b →
    (n.choose k).factorization p =
      {i ∈ Finset.Ico 1 b | p ^ i ≤ k % p ^ i + (n - k) % p ^ i}.card := by
  intro p n k b hp hnb
  by_cases hkn : k ≤ n
  · exact Nat.factorization_choose hp hkn hnb
  · have hlt : n < k := Nat.lt_of_not_le hkn
    have hchoose : n.choose k = 0 := Nat.choose_eq_zero_of_lt hlt
    have hsub : n - k = 0 := Nat.sub_eq_zero_of_le (le_of_lt hlt)
    have hempty : {i ∈ Finset.Ico 1 b | p ^ i ≤ k % p ^ i + (n - k) % p ^ i} = ∅ := by
      rw [Finset.filter_eq_empty_iff]
      intro i hi
      simp only [Finset.mem_Ico] at hi
      have hmod : k % p ^ i < p ^ i := Nat.mod_lt _ (pow_pos hp.pos i)
      have hzero : (n - k) % p ^ i = 0 := by rw [hsub, Nat.zero_mod]
      omega
    rw [hchoose, hempty, Finset.card_empty]
    simp

#print axioms claim
