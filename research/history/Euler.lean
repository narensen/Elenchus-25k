theorem fourth : ∃ a b c d : Nat, 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d ∧
    a^4 + b^4 + c^4 = d^4 := by
  exact ⟨95800,217519,414560,422481,by decide⟩

theorem fifth : ∃ a b c d e : Nat, 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d ∧ 0 < e ∧
    a^5 + b^5 + c^5 + d^5 = e^5 := by
  exact ⟨27,84,110,133,144,by decide⟩

#print axioms fourth
#print axioms fifth

theorem elkies : ∃ a b c d : Nat, 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d ∧
    a^4 + b^4 + c^4 = d^4 := by
  exact ⟨2682440,15365639,18796760,20615673,by decide⟩
#print axioms elkies
