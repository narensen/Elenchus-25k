import Mathlib

/-!
Concrete counterexample for the dropped hypothesis `hslzero : ∀ i, s (v (.inl i)) = 0`
in `top_le_span_of_aux`.

Over `R = ℤ`, `M = ℤ × ℤ`, `K = P = ℤ`, with
`s = fst`, `f = inl`, `g = snd`, and `v : PUnit ⊕ PUnit → ℤ × ℤ` sending
`inl ↦ (1,2)` and `inr ↦ (1,1)`.

All retained hypotheses hold, but `g ∘ v ∘ inl` is the constant `2`, whose span is `2ℤ ≠ ⊤`.
-/

def v : PUnit ⊕ PUnit → ℤ × ℤ
  | .inl _ => (1, 2)
  | .inr _ => (1, 1)

example : (LinearMap.fst ℤ ℤ ℤ) ∘ₗ (LinearMap.inl ℤ ℤ ℤ) = LinearMap.id := by
  ext x
  rfl

example : Function.Exact (fun k : ℤ => (k, 0)) (fun m : ℤ × ℤ => m.2) :=
  Function.Exact.inl_snd (R := ℤ) (M := ℤ) (N := ℤ)

example : LinearIndependent ℤ ((LinearMap.fst ℤ ℤ ℤ) ∘ v ∘ Sum.inr) := by
  rw [linearIndependent_unique_iff]
  show ¬((1:ℤ) = 0)
  norm_num

example : ⊤ ≤ Submodule.span ℤ (Set.range v) := by
  intro x _
  have hx : x = (2 * x.1 - x.2) • ((1, 1) : ℤ × ℤ) + (x.2 - x.1) • ((1, 2) : ℤ × ℤ) := by
    ext <;> simp <;> ring
  have hmem : (2 * x.1 - x.2) • ((1, 1) : ℤ × ℤ) + (x.2 - x.1) • ((1, 2) : ℤ × ℤ)
      ∈ Submodule.span ℤ (Set.range v) :=
    Submodule.add_mem _
      (Submodule.smul_mem _ _ (Submodule.subset_span (Set.mem_range_self (Sum.inr PUnit.unit))))
      (Submodule.smul_mem _ _ (Submodule.subset_span (Set.mem_range_self (Sum.inl PUnit.unit))))
  exact hx ▸ hmem

example : ¬ (⊤ ≤ Submodule.span ℤ (Set.range ((LinearMap.snd ℤ ℤ ℤ) ∘ v ∘ Sum.inl))) := by
  intro h
  have h1 : (1 : ℤ) ∈ Submodule.span ℤ (Set.range ((LinearMap.snd ℤ ℤ ℤ) ∘ v ∘ Sum.inl)) :=
    h trivial
  have h2 : Set.range ((LinearMap.snd ℤ ℤ ℤ) ∘ v ∘ Sum.inl) = {2} := by
    ext i
    simp [v]
    exact eq_comm
  rw [h2, Submodule.mem_span_singleton] at h1
  obtain ⟨c, hc⟩ := h1
  have : c * 2 = 1 := by simpa using hc
  omega

example : ¬ (∀ i : PUnit, (LinearMap.fst ℤ ℤ ℤ) (v (Sum.inl i)) = 0) := by
  intro h
  have h0 := h PUnit.unit
  norm_num [v] at h0
