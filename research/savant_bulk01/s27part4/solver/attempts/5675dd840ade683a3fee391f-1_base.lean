import Mathlib

-- The mutation drops `ConvexOn ℝ univ φ` from
-- `ConvexOn.univ_sSup_of_countable_affine_eq`. The mathematical counterexample is
-- phi x = -x^2 on E = R: it is continuous (hence lower semicontinuous) but no
-- continuous affine functional lies below it, so the admissible family is empty
-- and its sSup is 0, not phi.

theorem no_affine_family :
    ¬ ∃ 𝓕' : Set (ℝ → ℝ), 𝓕'.Countable ∧ sSup 𝓕' = (fun x : ℝ => -x ^ 2) ∧
      ∀ f ∈ 𝓕', f ≤ (fun x : ℝ => -x ^ 2) ∧
        ∃ (l : ℝ →L[ℝ] ℝ) (c : ℝ), f = ⇑RCLike.re ∘ ⇑l + Function.const ℝ c := by
  rintro ⟨𝓕', -, hsup, hmem⟩
  have hnotmem : ∀ f : ℝ → ℝ, f ∉ 𝓕' := by
    intro f hf
    obtain ⟨hle, l, c, hlc⟩ := hmem f hf
    have hpoly : ∀ x : ℝ, x ^ 2 + x * l 1 + c ≤ 0 := by
      intro x
      have h1 : f x ≤ -x ^ 2 := hle x
      have h2 : f x = l x + c := by
        rw [hlc]
        simp
      have h3 : l x = x * l 1 := by
        have hm := l.map_smul x (1 : ℝ)
        simpa using hm
      linarith
    have hx := hpoly (|l 1| + |c| + 1)
    have hpos : 0 < (|l 1| + |c| + 1) ^ 2 + (|l 1| + |c| + 1) * l 1 + c := by
      nlinarith [abs_nonneg (l 1), abs_nonneg c, le_abs_self (l 1), neg_le_abs (l 1),
        le_abs_self c, neg_le_abs c]
    linarith
  have hempty : 𝓕' = ∅ := by
    ext f
    simp [hnotmem f]
  have h0 : sSup 𝓕' = (0 : ℝ → ℝ) := by
    rw [hempty]
    funext x
    simp [Real.sSup_empty]
  have hφ : (fun x : ℝ => -x ^ 2) ≠ (0 : ℝ → ℝ) := by
    intro h
    have := congrFun h 1
    norm_num at this
  exact hφ (hsup.symm.trans h0)

theorem not_convex : ¬ ConvexOn ℝ Set.univ (fun x : ℝ => -x ^ 2) := by
  rintro ⟨-, hconv⟩
  have hx := hconv (x := (1 : ℝ)) (y := (-1 : ℝ)) (a := (1 / 2 : ℝ)) (b := (1 / 2 : ℝ))
    (Set.mem_univ _) (Set.mem_univ _) (by norm_num) (by norm_num) (by norm_num)
  norm_num at hx
