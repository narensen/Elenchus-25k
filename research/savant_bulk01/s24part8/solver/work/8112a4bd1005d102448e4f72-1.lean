import Mathlib

theorem claim : ¬ (∀ {a b : ℝ} {f : ℝ → ℝ} {f' : ℝ → ℝ}, a ≤ b → ∀ {m : ℝ}, f' a < m → m < f' b → m ∈ f' '' Set.Ioo a b) := by
  intro h
  have key := h (a := 0) (b := 2) (f := fun _ => 0) (f' := fun x => if x < 1 then 0 else 2)
    (m := 1) (by norm_num) (by norm_num) (by norm_num)
  rcases key with ⟨x, hx, hx'⟩
  dsimp at hx'
  split_ifs at hx' <;> linarith [hx.1, hx.2]

theorem joint : ∃ (a b : ℝ) (f f' : ℝ → ℝ) (m : ℝ),
    a ≤ b ∧ f' a < m ∧ m < f' b ∧ m ∉ f' '' Set.Ioo a b ∧
      ¬ (∀ x ∈ Set.Icc a b, HasDerivWithinAt f (f' x) (Set.Icc a b) x) := by
  refine ⟨0, 2, fun _ => 0, fun x => if x < 1 then 0 else 2, 1, by norm_num, by norm_num,
    by norm_num, ?_, ?_⟩
  · rintro ⟨x, hx, hx'⟩
    dsimp at hx'
    split_ifs at hx' <;> linarith [hx.1, hx.2]
  · intro h
    have h1 : HasDerivWithinAt (fun _ : ℝ => (0 : ℝ)) 2 (Set.Icc 0 2) 1 := by
      simpa using h 1 (by norm_num)
    have h0 : HasDerivWithinAt (fun _ : ℝ => (0 : ℝ)) 0 (Set.Icc 0 2) 1 :=
      hasDerivWithinAt_const ..
    have hu : UniqueDiffWithinAt ℝ (Set.Icc (0 : ℝ) 2) 1 :=
      (uniqueDiffOn_Icc (by norm_num)) 1 (by norm_num)
    have h20 : (2 : ℝ) = 0 := hu.eq_deriv _ h1 h0
    norm_num at h20
