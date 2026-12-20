import Euler

theorem refuteFourth : ¬ (∀ a b c d : Nat, 0 < a → 0 < b → 0 < c → 0 < d →
    a^4 + b^4 + c^4 ≠ d^4) := by
  obtain ⟨a,b,c,d,ha,hb,hc,hd,eq⟩ := fourth
  exact fun h => h a b c d ha hb hc hd eq

theorem refuteFifth : ¬ (∀ a b c d e : Nat, 0 < a → 0 < b → 0 < c → 0 < d → 0 < e →
    a^5 + b^5 + c^5 + d^5 ≠ e^5) := by
  obtain ⟨a,b,c,d,e,ha,hb,hc,hd,he,eq⟩ := fifth
  exact fun h => h a b c d e ha hb hc hd he eq
#print axioms refuteFourth
#print axioms refuteFifth
