import Init

-- probability-f01-disjoint-union-additivity-proven
theorem probability_f01_disjoint_union_additivity_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    (∀ x ∈ s, ¬ (A x = true ∧ B x = true)) →
    List.countP (fun x => A x || B x) s = List.countP A s + List.countP B s) :=
by
  intro α s A B h
  induction s with
  | nil => simp
  | cons x xs ih =>
      rw [List.countP_cons, List.countP_cons, List.countP_cons]
      have hx : ¬ (A x = true ∧ B x = true) := h x (by simp)
      have hxs : ∀ y ∈ xs, ¬ (A y = true ∧ B y = true) := fun y hy => h y (by simp [hy])
      have ih' := ih hxs
      cases ha : A x <;> cases hb : B x <;> simp [ha, hb] at hx ⊢ <;> grind

-- probability-f01-disjoint-union-additivity-broken
theorem probability_f01_disjoint_union_additivity_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
List.countP (fun x => A x || B x) s = List.countP A s + List.countP B s) :=
by
  intro h
  have hc := h (s := [0, 1, 2, 3, 4, 5]) (A := fun x : Nat => x % 2 == 0) (B := fun x : Nat => x == 0)
  simp at hc

-- probability-f02-subset-difference-decomposition-proven
theorem probability_f02_subset_difference_decomposition_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    (∀ x ∈ s, A x = true → B x = true) →
    List.countP B s = List.countP A s + List.countP (fun x => B x && !(A x)) s) :=
by
  intro α s A B h
  induction s with
  | nil => simp
  | cons x xs ih =>
      rw [List.countP_cons, List.countP_cons, List.countP_cons]
      have hx : A x = true → B x = true := h x (by simp)
      have hxs : ∀ y ∈ xs, A y = true → B y = true := fun y hy => h y (by simp [hy])
      have ih' := ih hxs
      cases ha : A x <;> cases hb : B x <;> simp [ha, hb] at hx ⊢ <;> grind

-- probability-f02-subset-difference-decomposition-broken
theorem probability_f02_subset_difference_decomposition_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
List.countP B s = List.countP A s + List.countP (fun x => B x && !(A x)) s) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 0) (B := fun x : Nat => x == 1)
  simp at hc

-- probability-f03-zero-event-complement-full-proven
theorem probability_f03_zero_event_complement_full_proven : (∀ {α : Type} (s : List α) (A : α → Bool),
    List.countP A s = 0 → List.countP (fun x => !(A x)) s = s.length) :=
by
  intro α s A h
  induction s with
  | nil => simp
  | cons x xs ih =>
      rw [List.countP_cons] at h ⊢
      cases ha : A x
      · simp only [ha, Bool.false_eq_true, ite_false, Bool.not_false, ite_true, Nat.add_zero] at h ⊢
        rw [ih h]
        simp
      · simp only [ha, ite_true, Bool.not_true, Bool.false_eq_true, ite_false] at h
        omega

-- probability-f03-zero-event-complement-full-broken
theorem probability_f03_zero_event_complement_full_broken : ¬ (∀ {α : Type} (s : List α) (A : α → Bool),
    List.countP (fun x => !(A x)) s = s.length) :=
by
  intro h
  have hc := h (s := [0, 1, 2]) (A := fun x : Nat => x == 0)
  simp at hc

-- probability-f04-event-subset-count-monotone-proven
theorem probability_f04_event_subset_count_monotone_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    (∀ x ∈ s, A x = true → B x = true) →
    List.countP A s ≤ List.countP B s) :=
by
  intro α s A B h
  induction s with
  | nil => simp
  | cons x xs ih =>
      rw [List.countP_cons, List.countP_cons]
      have hx : A x = true → B x = true := h x (by simp)
      have hxs : ∀ y ∈ xs, A y = true → B y = true := fun y hy => h y (by simp [hy])
      have ih' := ih hxs
      cases ha : A x <;> cases hb : B x <;> simp [ha, hb] at hx ⊢ <;> grind

-- probability-f04-event-subset-count-monotone-broken
theorem probability_f04_event_subset_count_monotone_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
List.countP A s ≤ List.countP B s) :=
by
  intro h
  have hc := h (s := [0, 1, 2]) (A := fun x : Nat => x == 0 || x == 1) (B := fun x : Nat => x == 2)
  simp at hc

-- probability-f05-strict-subset-witness-proven
theorem probability_f05_strict_subset_witness_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    (∀ x ∈ s, A x = true → B x = true) →
    (∃ x ∈ s, B x = true ∧ A x = false) →
    List.countP A s < List.countP B s) :=
by
  intro α s A B hsub hwit
  have mono : ∀ (l : List α), (∀ y ∈ l, A y = true → B y = true) → List.countP A l ≤ List.countP B l := by
    intro l hl
    induction l with
    | nil => simp
    | cons y ys ihy =>
        rw [List.countP_cons, List.countP_cons]
        have hy : A y = true → B y = true := hl y (by simp)
        have hys : ∀ z ∈ ys, A z = true → B z = true := fun z hz => hl z (by simp [hz])
        have ihy' := ihy hys
        cases ha : A y <;> cases hb : B y <;> simp [ha, hb] at hy ⊢ <;> grind
  induction s with
  | nil => rcases hwit with ⟨x, hx, _⟩; simp at hx
  | cons x xs ih =>
      rw [List.countP_cons, List.countP_cons]
      have hxsub : A x = true → B x = true := hsub x (by simp)
      have hxssub : ∀ y ∈ xs, A y = true → B y = true := fun y hy => hsub y (by simp [hy])
      have hxsle : List.countP A xs ≤ List.countP B xs := mono xs hxssub
      rcases hwit with ⟨w, hw, hwb, hwa⟩
      have hw' : w = x ∨ w ∈ xs := by simpa using hw
      rcases hw' with rfl | hwtail
      · simp [hwb, hwa] at hxsub ⊢
        omega
      · have hwit_tail : ∃ y ∈ xs, B y = true ∧ A y = false := ⟨w, hwtail, hwb, hwa⟩
        have ih' := ih hxssub hwit_tail
        cases ha : A x <;> cases hb : B x <;> simp [ha, hb] at hxsub ⊢ <;> grind

-- probability-f05-strict-subset-witness-broken
theorem probability_f05_strict_subset_witness_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
    (∀ x ∈ s, A x = true → B x = true) →
List.countP A s < List.countP B s) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 0) (B := fun x : Nat => x == 0)
    (by intro x hx; simp) 
  simp at hc

-- probability-f06-zero-count-implies-absent-proven
theorem probability_f06_zero_count_implies_absent_proven : (∀ {α : Type} (s : List α) (A : α → Bool),
    List.countP A s = 0 → ∀ x ∈ s, A x = false) :=
by
  intro α s A h x hx
  have hz := List.countP_eq_zero.mp h x hx
  cases ha : A x
  · rfl
  · simp [ha] at hz

-- probability-f06-zero-count-implies-absent-broken
theorem probability_f06_zero_count_implies_absent_broken : ¬ (∀ {α : Type} (s : List α) (A : α → Bool),
    ∀ x ∈ s, A x = false) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 0) 0 (by simp)
  simp at hc

-- probability-f07-disjoint-intersection-zero-proven
theorem probability_f07_disjoint_intersection_zero_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    (∀ x ∈ s, A x = true → B x = false) →
    List.countP (fun x => A x && B x) s = 0) :=
by
  intro α s A B h
  rw [List.countP_eq_zero]
  intro x hx hxab
  have hxab' : A x = true ∧ B x = true := by simpa using hxab
  have hf := h x hx hxab'.1
  rw [hxab'.2] at hf
  simp at hf

-- probability-f07-disjoint-intersection-zero-broken
theorem probability_f07_disjoint_intersection_zero_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
List.countP (fun x => A x && B x) s = 0) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 0) (B := fun x : Nat => x == 0)
  simp at hc

-- probability-f08-subset-intersection-absorption-proven
theorem probability_f08_subset_intersection_absorption_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    (∀ x ∈ s, A x = true → B x = true) →
    List.countP (fun x => A x && B x) s = List.countP A s) :=
by
  intro α s A B h
  induction s with
  | nil => simp
  | cons x xs ih =>
      rw [List.countP_cons, List.countP_cons]
      have hx : A x = true → B x = true := h x (by simp)
      have hxs : ∀ y ∈ xs, A y = true → B y = true := fun y hy => h y (by simp [hy])
      have ih' := ih hxs
      cases ha : A x <;> cases hb : B x <;> simp [ha, hb] at hx ⊢ <;> grind

-- probability-f08-subset-intersection-absorption-broken
theorem probability_f08_subset_intersection_absorption_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
List.countP (fun x => A x && B x) s = List.countP A s) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 0) (B := fun x : Nat => x == 1)
  simp at hc

-- probability-f09-event-equality-implies-equal-counts-proven
theorem probability_f09_event_equality_implies_equal_counts_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    (∀ x ∈ s, A x = B x) →
    List.countP A s = List.countP B s) :=
by
  intro α s A B h
  apply List.countP_congr
  intro x hx
  rw [h x hx]

-- probability-f09-event-equality-implies-equal-counts-broken
theorem probability_f09_event_equality_implies_equal_counts_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
List.countP A s = List.countP B s) :=
by
  intro h
  have hc := h (s := [0, 1, 2]) (A := fun x : Nat => x == 0 || x == 1) (B := fun x : Nat => x == 2)
  simp at hc

-- probability-f10-positive-count-witness-proven
theorem probability_f10_positive_count_witness_proven : (∀ {α : Type} (s : List α) (A : α → Bool),
    0 < List.countP A s → ∃ x ∈ s, A x = true) :=
by
  intro α s A h
  induction s with
  | nil => simp at h
  | cons x xs ih =>
      rw [List.countP_cons] at h
      cases ha : A x
      · simp only [ha, Bool.false_eq_true, ite_false, Nat.add_zero] at h
        rcases ih h with ⟨y, hy, hay⟩
        exact ⟨y, by simp [hy], hay⟩
      · exact ⟨x, by simp, ha⟩

-- probability-f10-positive-count-witness-broken
theorem probability_f10_positive_count_witness_broken : ¬ (∀ {α : Type} (s : List α) (A : α → Bool),
    ∃ x ∈ s, A x = true) :=
by
  intro h
  rcases h (s := ([] : List Nat)) (A := fun _ : Nat => false) with ⟨x, hx, _⟩
  simp at hx

-- probability-f11-full-count-implies-all-true-proven
theorem probability_f11_full_count_implies_all_true_proven : (∀ {α : Type} (s : List α) (A : α → Bool),
    List.countP A s = s.length → ∀ x ∈ s, A x = true) :=
by
  intro α s A h
  exact List.countP_eq_length.mp h

-- probability-f11-full-count-implies-all-true-broken
theorem probability_f11_full_count_implies_all_true_broken : ¬ (∀ {α : Type} (s : List α) (A : α → Bool),
    ∀ x ∈ s, A x = true) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 0) 1 (by simp)
  simp at hc

-- probability-f12-zero-prefix-append-proven
theorem probability_f12_zero_prefix_append_proven : (∀ {α : Type} (s t : List α) (A : α → Bool),
    List.countP A s = 0 →
    List.countP A (s ++ t) = List.countP A t) :=
by
  intro α s t A h
  rw [List.countP_append, h, Nat.zero_add]

-- probability-f12-zero-prefix-append-broken
theorem probability_f12_zero_prefix_append_broken : ¬ (∀ {α : Type} (s t : List α) (A : α → Bool),
List.countP A (s ++ t) = List.countP A t) :=
by
  intro h
  have hc := h (s := [0, 1]) (t := [2, 3]) (A := fun x : Nat => x == 1)
  simp at hc

-- probability-f13-nonempty-universal-positive-proven
theorem probability_f13_nonempty_universal_positive_proven : (∀ {α : Type} (s : List α) (A : α → Bool),
    s ≠ [] → 0 < List.countP (fun x => A x || !(A x)) s) :=
by
  intro α s A h
  cases s with
  | nil => contradiction
  | cons x xs =>
      rw [List.countP_cons]
      cases ha : A x <;> simp [ha] <;> omega

-- probability-f13-nonempty-universal-positive-broken
theorem probability_f13_nonempty_universal_positive_broken : ¬ (∀ {α : Type} (s : List α) (A : α → Bool),
0 < List.countP (fun x => A x || !(A x)) s) :=
by
  intro h
  have hc := h (s := ([] : List Nat)) (A := fun _ : Nat => false)
  simp at hc

-- probability-f14-triple-disjoint-union-proven
theorem probability_f14_triple_disjoint_union_proven : (∀ {α : Type} (s : List α) (A B C : α → Bool),
    (∀ x ∈ s, ¬ (A x = true ∧ B x = true)) →
    (∀ x ∈ s, ¬ (A x = true ∧ C x = true)) →
    (∀ x ∈ s, ¬ (B x = true ∧ C x = true)) →
    List.countP (fun x => A x || B x || C x) s =
      List.countP A s + List.countP B s + List.countP C s) :=
by
  intro α s A B C hAB hAC hBC
  induction s with
  | nil => simp
  | cons x xs ih =>
      rw [List.countP_cons, List.countP_cons, List.countP_cons, List.countP_cons]
      have hxAB : ¬ (A x = true ∧ B x = true) := hAB x (by simp)
      have hxAC : ¬ (A x = true ∧ C x = true) := hAC x (by simp)
      have hxBC : ¬ (B x = true ∧ C x = true) := hBC x (by simp)
      have htsAB : ∀ y ∈ xs, ¬ (A y = true ∧ B y = true) := fun y hy => hAB y (by simp [hy])
      have htsAC : ∀ y ∈ xs, ¬ (A y = true ∧ C y = true) := fun y hy => hAC y (by simp [hy])
      have htsBC : ∀ y ∈ xs, ¬ (B y = true ∧ C y = true) := fun y hy => hBC y (by simp [hy])
      have ih' := ih htsAB htsAC htsBC
      cases ha : A x <;> cases hb : B x <;> cases hc : C x <;>
        simp [ha, hb, hc] at hxAB hxAC hxBC ⊢ <;> grind

-- probability-f14-triple-disjoint-union-broken
theorem probability_f14_triple_disjoint_union_broken : ¬ (∀ {α : Type} (s : List α) (A B C : α → Bool),
    (∀ x ∈ s, ¬ (A x = true ∧ B x = true)) →
    (∀ x ∈ s, ¬ (A x = true ∧ C x = true)) →
List.countP (fun x => A x || B x || C x) s =
      List.countP A s + List.countP B s + List.countP C s) :=
by
  intro h
  have hc := h (s := [0]) (A := fun _ : Nat => false) (B := fun _ : Nat => true) (C := fun _ : Nat => true)
    (by intro x hx; simp) (by intro x hx; simp)
  simp at hc

-- probability-f15-complement-subset-difference-proven
theorem probability_f15_complement_subset_difference_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    (∀ x ∈ s, A x = true → B x = true) →
    List.countP (fun x => !(A x)) s =
      List.countP (fun x => !(B x)) s + List.countP (fun x => B x && !(A x)) s) :=
by
  intro α s A B h
  induction s with
  | nil => simp
  | cons x xs ih =>
      rw [List.countP_cons, List.countP_cons, List.countP_cons]
      have hx : A x = true → B x = true := h x (by simp)
      have hxs : ∀ y ∈ xs, A y = true → B y = true := fun y hy => h y (by simp [hy])
      have ih' := ih hxs
      cases ha : A x <;> cases hb : B x <;> simp [ha, hb] at hx ⊢ <;> grind

-- probability-f15-complement-subset-difference-broken
theorem probability_f15_complement_subset_difference_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
List.countP (fun x => !(A x)) s =
      List.countP (fun x => !(B x)) s + List.countP (fun x => B x && !(A x)) s) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 0) (B := fun x : Nat => x == 1)
  simp at hc

-- probability-f16-replicate-true-count-proven
theorem probability_f16_replicate_true_count_proven : (∀ (n : Nat) (A : Nat → Bool),
    A 0 = true →
    List.countP A (List.replicate n 0) = n) :=
by
  intro n A h
  rw [List.countP_replicate]
  simp [h]

-- probability-f16-replicate-true-count-broken
theorem probability_f16_replicate_true_count_broken : ¬ (∀ (n : Nat) (A : Nat → Bool),
List.countP A (List.replicate n 0) = n) :=
by
  intro h
  have hc := h (n := 3) (A := fun _ : Nat => false)
  simp at hc

-- probability-f17-filter-redundant-when-true-proven
theorem probability_f17_filter_redundant_when_true_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    (∀ x ∈ s, B x = true) →
    List.countP A (List.filter B s) = List.countP A s) :=
by
  intro α s A B h
  rw [List.countP_filter]
  apply List.countP_congr
  intro x hx
  rw [h x hx]
  simp

-- probability-f17-filter-redundant-when-true-broken
theorem probability_f17_filter_redundant_when_true_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
List.countP A (List.filter B s) = List.countP A s) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 1) (B := fun x : Nat => x == 0)
  simp at hc

-- probability-f18-complement-relation-sum-full-proven
theorem probability_f18_complement_relation_sum_full_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    (∀ x ∈ s, A x = !(B x)) →
    List.countP A s + List.countP B s = s.length) :=
by
  intro α s A B h
  induction s with
  | nil => simp
  | cons x xs ih =>
      rw [List.countP_cons, List.countP_cons]
      have hx : A x = !(B x) := h x (by simp)
      have hxs : ∀ y ∈ xs, A y = !(B y) := fun y hy => h y (by simp [hy])
      have ih' := ih hxs
      cases hb : B x <;> simp [hb, hx, Bool.not_false, Bool.not_true] at ih' ⊢ <;> omega

-- probability-f18-complement-relation-sum-full-broken
theorem probability_f18_complement_relation_sum_full_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
List.countP A s + List.countP B s = s.length) :=
by
  intro h
  have hc := h (s := [0, 1, 2]) (A := fun x : Nat => x == 0) (B := fun x : Nat => x == 0)
  simp at hc

-- probability-f19-conditional-equality-transitivity-proven
theorem probability_f19_conditional_equality_transitivity_proven : (∀ {α : Type} (s : List α) (A B C D E F : α → Bool),
    List.countP D s ≠ 0 →
    List.countP (fun x => A x && B x) s * List.countP D s =
      List.countP (fun x => C x && D x) s * List.countP B s →
    List.countP (fun x => C x && D x) s * List.countP F s =
      List.countP (fun x => E x && F x) s * List.countP D s →
    List.countP (fun x => A x && B x) s * List.countP F s =
      List.countP (fun x => E x && F x) s * List.countP B s) :=
by
  intro α s A B C D E F hD h1 h2
  have hdpos : 0 < List.countP D s := Nat.pos_of_ne_zero hD
  apply Nat.mul_right_cancel hdpos
  grind

-- probability-f19-conditional-equality-transitivity-broken
theorem probability_f19_conditional_equality_transitivity_broken : ¬ (∀ {α : Type} (s : List α) (A B C D E F : α → Bool),
List.countP (fun x => A x && B x) s * List.countP D s =
      List.countP (fun x => C x && D x) s * List.countP B s →
    List.countP (fun x => C x && D x) s * List.countP F s =
      List.countP (fun x => E x && F x) s * List.countP D s →
    List.countP (fun x => A x && B x) s * List.countP F s =
      List.countP (fun x => E x && F x) s * List.countP B s) :=
by
  intro h
  have hc := h (s := [0]) (A := fun _ : Nat => false) (B := fun _ : Nat => true)
    (C := fun _ : Nat => false) (D := fun _ : Nat => false)
    (E := fun _ : Nat => true) (F := fun _ : Nat => true) (by simp) (by simp)
  simp at hc

-- probability-f20-total-probability-partition-count-proven
theorem probability_f20_total_probability_partition_count_proven : (∀ {α : Type} (s : List α) (A X Y : α → Bool),
    (∀ x ∈ s, X x = true ∨ Y x = true) →
    (∀ x ∈ s, ¬ (X x = true ∧ Y x = true)) →
    List.countP (fun x => A x && X x) s + List.countP (fun x => A x && Y x) s =
      List.countP A s) :=
by
  intro α s A X Y hcover hdisj
  induction s with
  | nil => simp
  | cons x xs ih =>
      rw [List.countP_cons, List.countP_cons, List.countP_cons]
      have hxc : X x = true ∨ Y x = true := hcover x (by simp)
      have hxd : ¬ (X x = true ∧ Y x = true) := hdisj x (by simp)
      have htsc : ∀ y ∈ xs, X y = true ∨ Y y = true := fun y hy => hcover y (by simp [hy])
      have htsd : ∀ y ∈ xs, ¬ (X y = true ∧ Y y = true) := fun y hy => hdisj y (by simp [hy])
      have ih' := ih htsc htsd
      cases ha : A x <;> cases hx : X x <;> cases hy : Y x <;>
        simp [ha, hx, hy] at hxc hxd ⊢ <;> grind

-- probability-f20-total-probability-partition-count-broken
theorem probability_f20_total_probability_partition_count_broken : ¬ (∀ {α : Type} (s : List α) (A X Y : α → Bool),
    (∀ x ∈ s, X x = true ∨ Y x = true) →
List.countP (fun x => A x && X x) s + List.countP (fun x => A x && Y x) s =
      List.countP A s) :=
by
  intro h
  have hc := h (s := [0]) (A := fun _ : Nat => true) (X := fun _ : Nat => true) (Y := fun _ : Nat => true)
    (by intro x hx; simp)
  simp at hc

-- probability-f21-conditional-disjoint-union-additivity-proven
theorem probability_f21_conditional_disjoint_union_additivity_proven : (∀ {α : Type} (s : List α) (A B C : α → Bool),
    List.countP B s ≠ 0 →
    (∀ x ∈ s, ¬ (A x = true ∧ C x = true)) →
    List.countP (fun x => (A x || C x) && B x) s * List.countP B s =
      (List.countP (fun x => A x && B x) s +
        List.countP (fun x => C x && B x) s) * List.countP B s) :=
by
  intro α s A B C
  have hcount : ∀ (l : List α), (∀ x ∈ l, ¬ (A x = true ∧ C x = true)) →
      List.countP (fun x => (A x || C x) && B x) l =
        List.countP (fun x => A x && B x) l +
          List.countP (fun x => C x && B x) l := by
    intro l hl
    induction l with
    | nil => simp
    | cons x xs ih =>
        rw [List.countP_cons, List.countP_cons, List.countP_cons]
        have hx : ¬ (A x = true ∧ C x = true) := hl x (by simp)
        have hxs : ∀ y ∈ xs, ¬ (A y = true ∧ C y = true) := fun y hy => hl y (by simp [hy])
        have ih' := ih hxs
        cases ha : A x <;> cases hb : B x <;> cases hc : C x <;>
          simp [ha, hb, hc] at hx ⊢ <;> grind
  intro hB hdisj
  rw [hcount s hdisj]

-- probability-f21-conditional-disjoint-union-additivity-broken
theorem probability_f21_conditional_disjoint_union_additivity_broken : ¬ (∀ {α : Type} (s : List α) (A B C : α → Bool),
    List.countP B s ≠ 0 →
List.countP (fun x => (A x || C x) && B x) s * List.countP B s =
      (List.countP (fun x => A x && B x) s +
        List.countP (fun x => C x && B x) s) * List.countP B s) :=
by
  intro h
  have hc := h (s := [0]) (A := fun _ : Nat => true) (B := fun _ : Nat => true) (C := fun _ : Nat => true)
    (by simp)
  simp at hc

-- probability-f22-conditional-sure-event-proven
theorem probability_f22_conditional_sure_event_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    List.countP B s ≠ 0 →
    (∀ x ∈ s, B x = true → A x = true) →
    List.countP (fun x => A x && B x) s * List.countP B s =
      List.countP B s * List.countP B s) :=
by
  intro α s A B
  have hcount : ∀ (l : List α), (∀ x ∈ l, B x = true → A x = true) →
      List.countP (fun x => A x && B x) l = List.countP B l := by
    intro l hl
    induction l with
    | nil => simp
    | cons x xs ih =>
        rw [List.countP_cons, List.countP_cons]
        have hx : B x = true → A x = true := hl x (by simp)
        have hxs : ∀ y ∈ xs, B y = true → A y = true := fun y hy => hl y (by simp [hy])
        have ih' := ih hxs
        cases ha : A x <;> cases hb : B x <;> simp [ha, hb] at hx ⊢ <;> grind
  intro hB himp
  rw [hcount s himp]

-- probability-f22-conditional-sure-event-broken
theorem probability_f22_conditional_sure_event_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
    List.countP B s ≠ 0 →
List.countP (fun x => A x && B x) s * List.countP B s =
      List.countP B s * List.countP B s) :=
by
  intro h
  have hc := h (s := [0]) (A := fun _ : Nat => false) (B := fun _ : Nat => true) (by simp)
  simp at hc

-- probability-f23-conditional-monotonicity-proven
theorem probability_f23_conditional_monotonicity_proven : (∀ {α : Type} (s : List α) (A B C : α → Bool),
    List.countP B s ≠ 0 →
    (∀ x ∈ s, A x = true → C x = true) →
    List.countP (fun x => A x && B x) s * List.countP B s ≤
      List.countP (fun x => C x && B x) s * List.countP B s) :=
by
  intro α s A B C
  have hle : ∀ (l : List α), (∀ x ∈ l, A x = true → C x = true) →
      List.countP (fun x => A x && B x) l ≤
        List.countP (fun x => C x && B x) l := by
    intro l hl
    induction l with
    | nil => simp
    | cons x xs ih =>
        rw [List.countP_cons, List.countP_cons]
        have hx : A x = true → C x = true := hl x (by simp)
        have hxs : ∀ y ∈ xs, A y = true → C y = true := fun y hy => hl y (by simp [hy])
        have ih' := ih hxs
        cases ha : A x <;> cases hb : B x <;> cases hc : C x <;>
          simp [ha, hb, hc] at hx ⊢ <;> grind
  intro hB hsub
  exact Nat.mul_le_mul_right (List.countP B s) (hle s hsub)

-- probability-f23-conditional-monotonicity-broken
theorem probability_f23_conditional_monotonicity_broken : ¬ (∀ {α : Type} (s : List α) (A B C : α → Bool),
    List.countP B s ≠ 0 →
List.countP (fun x => A x && B x) s * List.countP B s ≤
      List.countP (fun x => C x && B x) s * List.countP B s) :=
by
  intro h
  have hc := h (s := [0]) (A := fun _ : Nat => true) (B := fun _ : Nat => true) (C := fun _ : Nat => false)
    (by simp)
  simp at hc

-- probability-f24-bayes-posterior-normalization-proven
theorem probability_f24_bayes_posterior_normalization_proven : (∀ {α : Type} (s : List α) (B X Y : α → Bool),
    (∀ x ∈ s, X x = true ∨ Y x = true) →
    (∀ x ∈ s, ¬ (X x = true ∧ Y x = true)) →
    List.countP B s ≠ 0 →
    List.countP (fun x => B x && X x) s * List.countP B s =
      List.countP (fun x => B x && X x) s *
        (List.countP (fun x => B x && X x) s +
          List.countP (fun x => B x && Y x) s)) :=
by
  intro α s B X Y
  have hsum : ∀ (l : List α), (∀ x ∈ l, X x = true ∨ Y x = true) →
      (∀ x ∈ l, ¬ (X x = true ∧ Y x = true)) →
      List.countP B l =
        List.countP (fun x => B x && X x) l + List.countP (fun x => B x && Y x) l := by
    intro l hcov hdis
    induction l with
    | nil => simp
    | cons x xs ih =>
        rw [List.countP_cons, List.countP_cons, List.countP_cons]
        have hxc : X x = true ∨ Y x = true := hcov x (by simp)
        have hxd : ¬ (X x = true ∧ Y x = true) := hdis x (by simp)
        have htsc : ∀ y ∈ xs, X y = true ∨ Y y = true := fun y hy => hcov y (by simp [hy])
        have htsd : ∀ y ∈ xs, ¬ (X y = true ∧ Y y = true) := fun y hy => hdis y (by simp [hy])
        have ih' := ih htsc htsd
        cases hb : B x <;> cases hx : X x <;> cases hy : Y x <;>
          simp [hb, hx, hy] at hxc hxd ⊢ <;> grind
  intro hcover hdisj hB
  rw [hsum s hcover hdisj]

-- probability-f24-bayes-posterior-normalization-broken
theorem probability_f24_bayes_posterior_normalization_broken : ¬ (∀ {α : Type} (s : List α) (B X Y : α → Bool),
    (∀ x ∈ s, X x = true ∨ Y x = true) →
List.countP B s ≠ 0 →
    List.countP (fun x => B x && X x) s * List.countP B s =
      List.countP (fun x => B x && X x) s *
        (List.countP (fun x => B x && X x) s +
          List.countP (fun x => B x && Y x) s)) :=
by
  intro h
  have hc := h (s := [0]) (B := fun _ : Nat => true) (X := fun _ : Nat => true) (Y := fun _ : Nat => true)
    (by intro x hx; simp) (by simp)
  simp at hc

-- probability-f25-conditional-event-equivalence-proven
theorem probability_f25_conditional_event_equivalence_proven : (∀ {α : Type} (s : List α) (A B C : α → Bool),
    List.countP B s ≠ 0 →
    (∀ x ∈ s, B x = true → A x = C x) →
    List.countP (fun x => A x && B x) s * List.countP B s =
      List.countP (fun x => C x && B x) s * List.countP B s) :=
by
  intro α s A B C hB heq
  have hcount : List.countP (fun x => A x && B x) s =
      List.countP (fun x => C x && B x) s := by
    apply List.countP_congr
    intro x hx
    by_cases hb : B x = true
    · have hxeq := heq x hx hb
      simp [hb, hxeq]
    · have hbf : B x = false := by cases h : B x <;> simp_all
      simp [hbf]
  rw [hcount]

-- probability-f25-conditional-event-equivalence-broken
theorem probability_f25_conditional_event_equivalence_broken : ¬ (∀ {α : Type} (s : List α) (A B C : α → Bool),
    List.countP B s ≠ 0 →
List.countP (fun x => A x && B x) s * List.countP B s =
      List.countP (fun x => C x && B x) s * List.countP B s) :=
by
  intro h
  have hc := h (s := [0]) (A := fun _ : Nat => true) (B := fun _ : Nat => true) (C := fun _ : Nat => false)
    (by simp)
  simp at hc

-- probability-f26-conditional-self-probability-proven
theorem probability_f26_conditional_self_probability_proven : (∀ {α : Type} (s : List α) (B : α → Bool),
    List.countP B s ≠ 0 →
    ((List.countP (fun x => B x && B x) s : Nat) : Rat) /
      ((List.countP B s : Nat) : Rat) = 1) :=
by
  intro α s B hB
  have hcount : List.countP (fun x => B x && B x) s = List.countP B s := by
    apply List.countP_congr
    intro x hx
    cases B x <;> simp
  rw [hcount]
  have hBrat : ((List.countP B s : Nat) : Rat) ≠ 0 := by
    intro hz; exact hB (Rat.natCast_eq_zero_iff.mp hz)
  rw [Rat.div_def]
  exact Rat.mul_inv_cancel _ hBrat

-- probability-f26-conditional-self-probability-broken
theorem probability_f26_conditional_self_probability_broken : ¬ (∀ {α : Type} (s : List α) (B : α → Bool),
((List.countP (fun x => B x && B x) s : Nat) : Rat) /
      ((List.countP B s : Nat) : Rat) = 1) :=
by
  intro h
  have hc := h (s := [0]) (B := fun _ : Nat => false)
  simp [Rat.div_def] at hc

-- probability-f27-conditional-inequality-transitivity-proven
theorem probability_f27_conditional_inequality_transitivity_proven : (∀ {α : Type} (s : List α) (A B C D E F : α → Bool),
    List.countP D s ≠ 0 →
    List.countP (fun x => A x && B x) s * List.countP D s ≤
      List.countP (fun x => C x && D x) s * List.countP B s →
    List.countP (fun x => C x && D x) s * List.countP F s ≤
      List.countP (fun x => E x && F x) s * List.countP D s →
    List.countP (fun x => A x && B x) s * List.countP F s ≤
      List.countP (fun x => E x && F x) s * List.countP B s) :=
by
  intro α s A B C D E F hD h1 h2
  have hdpos : 0 < List.countP D s := Nat.pos_of_ne_zero hD
  have hmul : List.countP (fun x => A x && B x) s * List.countP F s * List.countP D s ≤
      List.countP (fun x => E x && F x) s * List.countP B s * List.countP D s := by
    calc
      List.countP (fun x => A x && B x) s * List.countP F s * List.countP D s
          = (List.countP (fun x => A x && B x) s * List.countP D s) * List.countP F s := by grind
      _ ≤ (List.countP (fun x => C x && D x) s * List.countP B s) * List.countP F s :=
          Nat.mul_le_mul_right (List.countP F s) h1
      _ = List.countP B s * (List.countP (fun x => C x && D x) s * List.countP F s) := by grind
      _ ≤ List.countP B s * (List.countP (fun x => E x && F x) s * List.countP D s) :=
          Nat.mul_le_mul_left (List.countP B s) h2
      _ = List.countP (fun x => E x && F x) s * List.countP B s * List.countP D s := by grind
  exact Nat.le_of_mul_le_mul_right hmul hdpos

-- probability-f27-conditional-inequality-transitivity-broken
theorem probability_f27_conditional_inequality_transitivity_broken : ¬ (∀ {α : Type} (s : List α) (A B C D E F : α → Bool),
List.countP (fun x => A x && B x) s * List.countP D s ≤
      List.countP (fun x => C x && D x) s * List.countP B s →
    List.countP (fun x => C x && D x) s * List.countP F s ≤
      List.countP (fun x => E x && F x) s * List.countP D s →
    List.countP (fun x => A x && B x) s * List.countP F s ≤
      List.countP (fun x => E x && F x) s * List.countP B s) :=
by
  intro h
  have hc := h (s := [0]) (A := fun _ : Nat => true) (B := fun _ : Nat => true)
    (C := fun _ : Nat => false) (D := fun _ : Nat => false) (E := fun _ : Nat => false)
    (F := fun _ : Nat => true) (by simp) (by simp)
  simp at hc

-- probability-f28-sure-conditioning-preserves-ratio-proven
theorem probability_f28_sure_conditioning_preserves_ratio_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    (∀ x ∈ s, B x = true) →
    List.countP (fun x => A x && B x) s * s.length =
      List.countP A s * List.countP B s) :=
by
  intro α s A B hB
  have hBl : List.countP B s = s.length := List.countP_eq_length.mpr hB
  have hAB : List.countP (fun x => A x && B x) s = List.countP A s := by
    apply List.countP_congr
    intro x hx
    rw [hB x hx]
    simp
  rw [hAB, hBl]

-- probability-f28-sure-conditioning-preserves-ratio-broken
theorem probability_f28_sure_conditioning_preserves_ratio_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
List.countP (fun x => A x && B x) s * s.length =
      List.countP A s * List.countP B s) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 0) (B := fun x : Nat => x == 1)
  simp at hc

-- probability-f29-conditional-cross-product-equivalence-proven
theorem probability_f29_conditional_cross_product_equivalence_proven : (∀ {α : Type} (s : List α) (A B C D : α → Bool),
    List.countP B s ≠ 0 →
    List.countP D s ≠ 0 →
    ((((List.countP (fun x => A x && B x) s : Nat) : Rat) /
        ((List.countP B s : Nat) : Rat) =
      ((List.countP (fun x => C x && D x) s : Nat) : Rat) /
        ((List.countP D s : Nat) : Rat)) ↔
    (((List.countP (fun x => A x && B x) s : Nat) : Rat) *
        ((List.countP D s : Nat) : Rat) =
      ((List.countP (fun x => C x && D x) s : Nat) : Rat) *
        ((List.countP B s : Nat) : Rat)))) :=
by
  intro α s A B C D hB hD
  have hBrat : ((List.countP B s : Nat) : Rat) ≠ 0 := by
    intro hz; exact hB (Rat.natCast_eq_zero_iff.mp hz)
  have hDrat : ((List.countP D s : Nat) : Rat) ≠ 0 := by
    intro hz; exact hD (Rat.natCast_eq_zero_iff.mp hz)
  rw [Rat.div_def, Rat.div_def]
  constructor
  · intro h
    have h1 := congrArg (fun t : Rat => t * ((List.countP B s : Nat) : Rat) * ((List.countP D s : Nat) : Rat)) h
    grind
  · intro h
    grind

-- probability-f29-conditional-cross-product-equivalence-broken
theorem probability_f29_conditional_cross_product_equivalence_broken : ¬ (∀ {α : Type} (s : List α) (A B C D : α → Bool),
List.countP D s ≠ 0 →
    ((((List.countP (fun x => A x && B x) s : Nat) : Rat) /
        ((List.countP B s : Nat) : Rat) =
      ((List.countP (fun x => C x && D x) s : Nat) : Rat) /
        ((List.countP D s : Nat) : Rat)) ↔
    (((List.countP (fun x => A x && B x) s : Nat) : Rat) *
        ((List.countP D s : Nat) : Rat) =
      ((List.countP (fun x => C x && D x) s : Nat) : Rat) *
        ((List.countP B s : Nat) : Rat)))) :=
by
  intro h
  have hc := h (s := [0]) (A := fun _ : Nat => false) (B := fun _ : Nat => false)
    (C := fun _ : Nat => true) (D := fun _ : Nat => true) (by simp)
  simp [Rat.div_def] at hc
  have h1 : (1 : Rat)⁻¹ = 1 := Rat.inv_eq_of_mul_eq_one (by simp)
  rw [h1] at hc
  have hne : (0 : Rat) ≠ 1 := by
    intro hz
    have h' : (0 : Nat) = 1 := Rat.natCast_inj.mp hz
    omega
  exact hne hc

-- probability-f30-conditional-complement-rat-proven
theorem probability_f30_conditional_complement_rat_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    List.countP B s ≠ 0 →
    ((List.countP (fun x => B x && !(A x)) s : Nat) : Rat) /
        ((List.countP B s : Nat) : Rat) =
      1 - ((List.countP (fun x => B x && A x) s : Nat) : Rat) /
        ((List.countP B s : Nat) : Rat)) :=
by
  intro α s A B
  have hsum : ∀ (l : List α),
      List.countP (fun x => B x && !(A x)) l +
        List.countP (fun x => B x && A x) l = List.countP B l := by
    intro l
    induction l with
    | nil => simp
    | cons x xs ih =>
        rw [List.countP_cons, List.countP_cons, List.countP_cons]
        cases ha : A x <;> cases hb : B x <;> simp [ha, hb] at ih ⊢ <;> grind
  intro hB
  have hBrat : ((List.countP B s : Nat) : Rat) ≠ 0 := by
    intro hz; exact hB (Rat.natCast_eq_zero_iff.mp hz)
  have hcast : (((List.countP (fun x => B x && !(A x)) s +
      List.countP (fun x => B x && A x) s : Nat) : Rat)) =
      ((List.countP B s : Nat) : Rat) := by
    exact congrArg (fun t : Nat => (t : Rat)) (hsum s)
  rw [Rat.natCast_add] at hcast
  rw [Rat.div_def, Rat.div_def]
  grind

-- probability-f30-conditional-complement-rat-broken
theorem probability_f30_conditional_complement_rat_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
((List.countP (fun x => B x && !(A x)) s : Nat) : Rat) /
        ((List.countP B s : Nat) : Rat) =
      1 - ((List.countP (fun x => B x && A x) s : Nat) : Rat) /
        ((List.countP B s : Nat) : Rat)) :=
by
  intro h
  have hc := h (s := [0]) (A := fun _ : Nat => true) (B := fun _ : Nat => false)
  simp [Rat.div_def] at hc
  rw [Rat.sub_eq_add_neg, Rat.neg_zero, Rat.add_zero] at hc
  have hne : (0 : Rat) ≠ 1 := by
    intro hz
    have h' : (0 : Nat) = 1 := Rat.natCast_inj.mp hz
    omega
  exact hne hc

-- probability-f31-independence-symmetric-proven
theorem probability_f31_independence_symmetric_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    List.countP (fun x => A x && B x) s * s.length =
      List.countP A s * List.countP B s →
    List.countP (fun x => B x && A x) s * s.length =
      List.countP B s * List.countP A s) :=
by
  intro α s A B h
  have hcomm : List.countP (fun x => B x && A x) s =
      List.countP (fun x => A x && B x) s := by
    apply List.countP_congr
    intro x hx
    cases A x <;> cases B x <;> simp
  rw [hcomm, h, Nat.mul_comm]

-- probability-f31-independence-symmetric-broken
theorem probability_f31_independence_symmetric_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
List.countP (fun x => B x && A x) s * s.length =
      List.countP B s * List.countP A s) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 0) (B := fun x : Nat => x == 0)
  simp at hc

-- probability-f32-independence-complement-left-proven
theorem probability_f32_independence_complement_left_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    List.countP (fun x => A x && B x) s * s.length =
      List.countP A s * List.countP B s →
    List.countP (fun x => !(A x) && B x) s * s.length =
      List.countP (fun x => !(A x)) s * List.countP B s) :=
by
  intro α s A B hind
  have split_univ : ∀ (l : List α) (P Q : α → Bool),
      List.countP (fun x => !(P x) && Q x) l + List.countP (fun x => P x && Q x) l =
        List.countP Q l := by
    intro l P Q
    induction l with
    | nil => simp
    | cons x xs ih =>
        rw [List.countP_cons, List.countP_cons, List.countP_cons]
        cases hp : P x <;> cases hq : Q x <;> simp [hp, hq] at ih ⊢ <;> grind
  have not_univ : ∀ (l : List α) (P : α → Bool),
      List.countP (fun x => !(P x)) l + List.countP P l = l.length := by
    intro l P
    induction l with
    | nil => simp
    | cons x xs ih =>
        rw [List.countP_cons, List.countP_cons]
        cases hp : P x <;> simp [hp] at ih ⊢ <;> grind
  have hsplit := split_univ s A B
  have hnot := not_univ s A
  have h1 : List.countP (fun x => !(A x) && B x) s * s.length +
      List.countP A s * List.countP B s = List.countP B s * s.length := by
    rw [← hind]
    rw [← Nat.add_mul, hsplit]
  have h2 : List.countP (fun x => !(A x)) s * List.countP B s +
      List.countP A s * List.countP B s = List.countP B s * s.length := by
    rw [← Nat.add_mul, hnot, Nat.mul_comm]
  exact Nat.add_right_cancel (h1.trans h2.symm)

-- probability-f32-independence-complement-left-broken
theorem probability_f32_independence_complement_left_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
List.countP (fun x => !(A x) && B x) s * s.length =
      List.countP (fun x => !(A x)) s * List.countP B s) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 0) (B := fun x : Nat => x == 0)
  simp at hc

-- probability-f33-independence-complement-both-proven
theorem probability_f33_independence_complement_both_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    List.countP (fun x => A x && B x) s * s.length =
      List.countP A s * List.countP B s →
    List.countP (fun x => !(A x) && !(B x)) s * s.length =
      List.countP (fun x => !(A x)) s * List.countP (fun x => !(B x)) s) :=
by
  intro α s A B hind
  have split_univ : ∀ (l : List α) (P Q : α → Bool),
      List.countP (fun x => !(P x) && Q x) l + List.countP (fun x => P x && Q x) l =
        List.countP Q l := by
    intro l P Q
    induction l with
    | nil => simp
    | cons x xs ih =>
        rw [List.countP_cons, List.countP_cons, List.countP_cons]
        cases hp : P x <;> cases hq : Q x <;> simp [hp, hq] at ih ⊢ <;> grind
  have not_univ : ∀ (l : List α) (P : α → Bool),
      List.countP (fun x => !(P x)) l + List.countP P l = l.length := by
    intro l P
    induction l with
    | nil => simp
    | cons x xs ih =>
        rw [List.countP_cons, List.countP_cons]
        cases hp : P x <;> simp [hp] at ih ⊢ <;> grind
  have hswap : ∀ (P Q : α → Bool),
      List.countP (fun x => P x && Q x) s * s.length =
        List.countP P s * List.countP Q s →
      List.countP (fun x => Q x && P x) s * s.length =
        List.countP Q s * List.countP P s := by
    intro P Q h
    have hcomm : List.countP (fun x => Q x && P x) s =
        List.countP (fun x => P x && Q x) s := by
      apply List.countP_congr
      intro x hx
      cases P x <;> cases Q x <;> simp
    rw [hcomm, h, Nat.mul_comm]
  have hcompLeft : ∀ (P Q : α → Bool),
      List.countP (fun x => P x && Q x) s * s.length =
        List.countP P s * List.countP Q s →
      List.countP (fun x => !(P x) && Q x) s * s.length =
        List.countP (fun x => !(P x)) s * List.countP Q s := by
    intro P Q h
    have hsplit := split_univ s P Q
    have hnot := not_univ s P
    have h1 : List.countP (fun x => !(P x) && Q x) s * s.length +
        List.countP P s * List.countP Q s = List.countP Q s * s.length := by
      rw [← h]
      rw [← Nat.add_mul, hsplit]
    have h2 : List.countP (fun x => !(P x)) s * List.countP Q s +
        List.countP P s * List.countP Q s = List.countP Q s * s.length := by
      rw [← Nat.add_mul, hnot, Nat.mul_comm]
    exact Nat.add_right_cancel (h1.trans h2.symm)
  have h1 := hcompLeft A B hind
  have h2 := hswap (fun x => !(A x)) B h1
  have h3 := hcompLeft B (fun x => !(A x)) h2
  exact hswap (fun x => !(B x)) (fun x => !(A x)) h3

-- probability-f33-independence-complement-both-broken
theorem probability_f33_independence_complement_both_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
List.countP (fun x => !(A x) && !(B x)) s * s.length =
      List.countP (fun x => !(A x)) s * List.countP (fun x => !(B x)) s) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 0) (B := fun x : Nat => x == 0)
  simp at hc

-- probability-f34-independence-union-formula-proven
theorem probability_f34_independence_union_formula_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    List.countP (fun x => A x && B x) s * s.length =
      List.countP A s * List.countP B s →
    List.countP (fun x => A x || B x) s * s.length +
      List.countP A s * List.countP B s =
    (List.countP A s + List.countP B s) * s.length) :=
by
  intro α s A B hind
  have hinc_univ : ∀ (l : List α),
      List.countP (fun x => A x || B x) l +
        List.countP (fun x => A x && B x) l =
        List.countP A l + List.countP B l := by
    intro l
    induction l with
    | nil => simp
    | cons x xs ih =>
        rw [List.countP_cons, List.countP_cons, List.countP_cons, List.countP_cons]
        cases ha : A x <;> cases hb : B x <;> simp [ha, hb] at ih ⊢ <;> grind
  have hmul := congrArg (fun t => t * s.length) (hinc_univ s)
  rw [Nat.add_mul] at hmul
  rw [hind] at hmul
  exact hmul

-- probability-f34-independence-union-formula-broken
theorem probability_f34_independence_union_formula_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
List.countP (fun x => A x || B x) s * s.length +
      List.countP A s * List.countP B s =
    (List.countP A s + List.countP B s) * s.length) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 0) (B := fun x : Nat => x == 0)
  simp at hc

-- probability-f35-independent-disjoint-trivial-proven
theorem probability_f35_independent_disjoint_trivial_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    (∀ x ∈ s, ¬ (A x = true ∧ B x = true)) →
    List.countP (fun x => A x && B x) s * s.length =
      List.countP A s * List.countP B s →
    List.countP A s = 0 ∨ List.countP B s = 0) :=
by
  intro α s A B hdisj hind
  have hzero : List.countP (fun x => A x && B x) s = 0 := by
    rw [List.countP_eq_zero]
    intro x hx hxab
    have hxab' : A x = true ∧ B x = true := by simpa using hxab
    exact hdisj x hx hxab'
  have hprod : List.countP A s * List.countP B s = 0 := by
    rw [← hind, hzero, Nat.zero_mul]
  exact Nat.mul_eq_zero.mp hprod

-- probability-f35-independent-disjoint-trivial-broken
theorem probability_f35_independent_disjoint_trivial_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
List.countP (fun x => A x && B x) s * s.length =
      List.countP A s * List.countP B s →
    List.countP A s = 0 ∨ List.countP B s = 0) :=
by
  intro h
  have hc := h (s := [0, 1, 2, 3]) (A := fun x : Nat => x == 0 || x == 1)
    (B := fun x : Nat => x == 0 || x == 2) (by simp)
  simp at hc

-- probability-f36-conditional-independence-symmetric-proven
theorem probability_f36_conditional_independence_symmetric_proven : (∀ {α : Type} (s : List α) (A B C : α → Bool),
    List.countP (fun x => A x && C x && B x) s * List.countP B s =
      List.countP (fun x => A x && B x) s * List.countP (fun x => C x && B x) s →
    List.countP (fun x => C x && A x && B x) s * List.countP B s =
      List.countP (fun x => C x && B x) s * List.countP (fun x => A x && B x) s) :=
by
  intro α s A B C h
  have hcomm : List.countP (fun x => C x && A x && B x) s =
      List.countP (fun x => A x && C x && B x) s := by
    apply List.countP_congr
    intro x hx
    cases A x <;> cases B x <;> cases C x <;> simp
  rw [hcomm, h, Nat.mul_comm]

-- probability-f36-conditional-independence-symmetric-broken
theorem probability_f36_conditional_independence_symmetric_broken : ¬ (∀ {α : Type} (s : List α) (A B C : α → Bool),
List.countP (fun x => C x && A x && B x) s * List.countP B s =
      List.countP (fun x => C x && B x) s * List.countP (fun x => A x && B x) s) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x => x == 0) (B := fun _ : Nat => true) (C := fun x => x == 0)
  simp at hc

-- probability-f37-conditional-independence-complement-left-proven
theorem probability_f37_conditional_independence_complement_left_proven : (∀ {α : Type} (s : List α) (A B C : α → Bool),
    List.countP (fun x => A x && C x && B x) s * List.countP B s =
      List.countP (fun x => A x && B x) s * List.countP (fun x => C x && B x) s →
    List.countP (fun x => !(A x) && C x && B x) s * List.countP B s =
      List.countP (fun x => !(A x) && B x) s * List.countP (fun x => C x && B x) s) :=
by
  intro α s A B C hci
  have hsplit1 : List.countP (fun x => !(A x) && C x && B x) s +
      List.countP (fun x => A x && C x && B x) s =
      List.countP (fun x => C x && B x) s := by
    have huniv : ∀ (l : List α),
        List.countP (fun x => !(A x) && C x && B x) l +
          List.countP (fun x => A x && C x && B x) l =
          List.countP (fun x => C x && B x) l := by
      intro l
      induction l with
      | nil => simp
      | cons x xs ih =>
          rw [List.countP_cons, List.countP_cons, List.countP_cons]
          cases ha : A x <;> cases hb : B x <;> cases hc : C x <;>
            simp [ha, hb, hc] at ih ⊢ <;> grind
    exact huniv s
  have hsplit2 : List.countP (fun x => !(A x) && B x) s +
      List.countP (fun x => A x && B x) s =
      List.countP B s := by
    have huniv : ∀ (l : List α),
        List.countP (fun x => !(A x) && B x) l +
          List.countP (fun x => A x && B x) l =
          List.countP B l := by
      intro l
      induction l with
      | nil => simp
      | cons x xs ih =>
          rw [List.countP_cons, List.countP_cons, List.countP_cons]
          cases ha : A x <;> cases hb : B x <;> cases hc : C x <;>
            simp [ha, hb, hc] at ih ⊢ <;> grind
    exact huniv s
  have h1 : List.countP (fun x => !(A x) && C x && B x) s * List.countP B s +
      List.countP (fun x => A x && C x && B x) s * List.countP B s =
      List.countP (fun x => C x && B x) s * List.countP B s := by
    rw [← Nat.add_mul, hsplit1]
  have h2 : List.countP (fun x => !(A x) && B x) s * List.countP (fun x => C x && B x) s +
      List.countP (fun x => A x && B x) s * List.countP (fun x => C x && B x) s =
      List.countP (fun x => C x && B x) s * List.countP B s := by
    rw [← Nat.add_mul, hsplit2, Nat.mul_comm]
  rw [hci] at h1
  exact Nat.add_right_cancel (h1.trans h2.symm)

-- probability-f37-conditional-independence-complement-left-broken
theorem probability_f37_conditional_independence_complement_left_broken : ¬ (∀ {α : Type} (s : List α) (A B C : α → Bool),
List.countP (fun x => !(A x) && C x && B x) s * List.countP B s =
      List.countP (fun x => !(A x) && B x) s * List.countP (fun x => C x && B x) s) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x => x == 0) (B := fun _ : Nat => true) (C := fun x => x == 0)
  simp at hc

-- probability-f38-conditional-independence-product-rat-proven
theorem probability_f38_conditional_independence_product_rat_proven : (∀ {α : Type} (s : List α) (A B C : α → Bool),
    List.countP B s ≠ 0 →
    List.countP (fun x => A x && C x && B x) s * List.countP B s =
      List.countP (fun x => A x && B x) s * List.countP (fun x => C x && B x) s →
    ((List.countP (fun x => A x && C x && B x) s : Nat) : Rat) /
      ((List.countP B s : Nat) : Rat) =
    (((List.countP (fun x => A x && B x) s : Nat) : Rat) /
      ((List.countP B s : Nat) : Rat)) *
    (((List.countP (fun x => C x && B x) s : Nat) : Rat) /
      ((List.countP B s : Nat) : Rat))) :=
by
  intro α s A B C hB hci
  have hBrat : ((List.countP B s : Nat) : Rat) ≠ 0 := by
    intro hz; exact hB (Rat.natCast_eq_zero_iff.mp hz)
  have hciRat : ((List.countP (fun x => A x && C x && B x) s : Nat) : Rat) *
      ((List.countP B s : Nat) : Rat) =
      ((List.countP (fun x => A x && B x) s : Nat) : Rat) *
        ((List.countP (fun x => C x && B x) s : Nat) : Rat) := by
    have hcast := congrArg (fun t : Nat => (t : Rat)) hci
    rw [Rat.natCast_mul, Rat.natCast_mul] at hcast
    exact hcast
  rw [Rat.div_def, Rat.div_def, Rat.div_def]
  grind

-- probability-f38-conditional-independence-product-rat-broken
theorem probability_f38_conditional_independence_product_rat_broken : ¬ (∀ {α : Type} (s : List α) (A B C : α → Bool),
    List.countP B s ≠ 0 →
((List.countP (fun x => A x && C x && B x) s : Nat) : Rat) /
      ((List.countP B s : Nat) : Rat) =
    (((List.countP (fun x => A x && B x) s : Nat) : Rat) /
      ((List.countP B s : Nat) : Rat)) *
    (((List.countP (fun x => C x && B x) s : Nat) : Rat) /
      ((List.countP B s : Nat) : Rat))) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 0) (B := fun _ : Nat => true)
    (C := fun x : Nat => x == 0) (by simp)
  simp [Rat.div_def] at hc
  have htwo : (2 : Rat) ≠ 0 := by
    intro hz
    have h' : (2 : Nat) = 0 := Rat.natCast_inj.mp hz
    omega
  have hmul := congrArg (fun t : Rat => (2 : Rat) * t) hc
  rw [Rat.mul_inv_cancel 2 htwo] at hmul
  rw [← Rat.mul_assoc, Rat.mul_inv_cancel 2 htwo, Rat.one_mul] at hmul
  have hmul2 := congrArg (fun t : Rat => (2 : Rat) * t) hmul
  rw [Rat.mul_inv_cancel 2 htwo, Rat.mul_one] at hmul2
  have hne : (2 : Rat) ≠ 1 := by
    intro hz
    have h' : (2 : Nat) = 1 := Rat.natCast_inj.mp hz
    omega
  exact hne hmul2

-- probability-f39-sure-event-independent-proven
theorem probability_f39_sure_event_independent_proven : (∀ {α : Type} (s : List α) (A C : α → Bool),
    (∀ x ∈ s, C x = true) →
    List.countP (fun x => A x && C x) s * s.length =
      List.countP A s * List.countP C s) :=
by
  intro α s A C hC
  have hCl : List.countP C s = s.length := List.countP_eq_length.mpr hC
  have hAC : List.countP (fun x => A x && C x) s = List.countP A s := by
    apply List.countP_congr
    intro x hx
    rw [hC x hx]
    simp
  rw [hAC, hCl]

-- probability-f39-sure-event-independent-broken
theorem probability_f39_sure_event_independent_broken : ¬ (∀ {α : Type} (s : List α) (A C : α → Bool),
List.countP (fun x => A x && C x) s * s.length =
      List.countP A s * List.countP C s) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 0) (C := fun x : Nat => x == 0)
  simp at hc

-- probability-f40-zero-event-independent-proven
theorem probability_f40_zero_event_independent_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    List.countP A s = 0 →
    List.countP B s ≠ 0 →
    List.countP (fun x => A x && B x) s * s.length =
      List.countP A s * List.countP B s) :=
by
  intro α s A B hA hB
  have hAB : List.countP (fun x => A x && B x) s = 0 := by
    rw [List.countP_eq_zero]
    intro x hx hxab
    have hxab' : A x = true ∧ B x = true := by simpa using hxab
    have hxa := List.countP_eq_zero.mp hA x hx
    exact hxa hxab'.1
  rw [hAB, hA]
  simp

-- probability-f40-zero-event-independent-broken
theorem probability_f40_zero_event_independent_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
List.countP B s ≠ 0 →
    List.countP (fun x => A x && B x) s * s.length =
      List.countP A s * List.countP B s) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 0) (B := fun x : Nat => x == 0) (by simp)
  simp at hc

-- probability-f41-self-independence-trivial-proven
theorem probability_f41_self_independence_trivial_proven : (∀ {α : Type} (s : List α) (A : α → Bool),
    List.countP (fun x => A x && A x) s * s.length =
      List.countP A s * List.countP A s →
    List.countP A s = 0 ∨ List.countP A s = s.length) :=
by
  intro α s A hind
  have hAA : List.countP (fun x => A x && A x) s = List.countP A s := by
    apply List.countP_congr
    intro x hx
    cases A x <;> simp
  rw [hAA] at hind
  by_cases hzero : List.countP A s = 0
  · exact Or.inl hzero
  · right
    have hpos : 0 < List.countP A s := Nat.pos_of_ne_zero hzero
    exact (Nat.mul_left_cancel hpos hind).symm

-- probability-f41-self-independence-trivial-broken
theorem probability_f41_self_independence_trivial_broken : ¬ (∀ {α : Type} (s : List α) (A : α → Bool),
List.countP A s = 0 ∨ List.countP A s = s.length) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 0)
  simp at hc

-- probability-f42-total-probability-rat-proven
theorem probability_f42_total_probability_rat_proven : (∀ {α : Type} (s : List α) (B X Y : α → Bool),
    (∀ x ∈ s, X x = true ∨ Y x = true) →
    (∀ x ∈ s, ¬ (X x = true ∧ Y x = true)) →
    s.length ≠ 0 →
    ((List.countP B s : Nat) : Rat) / ((s.length : Nat) : Rat) =
      ((List.countP (fun x => B x && X x) s : Nat) : Rat) / ((s.length : Nat) : Rat) +
      ((List.countP (fun x => B x && Y x) s : Nat) : Rat) / ((s.length : Nat) : Rat)) :=
by
  intro α s B X Y
  have hsum : ∀ (l : List α), (∀ x ∈ l, X x = true ∨ Y x = true) →
      (∀ x ∈ l, ¬ (X x = true ∧ Y x = true)) →
      List.countP B l =
        List.countP (fun x => B x && X x) l + List.countP (fun x => B x && Y x) l := by
    intro l hcov hdis
    induction l with
    | nil => simp
    | cons x xs ih =>
        rw [List.countP_cons, List.countP_cons, List.countP_cons]
        have hxc : X x = true ∨ Y x = true := hcov x (by simp)
        have hxd : ¬ (X x = true ∧ Y x = true) := hdis x (by simp)
        have htsc : ∀ y ∈ xs, X y = true ∨ Y y = true := fun y hy => hcov y (by simp [hy])
        have htsd : ∀ y ∈ xs, ¬ (X y = true ∧ Y y = true) := fun y hy => hdis y (by simp [hy])
        have ih' := ih htsc htsd
        cases hb : B x <;> cases hx : X x <;> cases hy : Y x <;>
          simp [hb, hx, hy] at hxc hxd ⊢ <;> grind
  intro hcover hdisj hL
  have hLrat : ((s.length : Nat) : Rat) ≠ 0 := by
    intro hz; exact hL (Rat.natCast_eq_zero_iff.mp hz)
  rw [hsum s hcover hdisj]
  rw [Rat.natCast_add, Rat.div_def, Rat.div_def, Rat.div_def]
  grind

-- probability-f42-total-probability-rat-broken
theorem probability_f42_total_probability_rat_broken : ¬ (∀ {α : Type} (s : List α) (B X Y : α → Bool),
    (∀ x ∈ s, X x = true ∨ Y x = true) →
s.length ≠ 0 →
    ((List.countP B s : Nat) : Rat) / ((s.length : Nat) : Rat) =
      ((List.countP (fun x => B x && X x) s : Nat) : Rat) / ((s.length : Nat) : Rat) +
      ((List.countP (fun x => B x && Y x) s : Nat) : Rat) / ((s.length : Nat) : Rat)) :=
by
  intro h
  have hc := h (s := [0, 1]) (B := fun _ : Nat => true) (X := fun _ : Nat => true)
    (Y := fun _ : Nat => true) (by intro x hx; simp) (by simp)
  simp [Rat.div_def] at hc
  have htwo : (2 : Rat) ≠ 0 := by
    intro hz
    have h' : (2 : Nat) = 0 := Rat.natCast_inj.mp hz
    omega
  rw [Rat.mul_inv_cancel 2 htwo] at hc
  have h12 : (1 : Rat) + 1 = 2 := by
    change ((1 : Nat) : Rat) + ((1 : Nat) : Rat) = ((2 : Nat) : Rat)
    rw [← Rat.natCast_add]
  rw [h12] at hc
  have hne : (1 : Rat) ≠ 2 := by
    intro hz
    have h' : (1 : Nat) = 2 := Rat.natCast_inj.mp hz
    omega
  exact hne hc

-- probability-f43-range-even-count-proven
theorem probability_f43_range_even_count_proven : (∀ n k : Nat, n = 2 * k →
    List.countP (fun x : Nat => x % 2 == 0) (List.range n) = k) :=
by
  intro n k hnk
  subst n
  induction k with
  | zero => simp
  | succ k ih =>
      have hstep : 2 * (k + 1) = (2 * k + 1) + 1 := by omega
      rw [hstep, List.range_succ, List.range_succ]
      rw [List.countP_append, List.countP_append, ih]
      simp

-- probability-f43-range-even-count-broken
theorem probability_f43_range_even_count_broken : ¬ (∀ n k : Nat, List.countP (fun x : Nat => x % 2 == 0) (List.range n) = k) :=
by
  intro h
  have hc := h 3 1
  have hval : List.countP (fun x : Nat => x % 2 == 0) (List.range 3) = 2 := by decide
  rw [hval] at hc
  simp at hc

-- probability-f44-finrange-zero-singleton-proven
theorem probability_f44_finrange_zero_singleton_proven : (∀ n : Nat, 0 < n →
    List.countP (fun x : Fin n => x.val == 0) (List.finRange n) = 1) :=
by
  intro n hn
  cases n with
  | zero => omega
  | succ m =>
      rw [List.finRange_succ, List.countP_cons]
      have hzero : List.countP (fun x : Fin (m + 1) => x.val == 0)
          (List.map Fin.succ (List.finRange m)) = 0 := by
        rw [List.countP_eq_zero]
        intro y hy hyb
        rcases List.mem_map.mp hy with ⟨z, hz, rfl⟩
        have hv : ((Fin.succ z).val == 0) = true := hyb
        simp at hv
      rw [hzero]
      simp

-- probability-f44-finrange-zero-singleton-broken
theorem probability_f44_finrange_zero_singleton_broken : ¬ (∀ n : Nat, List.countP (fun x : Fin n => x.val == 0) (List.finRange n) = 1) :=
by
  intro h
  have hc := h 0
  simp at hc

-- probability-f45-range-prefix-event-count-proven
theorem probability_f45_range_prefix_event_count_proven : (∀ n k : Nat, k = n →
    List.countP (fun x : Nat => decide (x < k)) (List.range n) = k) :=
by
  intro n k hkn
  subst k
  have hcount : List.countP (fun x : Nat => decide (x < n)) (List.range n) =
      (List.range n).length := by
    apply List.countP_eq_length.mpr
    intro x hx
    have hxlt : x < n := List.mem_range.mp hx
    simp [hxlt]
  simpa using hcount

-- probability-f45-range-prefix-event-count-broken
theorem probability_f45_range_prefix_event_count_broken : ¬ (∀ n k : Nat, List.countP (fun x : Nat => decide (x < k)) (List.range n) = k) :=
by
  intro h
  have hc := h 1 2
  simp at hc

-- probability-f46-mixture-conditional-union-proven
theorem probability_f46_mixture_conditional_union_proven : (∀ {α : Type} (s : List α) (A B C : α → Bool),
    (∀ x ∈ s, ¬ (B x = true ∧ C x = true)) →
    List.countP (fun x => A x && (B x || C x)) s *
        (List.countP B s + List.countP C s) =
      (List.countP (fun x => A x && B x) s +
        List.countP (fun x => A x && C x) s) *
        (List.countP B s + List.countP C s)) :=
by
  intro α s A B C
  have hdist_univ : ∀ (l : List α), (∀ x ∈ l, ¬ (B x = true ∧ C x = true)) →
      List.countP (fun x => A x && (B x || C x)) l =
        List.countP (fun x => A x && B x) l +
          List.countP (fun x => A x && C x) l := by
    intro l hl
    induction l with
    | nil => simp
    | cons x xs ih =>
        rw [List.countP_cons, List.countP_cons, List.countP_cons]
        have hx : ¬ (B x = true ∧ C x = true) := hl x (by simp)
        have hxs : ∀ y ∈ xs, ¬ (B y = true ∧ C y = true) := fun y hy => hl y (by simp [hy])
        have ih' := ih hxs
        cases ha : A x <;> cases hb : B x <;> cases hc : C x <;>
          simp [ha, hb, hc] at hx ⊢ <;> grind
  intro hdisj
  rw [hdist_univ s hdisj]

-- probability-f46-mixture-conditional-union-broken
theorem probability_f46_mixture_conditional_union_broken : ¬ (∀ {α : Type} (s : List α) (A B C : α → Bool),
List.countP (fun x => A x && (B x || C x)) s *
        (List.countP B s + List.countP C s) =
      (List.countP (fun x => A x && B x) s +
        List.countP (fun x => A x && C x) s) *
        (List.countP B s + List.countP C s)) :=
by
  intro h
  have hc := h (s := [0]) (A := fun _ : Nat => true) (B := fun _ : Nat => true) (C := fun _ : Nat => true)
  simp at hc

-- probability-f47-union-zero-both-zero-proven
theorem probability_f47_union_zero_both_zero_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    List.countP (fun x => A x || B x) s = 0 →
    List.countP A s = 0 ∧ List.countP B s = 0) :=
by
  intro α s A B h
  constructor
  · rw [List.countP_eq_zero]
    intro x hx hxa
    have hu := List.countP_eq_zero.mp h x hx
    apply hu
    simp [hxa]
  · rw [List.countP_eq_zero]
    intro x hx hxb
    have hu := List.countP_eq_zero.mp h x hx
    apply hu
    simp [hxb]

-- probability-f47-union-zero-both-zero-broken
theorem probability_f47_union_zero_both_zero_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
    List.countP A s = 0 ∧ List.countP B s = 0) :=
by
  intro h
  have hc := h (s := [0]) (A := fun _ : Nat => true) (B := fun _ : Nat => false)
  simp at hc

-- probability-f48-intersection-full-both-full-proven
theorem probability_f48_intersection_full_both_full_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    List.countP (fun x => A x && B x) s = s.length →
    List.countP A s = s.length ∧ List.countP B s = s.length) :=
by
  intro α s A B h
  have hall := List.countP_eq_length.mp h
  constructor
  · apply List.countP_eq_length.mpr
    intro x hx
    have hxab : A x = true ∧ B x = true := by simpa using hall x hx
    exact hxab.1
  · apply List.countP_eq_length.mpr
    intro x hx
    have hxab : A x = true ∧ B x = true := by simpa using hall x hx
    exact hxab.2

-- probability-f48-intersection-full-both-full-broken
theorem probability_f48_intersection_full_both_full_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
    List.countP A s = s.length ∧ List.countP B s = s.length) :=
by
  intro h
  have hc := h (s := [0]) (A := fun _ : Nat => true) (B := fun _ : Nat => false)
  simp at hc

-- probability-f49-union-full-cover-proven
theorem probability_f49_union_full_cover_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    List.countP (fun x => A x || B x) s = s.length →
    ∀ x ∈ s, A x = true ∨ B x = true) :=
by
  intro α s A B h x hx
  have hux := List.countP_eq_length.mp h x hx
  simpa using hux

-- probability-f49-union-full-cover-broken
theorem probability_f49_union_full_cover_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
    ∀ x ∈ s, A x = true ∨ B x = true) :=
by
  intro h
  have hc := h (s := [0]) (A := fun _ : Nat => false) (B := fun _ : Nat => false) 0 (by simp)
  simp at hc

-- probability-f50-subset-conditional-ratio-rat-proven
theorem probability_f50_subset_conditional_ratio_rat_proven : (∀ {α : Type} (s : List α) (A B : α → Bool),
    (∀ x ∈ s, A x = true → B x = true) →
    List.countP B s ≠ 0 →
    s.length ≠ 0 →
    ((List.countP (fun x => A x && B x) s : Nat) : Rat) /
        ((List.countP B s : Nat) : Rat) =
      (((List.countP A s : Nat) : Rat) / ((s.length : Nat) : Rat)) /
        (((List.countP B s : Nat) : Rat) / ((s.length : Nat) : Rat))) :=
by
  intro α s A B
  have hABuniv : ∀ (l : List α), (∀ x ∈ l, A x = true → B x = true) →
      List.countP (fun x => A x && B x) l = List.countP A l := by
    intro l hl
    induction l with
    | nil => simp
    | cons x xs ih =>
        rw [List.countP_cons, List.countP_cons]
        have hx : A x = true → B x = true := hl x (by simp)
        have hxs : ∀ y ∈ xs, A y = true → B y = true := fun y hy => hl y (by simp [hy])
        have ih' := ih hxs
        cases ha : A x <;> cases hb : B x <;> simp [ha, hb] at hx ⊢ <;> grind
  intro hsub hB hL
  have hAB := hABuniv s hsub
  have hBrat : ((List.countP B s : Nat) : Rat) ≠ 0 := by
    intro hz; exact hB (Rat.natCast_eq_zero_iff.mp hz)
  have hLrat : ((s.length : Nat) : Rat) ≠ 0 := by
    intro hz; exact hL (Rat.natCast_eq_zero_iff.mp hz)
  rw [hAB, Rat.div_def, Rat.div_def, Rat.div_def]
  grind

-- probability-f50-subset-conditional-ratio-rat-broken
theorem probability_f50_subset_conditional_ratio_rat_broken : ¬ (∀ {α : Type} (s : List α) (A B : α → Bool),
List.countP B s ≠ 0 →
    s.length ≠ 0 →
    ((List.countP (fun x => A x && B x) s : Nat) : Rat) /
        ((List.countP B s : Nat) : Rat) =
      (((List.countP A s : Nat) : Rat) / ((s.length : Nat) : Rat)) /
        (((List.countP B s : Nat) : Rat) / ((s.length : Nat) : Rat))) :=
by
  intro h
  have hc := h (s := [0, 1]) (A := fun x : Nat => x == 0) (B := fun x : Nat => x == 1) (by simp) (by simp)
  simp [Rat.div_def] at hc
  have htwo : (2 : Rat) ≠ 0 := by
    intro hz
    have h' : (2 : Nat) = 0 := Rat.natCast_inj.mp hz
    omega
  rw [Rat.inv_inv] at hc
  rw [Rat.inv_mul_cancel 2 htwo] at hc
  have hne : (0 : Rat) ≠ 1 := by
    intro hz
    have h' : (0 : Nat) = 1 := Rat.natCast_inj.mp hz
    omega
  exact hne hc
