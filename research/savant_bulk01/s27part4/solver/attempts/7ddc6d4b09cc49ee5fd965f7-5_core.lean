import Mathlib

-- Core of the counterexample for 7ddc6d4b09cc49ee5fd965f7-5 (h_diff dropped from
-- hasFDerivAt_integral_of_dominated_of_fderiv_le): with F x a = 0 and F' x a = id the
-- dominated hypotheses hold but the conclusion fails, since the derivative of the zero
-- function is 0, not id.

example : ¬ HasFDerivAt (fun _ : ℝ => (0 : ℝ)) (ContinuousLinearMap.id ℝ ℝ) (0 : ℝ) := by
  intro h
  have h0 : HasFDerivAt (fun _ : ℝ => (0 : ℝ)) (0 : ℝ →L[ℝ] ℝ) 0 := hasFDerivAt_const 0 0
  have hEq := h.unique h0
  have h1 := congrArg (fun l : ℝ →L[ℝ] ℝ => l 1) hEq
  simp at h1
