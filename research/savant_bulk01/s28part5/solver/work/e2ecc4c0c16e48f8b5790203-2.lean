import Mathlib
open CategoryTheory Limits

universe u_1 u_2 u_3 u_4

theorem joint :
    ∃ (ι : Type u_1) (R : Type u_3) (_ : Ring R)
      (S : ShortComplex (ModuleCat.{u_2} R)) (v : ι → ↑S.X₁) (β : Type u_4)
      (u : ι ⊕ β → ↑S.X₂),
      S.Exact ∧ u ∘ Sum.inl = ⇑(ConcreteCategory.hom S.f) ∘ v ∧
      ⊤ ≤ Submodule.span R (Set.range v) ∧
      ¬ (⊤ ≤ Submodule.span R (Set.range (⇑(ConcreteCategory.hom S.g) ∘ u ∘ Sum.inr))) ∧
      ¬ (⊤ ≤ Submodule.span R (Set.range u)) := by
  classical
  let R := ULift.{u_3} ℚ
  let M : ModuleCat.{u_2} R := ModuleCat.of R (ULift.{u_2} ℚ)
  let S : ShortComplex (ModuleCat.{u_2} R) := ShortComplex.mk (0 : M ⟶ M) (𝟙 M) (by rw [zero_comp])
  let ι := ULift.{u_1} PUnit
  let β := ULift.{u_4} PUnit
  let v : ι → ↑S.X₁ := fun _ => 1
  let u : ι ⊕ β → ↑S.X₂ := fun _ => 0
  have hex : S.Exact := by
    apply ShortComplex.exact_of_g_is_cokernel
    exact CokernelCofork.IsColimit.ofπ S.g S.zero
      (fun {W'} (g' : S.X₂ ⟶ W') _ => g')
      (fun {W'} (g' : S.X₂ ⟶ W') _ => by rw [show S.g = 𝟙 M from rfl, Category.id_comp])
      (fun {W'} (g' : S.X₂ ⟶ W') _ (m : S.X₃ ⟶ W') hm => by simpa [S] using hm)
  have hv : ⊤ ≤ Submodule.span R (Set.range v) := by
    have hspan : Submodule.span R (Set.range v) = ⊤ := by
      rw [show Set.range v = ({1} : Set ↑S.X₁) from Set.range_const]
      rw [Submodule.span_singleton_eq_top_iff]
      intro y
      refine ⟨ULift.up y.down, ?_⟩
      rw [ULift.smul_def]
      simp
      exact ULift.up_down y
    rw [hspan]
  have hnot1 :
      ¬ (⊤ ≤ Submodule.span R (Set.range (⇑(ConcreteCategory.hom S.g) ∘ u ∘ Sum.inr))) := by
    have hfun : (⇑(ConcreteCategory.hom S.g) ∘ u ∘ Sum.inr) = (fun _ : β => (0 : ↑S.X₃)) := by
      funext b
      simp [u, S]
    rw [hfun, Set.range_const]
    intro h
    have hmem : (1 : ↑S.X₃) ∈ Submodule.span R ({0} : Set ↑S.X₃) := h trivial
    simpa using hmem
  have hnot2 : ¬ (⊤ ≤ Submodule.span R (Set.range u)) := by
    have hfun : u = (fun _ : ι ⊕ β => (0 : ↑S.X₂)) := by
      funext x
      simp [u]
    rw [hfun, Set.range_const]
    intro h
    have hmem : (1 : ↑S.X₂) ∈ Submodule.span R ({0} : Set ↑S.X₂) := h trivial
    simpa using hmem
  have huv : u ∘ Sum.inl = ⇑(ConcreteCategory.hom S.f) ∘ v := by
    funext i
    simp [u, v, S]
  exact ⟨ι, R, inferInstance, S, v, β, u, hex, huv, hv, hnot1, hnot2⟩

theorem claim : ¬ (∀ {ι : Type u_1} {R : Type u_3} [inst : Ring R]
    {S : CategoryTheory.ShortComplex (ModuleCat R)},
  S.Exact →
    ∀ {v : ι → ↑S.X₁} {β : Type u_4} {u : ι ⊕ β → ↑S.X₂},
      u ∘ Sum.inl = ⇑(CategoryTheory.ConcreteCategory.hom S.f) ∘ v →
        ⊤ ≤ Submodule.span R (Set.range v) → ⊤ ≤ Submodule.span R (Set.range u)) := by
  intro H
  obtain ⟨ι, R, instR, S, v, β, u, hS, huv, hv, -, hnot⟩ := joint
  letI : Ring R := instR
  exact hnot (H (v := v) (β := β) (u := u) hS huv hv)
