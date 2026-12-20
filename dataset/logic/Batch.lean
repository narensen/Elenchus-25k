theorem logic_001 : ∀ P Q R : Prop, (P → Q) → (Q → R) → P → R := by intro P Q R hpq hqr hp; exact hqr (hpq hp)
#print axioms logic_001

theorem logic_002 : ¬ (∀ P Q R : Prop, (P → Q) → P → R) := by intro h; exact h True True False (fun _ => True.intro) True.intro
#print axioms logic_002

theorem logic_003 : ∀ P Q : Prop, (P ↔ Q) → (¬ Q ↔ ¬ P) := by intro P Q h; exact ⟨fun hnq hp => hnq (h.mp hp), fun hnp hq => hnp (h.mpr hq)⟩
#print axioms logic_003

theorem logic_004 : ¬ (∀ P Q : Prop, (¬ Q ↔ ¬ P)) := by intro h; exact (h True False).mp (fun hf => hf) True.intro
#print axioms logic_004

theorem logic_005 : ∀ P Q : Prop, (P → Q) → ¬ Q → ¬ P := by intro P Q hpq hnq hp; exact hnq (hpq hp)
#print axioms logic_005

theorem logic_006 : ¬ (∀ P Q : Prop, ¬ Q → ¬ P) := by intro h; exact h True False (fun hf => hf) True.intro
#print axioms logic_006

theorem logic_007 : ∀ P Q : Prop, (P ∨ Q) → ¬ P → Q := by intro P Q hpq hnp; rcases hpq with hp | hq; exact False.elim (hnp hp); exact hq
#print axioms logic_007

theorem logic_008 : ¬ (∀ P Q : Prop, ¬ P → Q) := by intro h; exact h False False (fun hf => hf)
#print axioms logic_008

theorem logic_009 : ∀ P Q R : Prop, (P → R) → (Q → R) → (P ∨ Q) → R := by intro P Q R hpr hqr hpq; rcases hpq with hp | hq; exact hpr hp; exact hqr hq
#print axioms logic_009

theorem logic_010 : ¬ (∀ P Q R : Prop, (P → R) → (Q → R) → R) := by intro h; exact h False False False (fun hf => hf) (fun hf => hf)
#print axioms logic_010

theorem logic_011 : ∀ P Q : Prop, ¬ (P ∧ Q) → ¬ P ∨ ¬ Q := by
  intro P Q hn
  by_cases hp : P
  · exact Or.inr (fun hq => hn ⟨hp, hq⟩)
  · exact Or.inl hp
#print axioms logic_011

theorem logic_012 : ¬ (∀ P Q : Prop, ¬ P ∨ ¬ Q) := by intro h; rcases h True True with hp | hq; exact hp True.intro; exact hq True.intro
#print axioms logic_012

theorem logic_013 : ∀ P Q : Prop, (¬ P ∨ ¬ Q) → ¬ (P ∧ Q) := by intro P Q h hpq; rcases h with hnp | hnq; exact hnp hpq.1; exact hnq hpq.2
#print axioms logic_013

theorem logic_014 : ¬ (∀ P Q : Prop, ¬ (P ∧ Q)) := by intro h; exact h True True ⟨True.intro, True.intro⟩
#print axioms logic_014

theorem logic_015 : ∀ P Q : Prop, (P → Q) → (¬ P → Q) → Q := by intro P Q hpq hnpq; by_cases hp : P; exact hpq hp; exact hnpq hp
#print axioms logic_015

theorem logic_016 : ¬ (∀ P Q : Prop, (¬ P → Q) → Q) := by intro h; exact h True False (fun hnp => hnp True.intro)
#print axioms logic_016

theorem logic_017 : ∀ P Q : Prop, (P → Q) → (P → ¬ Q) → ¬ P := by intro P Q hpq hpnq hp; exact hpnq hp (hpq hp)
#print axioms logic_017

theorem logic_018 : ¬ (∀ P Q : Prop, (P → ¬ Q) → ¬ P) := by intro h; exact h True False (fun _ hf => hf) True.intro
#print axioms logic_018

theorem logic_019 : ∀ P Q : Prop, (P ↔ Q) → P → Q := by intro P Q h hp; exact h.mp hp
#print axioms logic_019

theorem logic_020 : ¬ (∀ P Q : Prop, (P ↔ Q) → Q) := by intro h; exact h False False Iff.rfl
#print axioms logic_020

theorem logic_021 : ∀ P Q R : Prop, (P ↔ Q) → (Q ↔ R) → (P ↔ R) := by intro P Q R hpq hqr; exact Iff.trans hpq hqr
#print axioms logic_021

theorem logic_022 : ¬ (∀ P Q R : Prop, (P ↔ Q) → (P ↔ R)) := by intro h; exact (h True True False Iff.rfl).mp True.intro
#print axioms logic_022

theorem logic_023 : ∀ P Q R : Prop, (P → Q) → (P → R) → P → Q ∧ R := by intro P Q R hpq hpr hp; exact ⟨hpq hp, hpr hp⟩
#print axioms logic_023

theorem logic_024 : ¬ (∀ P Q R : Prop, (P → Q) → P → Q ∧ R) := by intro h; exact (h True True False (fun _ => True.intro) True.intro).2
#print axioms logic_024

theorem logic_025 : ∀ P Q R : Prop, (P ∨ Q) → R → (P ∧ R) ∨ (Q ∧ R) := by intro P Q R hpq hr; rcases hpq with hp | hq; exact Or.inl ⟨hp, hr⟩; exact Or.inr ⟨hq, hr⟩
#print axioms logic_025

theorem logic_026 : ¬ (∀ P Q R : Prop, (P ∨ Q) → (P ∧ R) ∨ (Q ∧ R)) := by intro h; rcases h True False False (Or.inl True.intro) with h1 | h2; exact h1.2; exact h2.1
#print axioms logic_026

theorem logic_027 : ∀ P Q : Prop, (P ↔ Q) → (P → Q) ∧ (Q → P) := by intro P Q h; exact ⟨h.mp, h.mpr⟩
#print axioms logic_027

theorem logic_028 : ¬ (∀ P Q : Prop, (P → Q) ∧ (Q → P)) := by intro h; exact (h True False).1 True.intro
#print axioms logic_028

theorem logic_029 : ∀ P Q : Prop, (P → Q) → ¬ (P ∧ ¬ Q) := by intro P Q hpq hconj; exact hconj.2 (hpq hconj.1)
#print axioms logic_029

theorem logic_030 : ¬ (∀ P Q : Prop, ¬ (P ∧ ¬ Q)) := by intro h; exact h True False ⟨True.intro, fun hf => hf⟩
#print axioms logic_030

theorem logic_031 : ∀ P Q : Prop, (P → Q) → P → P ∧ Q := by intro P Q hpq hp; exact ⟨hp, hpq hp⟩
#print axioms logic_031

theorem logic_032 : ¬ (∀ P Q : Prop, P → P ∧ Q) := by intro h; exact (h True False True.intro).2
#print axioms logic_032

theorem logic_033 : ∀ P Q R : Prop, (P → Q) → P → Q ∨ R := by intro P Q R hpq hp; exact Or.inl (hpq hp)
#print axioms logic_033

theorem logic_034 : ¬ (∀ P Q R : Prop, P → Q ∨ R) := by intro h; rcases h True False False True.intro with hq | hr; exact hq; exact hr
#print axioms logic_034

theorem logic_035 : ∀ P Q R : Prop, (P → (Q → R)) → (P → Q) → P → R := by intro P Q R h hpq hp; exact h hp (hpq hp)
#print axioms logic_035

theorem logic_036 : ¬ (∀ P Q R : Prop, (P → (Q → R)) → P → R) := by intro h; exact h True False False (fun _ hf => hf) True.intro
#print axioms logic_036

theorem logic_037 : ∀ P Q R : Prop, ((P → Q) → R) → P → Q → R := by intro P Q R h hp hq; exact h (fun _ => hq)
#print axioms logic_037

theorem logic_038 : ¬ (∀ P Q R : Prop, P → Q → R) := by intro h; exact h True True False True.intro True.intro
#print axioms logic_038

theorem logic_039 : ∀ P Q : Prop, (P → Q) → (Q → P) → (P ↔ Q) := by intro P Q hpq hqp; exact ⟨hpq, hqp⟩
#print axioms logic_039

theorem logic_040 : ¬ (∀ P Q : Prop, (P → Q) → (P ↔ Q)) := by intro h; exact (h False True (fun hf => False.elim hf)).mpr True.intro
#print axioms logic_040

theorem logic_041 : ∀ P Q R S : Prop, (P → R) → (Q → S) → (P ∨ Q) → R ∨ S := by intro P Q R S hpr hqs hpq; rcases hpq with hp | hq; exact Or.inl (hpr hp); exact Or.inr (hqs hq)
#print axioms logic_041

theorem logic_042 : ¬ (∀ P Q R S : Prop, (P → R) → (Q → S) → R ∨ S) := by intro h; rcases h False False False False (fun hf => hf) (fun hf => hf) with hr | hs; exact hr; exact hs
#print axioms logic_042

theorem logic_043 : ∀ P Q R : Prop, (P → Q) → (R → P) → R → Q := by intro P Q R hpq hrp hr; exact hpq (hrp hr)
#print axioms logic_043

theorem logic_044 : ¬ (∀ P Q R : Prop, (R → P) → R → Q) := by intro h; exact h True False True (fun _ => True.intro) True.intro
#print axioms logic_044

theorem logic_045 : ∀ P Q R : Prop, (P ∨ Q) → (¬ P ∨ R) → Q ∨ R := by
  intro P Q R hpq hnpr
  rcases hpq with hp | hq
  · rcases hnpr with hnp | hr
    · exact False.elim (hnp hp)
    · exact Or.inr hr
  · exact Or.inl hq
#print axioms logic_045

theorem logic_046 : ¬ (∀ P Q R : Prop, (¬ P ∨ R) → Q ∨ R) := by intro h; rcases h False False False (Or.inl (fun hf => hf)) with hq | hr; exact hq; exact hr
#print axioms logic_046

theorem logic_047 : ∀ P Q : Prop, ¬ (P ∨ Q) → ¬ P ∧ ¬ Q := by intro P Q h; exact ⟨fun hp => h (Or.inl hp), fun hq => h (Or.inr hq)⟩
#print axioms logic_047

theorem logic_048 : ¬ (∀ P Q : Prop, ¬ P ∧ ¬ Q) := by intro h; exact (h False True).2 True.intro
#print axioms logic_048

theorem logic_049 : ∀ P Q R : Prop, (P ↔ Q) → (P ∨ R ↔ Q ∨ R) := by
  intro P Q R h
  constructor
  · intro hpr
    rcases hpr with hp | hr
    · exact Or.inl (h.mp hp)
    · exact Or.inr hr
  · intro hqr
    rcases hqr with hq | hr
    · exact Or.inl (h.mpr hq)
    · exact Or.inr hr
#print axioms logic_049

theorem logic_050 : ¬ (∀ P Q R : Prop, (P ∨ R ↔ Q ∨ R)) := by intro h; rcases (h True False False).mp (Or.inl True.intro) with hf | hf <;> exact hf
#print axioms logic_050

theorem logic_051 : ∀ (α : Type) (P Q : α → Prop), (∀ x, P x → Q x) → (∀ x, P x) → ∀ x, Q x := by intro α P Q hpq hP x; exact hpq x (hP x)
#print axioms logic_051

theorem logic_052 : ¬ (∀ (α : Type) (P Q : α → Prop), (∀ x, P x → Q x) → ∀ x, Q x) := by intro h; exact h Unit (fun _ => False) (fun _ => False) (fun _ hf => hf) ()
#print axioms logic_052

theorem logic_053 : ∀ (α : Type) (P : α → Prop), Nonempty α → (∀ x, P x) → ∃ x, P x := by intro α P hne hall; rcases hne with ⟨a⟩; exact ⟨a, hall a⟩
#print axioms logic_053

theorem logic_054 : ¬ (∀ (α : Type) (P : α → Prop), (∀ x, P x) → ∃ x, P x) := by intro h; rcases h Empty (fun _ => True) (fun x => True.intro) with ⟨x, _⟩; exact Empty.elim x
#print axioms logic_054

theorem logic_055 : ∀ (α : Type) (R : α → α → Prop), (∃ y, ∀ x, R x y) → ∀ x, ∃ y, R x y := by intro α R h x; rcases h with ⟨y, hy⟩; exact ⟨y, hy x⟩
#print axioms logic_055

theorem logic_056 : ¬ (∀ (α : Type) (R : α → α → Prop), ∀ x, ∃ y, R x y) := by intro h; rcases h Unit (fun _ _ => False) () with ⟨y, hy⟩; exact hy
#print axioms logic_056

theorem logic_057 : ∀ (α : Type) (P Q : α → Prop), ((∀ x, P x) ∨ (∀ x, Q x)) → ∀ x, P x ∨ Q x := by intro α P Q h x; rcases h with hP | hQ; exact Or.inl (hP x); exact Or.inr (hQ x)
#print axioms logic_057

theorem logic_058 : ¬ (∀ (α : Type) (P Q : α → Prop), ∀ x, P x ∨ Q x) := by intro h; rcases h Unit (fun _ => False) (fun _ => False) () with hp | hq; exact hp; exact hq
#print axioms logic_058

theorem logic_059 : ∀ (α : Type) (P Q R : α → Prop), (∀ x, P x → Q x) → (∀ x, Q x → R x) → ∀ x, P x → R x := by intro α P Q R hpq hqr x hp; exact hqr x (hpq x hp)
#print axioms logic_059

theorem logic_060 : ¬ (∀ (α : Type) (P Q R : α → Prop), (∀ x, Q x → R x) → ∀ x, P x → R x) := by intro h; exact h Unit (fun _ => True) (fun _ => False) (fun _ => False) (fun _ hf => hf) () True.intro
#print axioms logic_060

theorem logic_061 : ∀ (α : Type) (P Q : α → Prop), (∀ x, P x → Q x) → (∀ x, ¬ Q x) → ∀ x, ¬ P x := by intro α P Q hpq hnq x hp; exact hnq x (hpq x hp)
#print axioms logic_061

theorem logic_062 : ¬ (∀ (α : Type) (P Q : α → Prop), (∀ x, ¬ Q x) → ∀ x, ¬ P x) := by intro h; exact h Unit (fun _ => True) (fun _ => False) (fun _ hf => hf) () True.intro
#print axioms logic_062

theorem logic_063 : ∀ (α : Type) (P Q : α → Prop), (∀ x, P x → Q x) → (∃ x, P x) → ∃ x, Q x := by intro α P Q hpq hx; rcases hx with ⟨x, hpx⟩; exact ⟨x, hpq x hpx⟩
#print axioms logic_063

theorem logic_064 : ¬ (∀ (α : Type) (P Q : α → Prop), (∀ x, P x → Q x) → ∃ x, Q x) := by intro h; rcases h Empty (fun _ => False) (fun _ => False) (fun x _ => Empty.elim x) with ⟨x, _⟩; exact Empty.elim x
#print axioms logic_064

theorem logic_065 : ∀ (α : Type) (P : α → Prop), (∃ x, ¬ P x) → ¬ (∀ x, P x) := by intro α P hx hall; rcases hx with ⟨x, hnx⟩; exact hnx (hall x)
#print axioms logic_065

theorem logic_066 : ¬ (∀ (α : Type) (P : α → Prop), ¬ (∀ x, P x)) := by intro h; exact h Unit (fun _ => True) (fun _ => True.intro)
#print axioms logic_066

theorem logic_067 : ∀ (α : Type) (P : α → Prop), (∀ x, ¬ P x) → ¬ (∃ x, P x) := by intro α P hall hx; rcases hx with ⟨x, hpx⟩; exact hall x hpx
#print axioms logic_067

theorem logic_068 : ¬ (∀ (α : Type) (P : α → Prop), ¬ (∃ x, P x)) := by intro h; exact h Unit (fun _ => True) ⟨(), True.intro⟩
#print axioms logic_068

theorem logic_069 : ∀ (α : Type) (P : α → Prop), ¬ (∀ x, P x) → ∃ x, ¬ P x := by
  intro α P h
  exact Classical.not_forall.mp h
#print axioms logic_069

theorem logic_070 : ¬ (∀ (α : Type) (P : α → Prop), ∃ x, ¬ P x) := by intro h; rcases h Unit (fun _ => True) with ⟨x, hnt⟩; exact hnt True.intro
#print axioms logic_070

theorem logic_071 : ∀ (α : Type) (P Q : α → Prop), (∃ x, P x ∨ Q x) → (∃ x, P x) ∨ (∃ x, Q x) := by
  intro α P Q h
  rcases h with ⟨x, hpx | hqx⟩
  · exact Or.inl ⟨x, hpx⟩
  · exact Or.inr ⟨x, hqx⟩
#print axioms logic_071

theorem logic_072 : ¬ (∀ (α : Type) (P Q : α → Prop), (∃ x, P x) ∨ (∃ x, Q x)) := by intro h; rcases h Empty (fun _ => False) (fun _ => False) with ⟨x, _⟩ | ⟨x, _⟩; exact Empty.elim x; exact Empty.elim x
#print axioms logic_072

theorem logic_073 : ∀ (α : Type) (P Q : α → Prop), (∃ x, P x ∧ Q x) → (∃ x, P x) ∧ (∃ x, Q x) := by intro α P Q h; rcases h with ⟨x, hpx, hqx⟩; exact ⟨⟨x, hpx⟩, ⟨x, hqx⟩⟩
#print axioms logic_073

theorem logic_074 : ¬ (∀ (α : Type) (P Q : α → Prop), (∃ x, P x) ∧ (∃ x, Q x)) := by intro h; rcases h Empty (fun _ => False) (fun _ => False) with ⟨⟨x, _⟩, _⟩; exact Empty.elim x
#print axioms logic_074

theorem logic_075 : ∀ (α : Type) (P : α → Prop), Nonempty α → ∃ x, P x → ∀ y, P y := by
  classical
  intro α P hne
  by_cases h : ∀ y, P y
  · rcases hne with ⟨x⟩
    exact ⟨x, fun _ => h⟩
  · have hx : ∃ x, ¬ P x := Classical.not_forall.mp h
    rcases hx with ⟨x, hnx⟩
    exact ⟨x, fun hpx => False.elim (hnx hpx)⟩
#print axioms logic_075

theorem logic_076 : ¬ (∀ (α : Type) (P : α → Prop), ∃ x, P x → ∀ y, P y) := by intro h; rcases h Empty (fun _ => False) with ⟨x, _⟩; exact Empty.elim x
#print axioms logic_076

theorem logic_077 : ∀ (α : Type) (P Q : α → Prop), (∀ x, P x ↔ Q x) → (∀ x, P x) → ∀ x, Q x := by intro α P Q hiff hP x; exact (hiff x).mp (hP x)
#print axioms logic_077

theorem logic_078 : ¬ (∀ (α : Type) (P Q : α → Prop), (∀ x, P x ↔ Q x) → ∀ x, Q x) := by intro h; exact h Unit (fun _ => False) (fun _ => False) (fun _ => Iff.rfl) ()
#print axioms logic_078

theorem logic_079 : ∀ (α : Type) (P Q R : α → Prop), (∀ x, P x ↔ Q x) → (∀ x, Q x ↔ R x) → ∀ x, P x ↔ R x := by intro α P Q R hpq hqr x; exact Iff.trans (hpq x) (hqr x)
#print axioms logic_079

theorem logic_080 : ¬ (∀ (α : Type) (P Q R : α → Prop), (∀ x, Q x ↔ R x) → ∀ x, P x ↔ R x) := by intro h; exact (h Unit (fun _ => True) (fun _ => False) (fun _ => False) (fun _ => Iff.rfl) ()).mp True.intro
#print axioms logic_080

theorem logic_081 : ∀ (α : Type) (P Q : α → Prop), (∀ x, P x → Q x) → (∀ x, P x) → ∀ x, P x ∧ Q x := by intro α P Q hpq hP x; exact ⟨hP x, hpq x (hP x)⟩
#print axioms logic_081

theorem logic_082 : ¬ (∀ (α : Type) (P Q : α → Prop), (∀ x, P x → Q x) → ∀ x, P x ∧ Q x) := by intro h; exact (h Unit (fun _ => False) (fun _ => False) (fun _ hf => hf) ()).1
#print axioms logic_082

theorem logic_083 : ∀ (α : Type) (R : α → α → Prop) (a b : α), (∀ x y, R x y → R y x) → R a b → R b a := by intro α R a b hsym hrab; exact hsym a b hrab
#print axioms logic_083

theorem logic_084 : ¬ (∀ (α : Type) (R : α → α → Prop) (a b : α), R a b → R b a) := by intro h; have hEq : true = false := h Bool (fun x _ => x = false) false true rfl; exact Bool.noConfusion hEq
#print axioms logic_084

theorem logic_085 : ∀ (α : Type) (R : α → α → Prop) (a b c : α), (∀ x y z, R x y → R y z → R x z) → R a b → R b c → R a c := by intro α R a b c htrans hab hbc; exact htrans a b c hab hbc
#print axioms logic_085

theorem logic_086 : ¬ (∀ (α : Type) (R : α → α → Prop) (a b c : α), R a b → R b c → R a c) := by intro h; exact h Bool (fun x y => x ≠ y) false true false (by decide) (by decide) rfl
#print axioms logic_086

theorem logic_087 : ∀ (α : Type) (P : Prop), Nonempty α → (∀ _ : α, P) → P := by intro α P hne hall; rcases hne with ⟨a⟩; exact hall a
#print axioms logic_087

theorem logic_088 : ¬ (∀ (α : Type) (P : Prop), (∀ _ : α, P) → P) := by intro h; exact h Empty False (fun x => Empty.elim x)
#print axioms logic_088

theorem logic_089 : ∀ (α : Type) (P Q : α → Prop), (∀ x, P x ↔ Q x) → (∃ x, P x) → ∃ x, Q x := by intro α P Q hiff hx; rcases hx with ⟨x, hpx⟩; exact ⟨x, (hiff x).mp hpx⟩
#print axioms logic_089

theorem logic_090 : ¬ (∀ (α : Type) (P Q : α → Prop), (∃ x, P x) → ∃ x, Q x) := by intro h; rcases h Unit (fun _ => True) (fun _ => False) ⟨(), True.intro⟩ with ⟨x, hqx⟩; exact hqx
#print axioms logic_090

theorem logic_091 : ∀ (α : Type) (P Q : α → Prop), (∀ x, P x ∧ Q x) → (∀ x, P x) ∧ (∀ x, Q x) := by intro α P Q h; exact ⟨fun x => (h x).1, fun x => (h x).2⟩
#print axioms logic_091

theorem logic_092 : ¬ (∀ (α : Type) (P Q : α → Prop), (∀ x, P x) ∧ (∀ x, Q x)) := by intro h; exact (h Unit (fun _ => False) (fun _ => False)).1 ()
#print axioms logic_092

theorem logic_093 : ∀ (α : Type) (P : α → Prop), (∀ x, P x → ¬ P x) → ∀ x, ¬ P x := by intro α P h x hpx; exact (h x hpx) hpx
#print axioms logic_093

theorem logic_094 : ¬ (∀ (α : Type) (P : α → Prop), ∀ x, ¬ P x) := by intro h; exact h Unit (fun _ => True) () True.intro
#print axioms logic_094

theorem logic_095 : ∀ (α : Type) (P : α → Prop) (Q : Prop), (∃ x, P x → Q) → (∀ x, P x) → Q := by intro α P Q hxq hall; rcases hxq with ⟨x, hxq⟩; exact hxq (hall x)
#print axioms logic_095

theorem logic_096 : ¬ (∀ (α : Type) (P : α → Prop) (Q : Prop), (∃ x, P x → Q) → Q) := by intro h; exact h Unit (fun _ => False) False ⟨(), fun hf => hf⟩
#print axioms logic_096

theorem logic_097 : ∀ (α : Type) (P Q : α → Prop), (∀ x, Q x → P x) → ¬ (∃ x, P x) → ¬ (∃ x, Q x) := by intro α P Q hqp hnP hQ; rcases hQ with ⟨x, hqx⟩; exact hnP ⟨x, hqp x hqx⟩
#print axioms logic_097

theorem logic_098 : ¬ (∀ (α : Type) (P Q : α → Prop), ¬ (∃ x, P x) → ¬ (∃ x, Q x)) := by
  intro h
  have hnP : ¬ (∃ x : Unit, (fun _ : Unit => False) x) := by
    rintro ⟨x, hx⟩
    exact hx
  exact h Unit (fun _ => False) (fun _ => True) hnP ⟨(), True.intro⟩
#print axioms logic_098

theorem logic_099 : ∀ (α : Type) (P : α → Prop), (∃ x, P x) → ¬ (∀ x, ¬ P x) := by intro α P hx hall; rcases hx with ⟨x, hpx⟩; exact hall x hpx
#print axioms logic_099

theorem logic_100 : ¬ (∀ (α : Type) (P : α → Prop), ¬ (∀ x, ¬ P x)) := by intro h; exact h Empty (fun _ => False) (fun x => Empty.elim x)
#print axioms logic_100
