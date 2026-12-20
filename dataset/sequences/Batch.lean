theorem sequences_p001 : ∀ f : Nat → Nat, (∀ n, f (n + 1) = f n) → ∀ n, f n = f 0 := by
  intro f h n
  induction n with
  | zero => rfl
  | succ n ih => rw [h n, ih]
#print axioms sequences_p001

theorem sequences_p002 : ∀ f : Nat → Nat, (∀ n, f (n + 1) = f n + 1) → ∀ n, f n = f 0 + n := by
  intro f h n
  induction n with
  | zero => simp
  | succ n ih =>
    rw [h n, ih]
    omega
#print axioms sequences_p002

theorem sequences_p003 : ∀ f : Nat → Nat, (∀ n, f (n + 1) = f n + n) → ∀ n, f n ≤ f (n + 1) := by
  intro f h n
  rw [h n]
  exact Nat.le_add_right (f n) n
#print axioms sequences_p003

theorem sequences_p004 : ∀ f : Nat → Nat, (∀ n, f (n + 2) = f (n + 1)) → ∀ n, f (n + 1) = f 1 := by
  intro f h n
  induction n with
  | zero => rfl
  | succ n ih => rw [h n, ih]
#print axioms sequences_p004

theorem sequences_p005 : ∀ f : Nat → Nat, (∀ n, f (n + 1) = f n + 1) → ((∃ n, f n = n) ↔ f 0 = 0) := by
  intro f h
  have hform : ∀ n, f n = f 0 + n := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      rw [h n, ih]
      omega
  constructor
  · intro hex
    obtain ⟨n, hn⟩ := hex
    have := hform n
    omega
  · intro h0
    exact ⟨0, h0⟩
#print axioms sequences_p005

theorem sequences_p006 : ∀ f : Nat → Nat, (∀ n, f (n + 1) = f n + 1) → ∀ n, f (f n) = f n + f 0 := by
  intro f h n
  have hform : ∀ k, f k = f 0 + k := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
      rw [h k, ih]
      omega
  rw [hform (f n), hform n]
  omega
#print axioms sequences_p006

theorem sequences_p007 : ∀ f : Nat → Nat, (∀ n, f (n + 1) = 2 * f n) → 0 < f 0 → ∀ n, 0 < f n := by
  intro f h h0 n
  induction n with
  | zero => exact h0
  | succ n ih =>
    rw [h n]
    omega
#print axioms sequences_p007

theorem sequences_p008 : ∀ f : Nat → Nat, (∀ n, f (n + 1) = 2 * f n) → f 0 = 0 → ∀ n, f n = 0 := by
  intro f h h0 n
  induction n with
  | zero => exact h0
  | succ n ih =>
    rw [h n, ih]
#print axioms sequences_p008

theorem sequences_p009 : ∀ f : Nat → Nat, (∀ n, f (n + 2) = f (n + 1) + f n) → f 0 ≤ f 1 → ∀ n, f n ≤ f (n + 1) := by
  intro f h h01 n
  match n with
  | 0 => exact h01
  | k + 1 =>
    rw [show k + 1 + 1 = k + 2 by omega, h k]
    exact Nat.le_add_right _ _
#print axioms sequences_p009

theorem sequences_p010 : ∀ f : Nat → Nat, (∀ n, f (n + 2) = f (n + 1) + f n) → ∀ n, f n ≤ f (n + 2) := by
  intro f h n
  rw [h n]
  exact Nat.le_add_left _ _
#print axioms sequences_p010

theorem sequences_p011 : ∀ P : Nat → Prop, P 0 → P 1 → (∀ n, P n → P (n + 2)) → ∀ n, P n := by
  intro P h0 h1 hstep n
  induction n using Nat.strongRecOn with
  | ind n ih =>
    match n with
    | 0 => exact h0
    | 1 => exact h1
    | k + 2 => exact hstep k (ih k (by omega))
#print axioms sequences_p011

theorem sequences_p012 : ∀ P : Nat → Prop, (∀ n, (∀ k, k < n → P k) → P n) → ∀ n, P n := by
  intro P h n
  exact Nat.strongRecOn n h
#print axioms sequences_p012

theorem sequences_p013 : ∀ f : Nat → Nat, (∀ n, f (n + 1) < f n) → False := by
  intro f h
  have key : ∀ n, f n + n ≤ f 0 := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      have hn := h n
      omega
  have hcontra := key (f 0 + 1)
  omega
#print axioms sequences_p013

theorem sequences_p014 : ∀ f : Nat → Nat, (∀ n, f (n + 1) ≤ f n) → ∃ n, f (n + 1) = f n := by
  intro f h
  have htrich := Classical.em (∃ n, f (n + 1) = f n)
  cases htrich with
  | inl hex => exact hex
  | inr hnex =>
    have hstrict : ∀ n, f (n + 1) < f n := by
      intro n
      have hle := h n
      have hne : f (n + 1) ≠ f n := by
        intro heq
        exact hnex ⟨n, heq⟩
      exact Nat.lt_of_le_of_ne hle hne
    have key : ∀ n, f n + n ≤ f 0 := by
      intro n
      induction n with
      | zero => simp
      | succ n ih =>
        have hn := hstrict n
        omega
    have hcontra := key (f 0 + 1)
    omega
#print axioms sequences_p014

theorem sequences_p015 : ∀ f : Nat → Nat, ∀ p : Nat, (∀ n, f (n + p) = f n) → ∀ k n, f (n + k * p) = f n := by
  intro f p h k
  induction k with
  | zero =>
    intro n
    simp
  | succ k ih =>
    intro n
    rw [show n + (k + 1) * p = (n + k * p) + p by
      rw [Nat.succ_mul]
      omega]
    rw [h (n + k * p), ih n]
#print axioms sequences_p015

theorem sequences_p016 : ∀ f : Nat → Nat, ∀ p q : Nat, (∀ n, f (n + p) = f n) → (∀ n, f (n + q) = f n) → ∀ n, f (n + (p + q)) = f n := by
  intro f p q hp hq n
  rw [← Nat.add_assoc, hq (n + p), hp n]
#print axioms sequences_p016

theorem sequences_p017 : ∀ f : Nat → Nat, ∀ p N : Nat, (∀ n, N ≤ n → f (n + p) = f n) → ∀ k n, N ≤ n → f (n + k * p) = f n := by
  intro f p N h k
  induction k with
  | zero =>
    intro n _
    simp
  | succ k ih =>
    intro n hn
    rw [show n + (k + 1) * p = (n + k * p) + p by
      rw [Nat.succ_mul]
      omega]
    have hle : N ≤ n + k * p := Nat.le_trans hn (Nat.le_add_right n (k * p))
    rw [h (n + k * p) hle, ih n hn]
#print axioms sequences_p017

theorem sequences_p018 : ∀ f : Nat → Nat, (∀ n, f (n + 2) = f n) → ∀ k, f (2 * k) = f 0 ∧ f (2 * k + 1) = f 1 := by
  intro f h k
  induction k with
  | zero => simp
  | succ k ih =>
    constructor
    · rw [show 2 * (k + 1) = 2 * k + 2 by omega, h (2 * k), ih.1]
    · rw [show 2 * (k + 1) + 1 = (2 * k + 1) + 2 by omega, h (2 * k + 1), ih.2]
#print axioms sequences_p018

theorem sequences_p019 : ∀ f : Nat → Nat, (∀ n, f (n + 2) = f n) → ∀ n, f n = f 0 ∨ f n = f 1 := by
  intro f h n
  induction n using Nat.strongRecOn with
  | ind n ih =>
    match n with
    | 0 => exact Or.inl rfl
    | 1 => exact Or.inr rfl
    | k + 2 =>
      have hk : f (k + 2) = f k := h k
      rw [hk]
      exact ih k (by omega)
#print axioms sequences_p019

theorem sequences_p020 : ∀ f : Nat → Nat, ∀ p : Nat, 0 < p → (∀ n, f (n + p) = f n) → ¬ Function.Injective f := by
  intro f p hp h hinj
  have hp0 : p = 0 := hinj (by simpa using h 0)
  omega
#print axioms sequences_p020

theorem sequences_p021 : ∀ f : Nat → Nat, (∀ n, f (n + 2) = f n) → f 0 = f 1 → ∀ n, f n = f 0 := by
  intro f h h01 n
  induction n using Nat.strongRecOn with
  | ind n ih =>
    match n with
    | 0 => rfl
    | 1 => exact h01.symm
    | k + 2 =>
      have hk : f (k + 2) = f k := h k
      rw [hk]
      exact ih k (by omega)
#print axioms sequences_p021

theorem sequences_p022 : ∀ f : Nat → Nat, ∀ p : Nat, 0 < p → (∀ n, f n ≤ f (n + 1)) → (∀ n, f (n + p) = f n) → ∀ n, f n = f 0 := by
  intro f p hp hm hper
  have hstep : ∀ n, f n = f (n + 1) := by
    intro n
    obtain ⟨q, hq⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : p ≠ 0)
    have hpEq : p = q + 1 := hq
    have hadd : ∀ k, f (n + 1) ≤ f ((n + 1) + k) := by
      intro k
      induction k with
      | zero => simp
      | succ k ih =>
        have hh := hm ((n + 1) + k)
        rw [← Nat.add_assoc]
        exact Nat.le_trans ih hh
    have hle : f (n + 1) ≤ f (n + p) := by
      rw [hpEq]
      have hqle := hadd q
      have heq : (n + 1) + q = n + (q + 1) := by omega
      rw [heq] at hqle
      exact hqle
    have hpn : f (n + p) = f n := hper n
    rw [hpn] at hle
    exact Nat.le_antisymm (hm n) hle
  intro n
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [← hstep n]
    exact ih
#print axioms sequences_p022

theorem sequences_p023 : ∀ f : Nat → Nat, (∀ n, f n < f (n + 1)) → ∀ p : Nat, 0 < p → ¬ (∀ n, f (n + p) = f n) := by
  intro f h p hp hper
  have hpos : ∀ d, 0 < d → f 0 < f d := by
    intro d
    induction d with
    | zero => intro hd; omega
    | succ d ih =>
      intro _
      match d with
      | 0 => exact h 0
      | k + 1 => exact Nat.lt_trans (ih (by omega)) (h (k + 1))
  have hlt := hpos p hp
  have heq : f p = f 0 := by simpa using hper 0
  rw [heq] at hlt
  omega
#print axioms sequences_p023

theorem sequences_p024 : ∀ f : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → ∀ n, f 0 ≤ f n := by
  intro f h n
  induction n with
  | zero => exact Nat.le_refl _
  | succ n ih => exact Nat.le_trans ih (h n)
#print axioms sequences_p024

theorem sequences_p025 : ∀ f : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → ∀ m n, m ≤ n → f m ≤ f n := by
  intro f h m n hmn
  have key : ∀ k, f m ≤ f (m + k) := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
      have hh := h (m + k)
      rw [← Nat.add_assoc]
      exact Nat.le_trans ih hh
  rw [← Nat.add_sub_of_le hmn]
  exact key (n - m)
#print axioms sequences_p025

theorem sequences_p026 : ∀ f : Nat → Nat, (∀ n, f n < f (n + 1)) → ∀ m n, m < n → f m < f n := by
  intro f h m n hmn
  have hmono : ∀ k, f (m + 1) ≤ f ((m + 1) + k) := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
      have hh : f ((m + 1) + k) ≤ f ((m + 1) + k + 1) := Nat.le_of_lt (h ((m + 1) + k))
      rw [← Nat.add_assoc]
      exact Nat.le_trans ih hh
  obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le (Nat.succ_le_of_lt hmn)
  rw [hk]
  exact Nat.lt_of_lt_of_le (h m) (hmono k)
#print axioms sequences_p026

theorem sequences_p027 : ∀ f : Nat → Nat, (∀ n, f n < f (n + 1)) → f 0 = 0 → ∀ n, n ≤ f n := by
  intro f h h0 n
  induction n with
  | zero => simp [h0]
  | succ n ih =>
    have hn := h n
    omega
#print axioms sequences_p027

theorem sequences_p028 : ∀ f : Nat → Nat, (∀ n, f n < f (n + 1)) → Function.Injective f := by
  intro f h a b hab
  have key : ∀ m n, m < n → f m < f n := by
    intro m n hmn
    have hgap : ∀ k, f m + k ≤ f (m + k) := by
      intro k
      induction k with
      | zero => simp
      | succ k ih =>
        have hEq : m + (k + 1) = m + k + 1 := by omega
        rw [hEq]
        have hstep := h (m + k)
        omega
    have hk := hgap (n - m)
    have heq : m + (n - m) = n := Nat.add_sub_of_le (Nat.le_of_lt hmn)
    rw [heq] at hk
    have hpos : 0 < n - m := Nat.sub_pos_of_lt hmn
    omega
  have htrich := Nat.lt_trichotomy a b
  cases htrich with
  | inl hlt =>
    have := key a b hlt
    omega
  | inr hrest =>
    cases hrest with
    | inl heq => exact heq
    | inr hgt =>
      have := key b a hgt
      omega
#print axioms sequences_p028

theorem sequences_p029 : ∀ f : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → (∀ n, f (n + 2) = f n) → ∀ n, f n = f (n + 1) := by
  intro f hm hp n
  have h1 := hm n
  have h2 : f (n + 1) ≤ f (n + 2) := by simpa [Nat.add_assoc] using hm (n + 1)
  have h3 := hp n
  rw [h3] at h2
  exact Nat.le_antisymm h1 h2
#print axioms sequences_p029

theorem sequences_p030 : ∀ f g : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → (∀ n, g n ≤ g (n + 1)) → ∀ n, f (g n) ≤ f (g (n + 1)) := by
  intro f g hf hg n
  have hmono : ∀ m k, f m ≤ f (m + k) := by
    intro m k
    induction k with
    | zero => simp
    | succ k ih =>
      have hh := hf (m + k)
      rw [← Nat.add_assoc]
      exact Nat.le_trans ih hh
  obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le (hg n)
  rw [hk]
  exact hmono (g n) k
#print axioms sequences_p030

theorem sequences_p031 : ∀ f g : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → (∀ n, g n ≤ g (n + 1)) → ∀ n, Nat.max (f n) (g n) ≤ Nat.max (f (n + 1)) (g (n + 1)) := by
  intro f g hf hg n
  rw [Nat.max_le]
  constructor
  · exact Nat.le_trans (hf n) (Nat.le_max_left _ _)
  · exact Nat.le_trans (hg n) (Nat.le_max_right _ _)
#print axioms sequences_p031

theorem sequences_p032 : ∀ f : Nat → Nat, ∀ a, (∀ n, f n ≤ f (n + 1)) → f a < f (a + 1) → ∀ n, a < n → f a < f n := by
  intro f a hm hstrict n han
  have hmono : ∀ k, f (a + 1) ≤ f ((a + 1) + k) := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
      have hh := hm ((a + 1) + k)
      rw [← Nat.add_assoc]
      exact Nat.le_trans ih hh
  obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le (Nat.succ_le_of_lt han)
  rw [hk]
  exact Nat.lt_of_lt_of_le hstrict (hmono k)
#print axioms sequences_p032

theorem sequences_p033 : ∀ f : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → ∀ a b, a < b → f a = f b → ∀ n, a ≤ n → n ≤ b → f n = f a := by
  intro f h a b hab hfab n han hnb
  have hmono : ∀ m k, f m ≤ f (m + k) := by
    intro m k
    induction k with
    | zero => simp
    | succ k ih =>
      have hh := h (m + k)
      rw [← Nat.add_assoc]
      exact Nat.le_trans ih hh
  have h1 : f a ≤ f n := by
    obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le han
    rw [hk]
    exact hmono a k
  have h2 : f n ≤ f b := by
    obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le hnb
    rw [hk]
    exact hmono n k
  rw [← hfab] at h2
  exact Nat.le_antisymm h2 h1
#print axioms sequences_p033

theorem sequences_p034 : ∀ f : Nat → Nat, (∀ n, f n < f (n + 1)) → ∀ a, f a = a → ∀ n, n < a → f n ≤ n := by
  intro f h a ha n hna
  have hgap : ∀ k, f n + k ≤ f (n + k) := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
      have hEq : n + (k + 1) = n + k + 1 := by omega
      rw [hEq]
      have hstep := h (n + k)
      omega
  have hk := hgap (a - n)
  have heq : n + (a - n) = a := Nat.add_sub_of_le (Nat.le_of_lt hna)
  rw [heq, ha] at hk
  omega
#print axioms sequences_p034

theorem sequences_p035 : ∀ f : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → ∀ a, f a = a → ∀ n, a ≤ n → a ≤ f n := by
  intro f h a ha n han
  have hmono : ∀ m k, f m ≤ f (m + k) := by
    intro m k
    induction k with
    | zero => simp
    | succ k ih =>
      have hh := h (m + k)
      rw [← Nat.add_assoc]
      exact Nat.le_trans ih hh
  rw [← Nat.add_sub_of_le han]
  have hfe := hmono a (n - a)
  rw [ha] at hfe
  exact hfe
#print axioms sequences_p035

theorem sequences_p036 : ∀ f g : Nat → Nat, (∀ n, f (g n) = g (f n)) → ∀ a, f a = a → f (g a) = g a := by
  intro f g h a ha
  rw [h a, ha]
#print axioms sequences_p036

theorem sequences_p037 : ∀ f : Nat → Nat, ∀ a, f a = a → ∀ n, Nat.repeat f n a = a := by
  intro f a ha n
  induction n with
  | zero => rfl
  | succ n ih => simp [Nat.repeat, ih, ha]
#print axioms sequences_p037

theorem sequences_p038 : ∀ f : Nat → Nat, ∀ a n, Nat.repeat f (n + 1) a = Nat.repeat f n (f a) := by
  intro f a n
  induction n with
  | zero => rfl
  | succ n ih =>
    have ih' : f (Nat.repeat f n a) = Nat.repeat f n (f a) := by simpa [Nat.repeat] using ih
    simp [Nat.repeat, ih']
#print axioms sequences_p038

theorem sequences_p039 : ∀ f : Nat → Nat, ∀ a m n, Nat.repeat f (m + n) a = Nat.repeat f m (Nat.repeat f n a) := by
  intro f a m n
  induction m with
  | zero => simp [Nat.repeat]
  | succ m ih =>
    have hidx : (m + 1) + n = (m + n) + 1 := by omega
    rw [hidx]
    simp [Nat.repeat, ih]
#print axioms sequences_p039

theorem sequences_p040 : ∀ f : Nat → Nat, ∀ a k, Nat.repeat f k a = a → ∀ n, Nat.repeat f (n * k) a = a := by
  intro f a k hk n
  have hadd : ∀ m l, Nat.repeat f (m + l) a = Nat.repeat f m (Nat.repeat f l a) := by
    intro m l
    induction m with
    | zero => simp [Nat.repeat]
    | succ m ih =>
      have hidx : (m + 1) + l = (m + l) + 1 := by omega
      rw [hidx]
      simp [Nat.repeat, ih]
  induction n with
  | zero =>
    simp [Nat.repeat]
  | succ n ih =>
    rw [Nat.succ_mul]
    rw [show n * k + k = k + n * k by omega]
    rw [hadd k (n * k)]
    rw [ih, hk]
#print axioms sequences_p040

theorem sequences_p041 : ∀ f : Nat → Nat, (∀ n, f (f n) = n) → Function.Injective f := by
  intro f h a b hab
  have := congrArg f hab
  rw [h a, h b] at this
  exact this
#print axioms sequences_p041

theorem sequences_p042 : ∀ f : Nat → Nat, (∀ n, f (f n) = n) → Function.Surjective f := by
  intro f h y
  exact ⟨f y, h y⟩
#print axioms sequences_p042

theorem sequences_p043 : ∀ f : Nat → Nat, (∀ n, f (f n) = n) → ∀ a b, f a = b → f b = a := by
  intro f h a b hab
  rw [← hab]
  exact h a
#print axioms sequences_p043

theorem sequences_p044 : ∀ f : Nat → Nat, (∀ n, f (f n) = f n) → ∀ n, f (f (f n)) = f n := by
  intro f h n
  rw [h (f n), h n]
#print axioms sequences_p044

theorem sequences_p045 : ∀ f : Nat → Nat, (∀ n, f (f n) = f n) → ∀ a, (∃ n, f n = a) → f a = a := by
  intro f h a hex
  obtain ⟨n, rfl⟩ := hex
  exact h n
#print axioms sequences_p045

theorem sequences_p046 : ∀ f : Nat → Nat, (∀ n, f (f n) = f n) → ∀ k n, Nat.repeat f k (f n) = f n := by
  intro f h k n
  induction k with
  | zero => rfl
  | succ k ih =>
    simp [Nat.repeat, ih, h n]
#print axioms sequences_p046

theorem sequences_p047 : ∀ f g : Nat → Nat, (∀ n, f (f n) = f n) → (∀ n, g (g n) = g n) → (∀ n, f (g n) = g (f n)) → ∀ n, (f ∘ g) ((f ∘ g) n) = (f ∘ g) n := by
  intro f g hf hg hcomm n
  change f (g (f (g n))) = f (g n)
  rw [← hcomm (g n), hf (g (g n)), hg n]
#print axioms sequences_p047

theorem sequences_p048 : ∀ f : Nat → Nat, ∀ c, (∀ n, f n = c) → f c = c ∧ ∀ a, f a = a → a = c := by
  intro f c h
  constructor
  · exact h c
  · intro a ha
    rw [h a] at ha
    exact ha.symm
#print axioms sequences_p048

theorem sequences_p049 : ∀ f : Nat → Nat, ∀ c N p : Nat, (∀ n, N ≤ n → f n = c) → ∀ n, N ≤ n → f (n + p) = f n := by
  intro f c N p h n hn
  have h1 : f n = c := h n hn
  have h2 : f (n + p) = c := h (n + p) (Nat.le_trans hn (Nat.le_add_right n p))
  rw [h1, h2]
#print axioms sequences_p049

theorem sequences_p050 : ∀ f g : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → (∀ n, g n ≤ g (n + 1)) → ∀ n, f n + g n ≤ f (n + 1) + g (n + 1) := by
  intro f g hf hg n
  have h1 := hf n
  have h2 := hg n
  omega
#print axioms sequences_p050

theorem sequences_b001 : ¬ (∀ f : Nat → Nat, (∀ n, f (n + 1) = f n) → ∀ n, f n = 0) := by
  intro h
  have hres := h (fun _ => 1) (by intro n; rfl) 0
  omega
#print axioms sequences_b001

theorem sequences_b002 : ¬ (∀ f : Nat → Nat, (∀ n, f (n + 1) = f n + 1) → ∀ n, f n = n) := by
  intro h
  have hres := h (fun n => n + 1) (by intro n; rfl) 0
  omega
#print axioms sequences_b002

theorem sequences_b003 : ¬ (∀ f : Nat → Nat, (∀ n, f (n + 1) = f n) → Function.Injective f) := by
  intro h
  have hinj := h (fun _ => 0) (by intro n; rfl)
  have h01 : (0 : Nat) = 1 := hinj rfl
  omega
#print axioms sequences_b003

theorem sequences_b004 : ¬ (∀ f : Nat → Nat, (∀ n, f (n + 2) = f (n + 1)) → ∀ n, f n = f 0) := by
  intro h
  let f : Nat → Nat := fun n => if n = 0 then 1 else 0
  have hrec : ∀ n, f (n + 2) = f (n + 1) := by
    intro n
    have h1 : n + 2 ≠ 0 := by omega
    have h2 : n + 1 ≠ 0 := by omega
    simp [f, h1, h2]
  have hres := h f hrec 1
  simp [f] at hres
#print axioms sequences_b004

theorem sequences_b005 : ¬ (∀ f : Nat → Nat, (∀ n, f (n + 1) = 2 * f n) → f 0 = 1 → ∀ n, f n = n + 1) := by
  intro h
  have hrec : ∀ n, (fun k : Nat => 2 ^ k) (n + 1) = 2 * (fun k : Nat => 2 ^ k) n := by
    intro n
    show 2 ^ (n + 1) = 2 * 2 ^ n
    rw [Nat.pow_succ]
    omega
  have hres := h (fun k => 2 ^ k) hrec rfl 2
  simp at hres
#print axioms sequences_b005

theorem sequences_b006 : ¬ (∀ f : Nat → Nat, (∀ n, f (n + 1) = f n + f n) → ∀ n, f n < f (n + 1)) := by
  intro h
  have hres := h (fun _ => 0) (by intro n; rfl) 0
  omega
#print axioms sequences_b006

theorem sequences_b007 : ¬ (∀ f : Nat → Nat, (∀ n, f (n + 1) = f n + 1) → ∃ p, 0 < p ∧ ∀ n, f (n + p) = f n) := by
  intro h
  have hrec : ∀ n, (fun k : Nat => k) (n + 1) = (fun k : Nat => k) n + 1 := by
    intro n; rfl
  obtain ⟨p, hp, hper⟩ := h (fun k => k) hrec
  have h0 := hper 0
  simp at h0
  omega
#print axioms sequences_b007

theorem sequences_b008 : ¬ (∀ f : Nat → Nat, (∀ n, f (n + 2) = f (n + 1) + f n) → ∀ n, 0 < f n) := by
  intro h
  have hres := h (fun _ => 0) (by intro n; rfl) 0
  omega
#print axioms sequences_b008

theorem sequences_b009 : ¬ (∀ P : Nat → Prop, (∀ n, P n → P (n + 1)) → ∀ n, P n) := by
  intro h
  have hP := h (fun n => 1 ≤ n) (by intro n hn; omega)
  have := hP 0
  omega
#print axioms sequences_b009

theorem sequences_b010 : ¬ (∀ P : Nat → Prop, P 0 → (∀ n, P n → P (n + 2)) → ∀ n, P n) := by
  intro h
  have hP := h (fun n => n ≠ 1) (by omega) (by intro n hn; omega)
  have := hP 1
  omega
#print axioms sequences_b010

theorem sequences_b011 : ¬ (∀ P : Nat → Prop, P 0 → (∀ n, P (n + 1) → P n) → ∀ n, P n) := by
  intro h
  have hP := h (fun n => n ≤ 0) (by omega) (by intro n hn; omega)
  have := hP 1
  omega
#print axioms sequences_b011

theorem sequences_b012 : ¬ (∀ P : Nat → Prop, P 1 → (∀ n, P n → P (n + 2)) → ∀ n, P n) := by
  intro h
  have hP := h (fun n => n ≠ 0) (by omega) (by intro n hn; omega)
  have := hP 0
  omega
#print axioms sequences_b012

theorem sequences_b013 : ¬ (∀ P : Nat → Prop, P 1 → (∀ n, P (n + 1) → P n) → ∀ n, P n) := by
  intro h
  have hP := h (fun n => n = 0 ∨ n = 1) (by omega) (by intro n hn; omega)
  have := hP 2
  omega
#print axioms sequences_b013

theorem sequences_b014 : ¬ (∀ P : Nat → Prop, (∀ n, (∀ k, n < k → P k) → P n) → ∀ n, P n) := by
  intro h
  have hstep : ∀ n, (∀ k, n < k → k = 0) → n = 0 := by
    intro n hn
    match n with
    | 0 => rfl
    | k + 1 =>
      have := hn (k + 2) (by omega)
      omega
  have hP := h (fun n => n = 0) hstep
  have := hP 1
  omega
#print axioms sequences_b014

theorem sequences_b015 : ¬ (∀ f : Nat → Nat, (∀ n, f (n + 2) = f n) → ∀ n, f n ≤ f (n + 1)) := by
  intro h
  have hper : ∀ n, (fun k : Nat => k % 2) (n + 2) = (fun k : Nat => k % 2) n := by
    intro n
    show (n + 2) % 2 = n % 2
    rw [Nat.add_mod]
    simp
  have hres := h (fun k => k % 2) hper 1
  simp at hres
#print axioms sequences_b015

theorem sequences_b016 : ¬ (∀ f : Nat → Nat, ∀ p : Nat, 0 < p → (∀ n, f (n + p) = f n) → ∀ n, f (n + 1) = f n) := by
  intro h
  have hper : ∀ n, (fun k : Nat => k % 2) (n + 2) = (fun k : Nat => k % 2) n := by
    intro n
    show (n + 2) % 2 = n % 2
    rw [Nat.add_mod]
    simp
  have hres := h (fun k => k % 2) 2 (by omega) hper 0
  simp at hres
#print axioms sequences_b016

theorem sequences_b017 : ¬ (∀ f : Nat → Nat, (∀ n, f (n + 2) = f n) → Function.Injective f) := by
  intro h
  have hinj := h (fun _ => 0) (by intro n; rfl)
  have h02 : (0 : Nat) = 2 := hinj rfl
  omega
#print axioms sequences_b017

theorem sequences_b018 : ¬ (∀ f : Nat → Nat, ∀ p N : Nat, (∀ n, N ≤ n → f (n + p) = f n) → ∀ n, f (n + p) = f n) := by
  intro h
  let f : Nat → Nat := fun n => if n = 0 then 1 else 0
  have hper : ∀ n, 1 ≤ n → f (n + 1) = f n := by
    intro n hn
    have hn1 : n ≠ 0 := by omega
    have hn2 : n + 1 ≠ 0 := by omega
    simp [f, hn1, hn2]
  have hres := h f 1 1 hper 0
  simp [f] at hres
#print axioms sequences_b018

theorem sequences_b019 : ¬ (∀ f : Nat → Nat, ∃ p, 0 < p ∧ ∀ n, f (n + p) = f n) := by
  intro h
  obtain ⟨p, hp, hper⟩ := h (fun n => n)
  have h0 := hper 0
  simp at h0
  omega
#print axioms sequences_b019

theorem sequences_b020 : ¬ (∀ f : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → ∀ n, f n = f 0) := by
  intro h
  have hres := h (fun n => n) (by intro n; simp) 1
  simp at hres
#print axioms sequences_b020

theorem sequences_b021 : ¬ (∀ f : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → ∀ n, f n < f (n + 1)) := by
  intro h
  have hres := h (fun _ => 0) (by intro n; simp) 0
  omega
#print axioms sequences_b021

theorem sequences_b022 : ¬ (∀ f : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → f 0 = 0) := by
  intro h
  have hres := h (fun n => n + 1) (by intro n; omega)
  omega
#print axioms sequences_b022

theorem sequences_b023 : ¬ (∀ f : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → Function.Surjective f) := by
  intro h
  have hsurj := h (fun n => n + 1) (by intro n; omega)
  obtain ⟨n, hn⟩ := hsurj 0
  change n + 1 = 0 at hn
  omega
#print axioms sequences_b023

theorem sequences_b024 : ¬ (∀ f : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → Function.Injective f) := by
  intro h
  have hinj := h (fun _ => 0) (by intro n; simp)
  have h01 : (0 : Nat) = 1 := hinj (show (fun _ : Nat => 0) 0 = (fun _ : Nat => 0) 1 from rfl)
  omega
#print axioms sequences_b024

theorem sequences_b025 : ¬ (∀ f : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → ∃ n, f n = n) := by
  intro h
  obtain ⟨n, hn⟩ := h (fun n => n + 1) (by intro n; omega)
  omega
#print axioms sequences_b025

theorem sequences_b026 : ¬ (∀ f : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → ∀ n, f n ≤ n) := by
  intro h
  have hres := h (fun n => n + 1) (by intro n; omega) 0
  omega
#print axioms sequences_b026

theorem sequences_b027 : ¬ (∀ f : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → ∀ n, n ≤ f n) := by
  intro h
  have hres := h (fun _ => 0) (by intro n; simp) 1
  omega
#print axioms sequences_b027

theorem sequences_b028 : ¬ (∀ f : Nat → Nat, (∀ n, f (n + 1) ≤ f n) → ∀ n, f n ≤ f (n + 1)) := by
  intro h
  have hres := h (fun n => 1 - n) (by intro n; omega) 0
  omega
#print axioms sequences_b028

theorem sequences_b029 : ¬ (∀ f : Nat → Nat, (∀ n, f (n + 1) ≤ f n) → ∀ n, f n = 0) := by
  intro h
  have hres := h (fun _ => 1) (by intro n; simp) 0
  omega
#print axioms sequences_b029

theorem sequences_b030 : ¬ (∀ f : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → ∃ M, ∀ n, f n ≤ M) := by
  intro h
  obtain ⟨M, hM⟩ := h (fun n => n) (by intro n; simp)
  have hM' := hM (M + 1)
  omega
#print axioms sequences_b030

theorem sequences_b031 : ¬ (∀ f : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → ∃ N, ∀ n, N ≤ n → f n = f N) := by
  intro h
  obtain ⟨N, hN⟩ := h (fun n => n) (by intro n; simp)
  have hN' := hN (N + 1) (by omega)
  simp at hN'
#print axioms sequences_b031

theorem sequences_b032 : ¬ (∀ f : Nat → Nat, (∀ n, f n < f (n + 1)) → ∀ n, f n = n + f 0) := by
  intro h
  have hres := h (fun n => 2 * n) (by intro n; omega) 1
  omega
#print axioms sequences_b032

theorem sequences_b033 : ¬ (∀ f : Nat → Nat, (∀ n, f n < f (n + 1)) → ∃ n, f n = n) := by
  intro h
  obtain ⟨n, hn⟩ := h (fun n => n + 1) (by intro n; omega)
  omega
#print axioms sequences_b033

theorem sequences_b034 : ¬ (∀ f g : Nat → Nat, (∀ n, (f ∘ g) n ≤ (f ∘ g) (n + 1)) → ∀ n, f n ≤ f (n + 1)) := by
  intro h
  let f : Nat → Nat := fun n => if n = 0 then 1 else 0
  let g : Nat → Nat := fun _ => 0
  have hmono : ∀ n, (f ∘ g) n ≤ (f ∘ g) (n + 1) := by
    intro n
    simp [Function.comp, f, g]
  have hres := h f g hmono 0
  simp [f] at hres
#print axioms sequences_b034

theorem sequences_b035 : ¬ (∀ f g : Nat → Nat, Function.Injective (f ∘ g) → Function.Injective f) := by
  intro h
  let f : Nat → Nat := fun n => n - 1
  let g : Nat → Nat := fun n => n + 1
  have hcomp : Function.Injective (f ∘ g) := by
    intro a b hab
    simp [Function.comp, f, g] at hab
    exact hab
  have hinj := h f g hcomp
  have h01 : f 0 = f 1 := by simp [f]
  have := hinj h01
  omega
#print axioms sequences_b035

theorem sequences_b036 : ¬ (∀ f : Nat → Nat, ∃ n, f n = n) := by
  intro h
  obtain ⟨n, hn⟩ := h (fun n => n + 1)
  omega
#print axioms sequences_b036

theorem sequences_b037 : ¬ (∀ f : Nat → Nat, (∀ n, f (f n) = f n) → ∀ n, f n = n) := by
  intro h
  have hres := h (fun _ => 0) (by intro n; rfl) 1
  omega
#print axioms sequences_b037

theorem sequences_b038 : ¬ (∀ f : Nat → Nat, (∀ n, f (f n) = f n) → Function.Injective f) := by
  intro h
  have hinj := h (fun _ => 0) (by intro n; rfl)
  have h01 : (0 : Nat) = 1 := hinj (show (fun _ : Nat => 0) 0 = (fun _ : Nat => 0) 1 from rfl)
  omega
#print axioms sequences_b038

theorem sequences_b039 : ¬ (∀ f : Nat → Nat, (∃ a, f (f a) = a ∧ f a ≠ a) → ∀ n, f n ≠ n) := by
  intro h
  let f : Nat → Nat := fun n => if n = 0 then 1 else if n = 1 then 0 else n
  have hcycle : ∃ a, f (f a) = a ∧ f a ≠ a := by
    refine ⟨0, ?_, ?_⟩
    · simp [f]
    · simp [f]
  have hres := h f hcycle 2
  simp [f] at hres
#print axioms sequences_b039

theorem sequences_b040 : ¬ (∀ f : Nat → Nat, (∀ n, f (f n) = f n) → ∀ a b, f a = a → f b = b → a = b) := by
  intro h
  have hfix := h (fun n => n) (by intro n; rfl)
  have heq := hfix 0 1 rfl rfl
  omega
#print axioms sequences_b040

theorem sequences_b041 : ¬ (∀ f : Nat → Nat, (∀ n, f (f n) = f n) → Function.Surjective f) := by
  intro h
  have hsurj := h (fun _ => 0) (by intro n; rfl)
  obtain ⟨n, hn⟩ := hsurj 1
  simp at hn
#print axioms sequences_b041

theorem sequences_b042 : ¬ (∀ f : Nat → Nat, (∀ n, f (f n) = n) → ∀ n, f n = n) := by
  intro h
  let f : Nat → Nat := fun n => if n = 0 then 1 else if n = 1 then 0 else n
  have hinv : ∀ n, f (f n) = n := by
    intro n
    by_cases h0 : n = 0
    · subst n
      simp [f]
    · by_cases h1 : n = 1
      · subst n
        simp [f]
      · simp [f, h0, h1]
  have hres := h f hinv 0
  simp [f] at hres
#print axioms sequences_b042

theorem sequences_b043 : ¬ (∀ f : Nat → Nat, ∃ n p, 0 < p ∧ Nat.repeat f p n = n) := by
  intro h
  obtain ⟨n, p, hp, hper⟩ := h (fun k => k + 1)
  have hrepeat : ∀ k, Nat.repeat (fun k : Nat => k + 1) k n = n + k := by
    intro k
    induction k with
    | zero => simp [Nat.repeat]
    | succ k ih =>
      simp [Nat.repeat, ih]
      omega
  have hk := hrepeat p
  rw [hper] at hk
  omega
#print axioms sequences_b043

theorem sequences_b044 : ¬ (∀ f : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → ∀ a b, f a = a → f b = b → a = b) := by
  intro h
  have hfix := h (fun n => n) (by intro n; simp)
  have heq := hfix 0 1 rfl rfl
  omega
#print axioms sequences_b044

theorem sequences_b045 : ¬ (∀ f : Nat → Nat, (∀ n, f n ≤ f (n + 1)) → (∀ n, f (f n) = f n) → ∀ n, f n = f 0) := by
  intro h
  let f : Nat → Nat := fun n => if n = 0 then 0 else 1
  have hmono : ∀ n, f n ≤ f (n + 1) := by
    intro n
    by_cases h0 : n = 0
    · subst n; simp [f]
    · have h1 : n + 1 ≠ 0 := by omega
      simp [f, h0, h1]
  have hidem : ∀ n, f (f n) = f n := by
    intro n
    by_cases h0 : n = 0
    · subst n; simp [f]
    · have h1 : f n = 1 := by simp [f, h0]
      have h2 : f 1 = 1 := by simp [f]
      rw [h1, h2]
  have hres := h f hmono hidem 1
  simp [f] at hres
#print axioms sequences_b045

theorem sequences_b046 : ¬ (∀ f : Nat → Nat, ∀ a, (∀ n, f n ≤ f (n + 1)) → f a = a → f (a + 1) = a + 1) := by
  intro h
  have hres := h (fun _ => 0) 0 (by intro n; simp) rfl
  omega
#print axioms sequences_b046

theorem sequences_b047 : ¬ (∀ f g : Nat → Nat, (∀ n, f (g n) = g (f n)) → (∃ a, f a = a) → ∃ b, g b = b) := by
  intro h
  have hcomm : ∀ n, (fun k : Nat => k) ((fun k : Nat => k + 1) n) = (fun k : Nat => k + 1) ((fun k : Nat => k) n) := by
    intro n; rfl
  have hfix : ∃ a, (fun k : Nat => k) a = a := ⟨0, rfl⟩
  obtain ⟨b, hb⟩ := h (fun k => k) (fun k => k + 1) hcomm hfix
  omega
#print axioms sequences_b047

theorem sequences_b048 : ¬ (∀ f : Nat → Nat, ∀ a n, Nat.repeat f n a = a → f a = a) := by
  intro h
  let f : Nat → Nat := fun k => if k = 0 then 1 else 0
  have h2 : Nat.repeat f 2 0 = 0 := by simp [Nat.repeat, f]
  have hres := h f 0 2 h2
  simp [f] at hres
#print axioms sequences_b048

theorem sequences_b049 : ¬ (∀ f : Nat → Nat, ∀ p : Nat, 0 < p → (∀ n, f (n + p) = f n) → ∀ n, f n ≤ f 0) := by
  intro h
  have hper : ∀ n, (fun k : Nat => k % 2) (n + 2) = (fun k : Nat => k % 2) n := by
    intro n
    show (n + 2) % 2 = n % 2
    rw [Nat.add_mod]
    simp
  have hres := h (fun k => k % 2) 2 (by omega) hper 1
  simp at hres
#print axioms sequences_b049

theorem sequences_b050 : ¬ (∀ f : Nat → Nat, ∀ p N : Nat, 0 < p → (∀ n, N ≤ n → f (n + p) = f n) → ∃ M c, ∀ n, M ≤ n → f n = c) := by
  intro h
  have hper : ∀ n, 0 ≤ n → (fun k : Nat => k % 2) (n + 2) = (fun k : Nat => k % 2) n := by
    intro n _
    show (n + 2) % 2 = n % 2
    rw [Nat.add_mod]
    simp
  obtain ⟨M, c, hM⟩ := h (fun k => k % 2) 2 0 (by omega) hper
  have h0 := hM (2 * M) (by omega)
  have h1 := hM (2 * M + 1) (by omega)
  have h2 : (2 * M + 1) % 2 = 1 := by omega
  have h3 : (2 * M) % 2 = 0 := by omega
  rw [h3] at h0
  rw [h2] at h1
  omega
#print axioms sequences_b050
