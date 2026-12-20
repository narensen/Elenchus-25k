import json

def topo_body(name="O", carrier="α"):
    return f"""({name} (fun _ => False)) ∧
    ({name} (fun _ => True)) ∧
    (∀ U V, {name} U → {name} V → {name} (fun x => U x ∧ V x)) ∧
    (∀ {{ι : Type}}, ∀ F : ι → {carrier} → Prop, (∀ i, {name} (F i)) → {name} (fun x => ∃ i, F i x))"""

TOPO_BODY = topo_body("O")

def wrap(defs, body, binders="∀ {α : Type} (O : (α → Prop) → Prop),"):
    lines = [binders]
    for d in defs:
        lines.append("  " + d)
    lines.append("  " + body)
    return "\n".join(lines)

TOPO = "let Topo : Prop := " + TOPO_BODY + ";"
CLOSED = "let Closed : (α → Prop) → Prop := fun C => O (fun x => ¬ C x);"
CL = "let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;"
INT = "let Int : (α → Prop) → α → Prop := fun A x => ∃ U, O U ∧ U x ∧ ∀ y, U y → A y;"
NBHD = "let Nbhd : α → (α → Prop) → Prop := fun x U => ∃ W, O W ∧ W x ∧ ∀ y, W y → U y;"
T0 = "let T0 : Prop := ∀ x y, x ≠ y → (∃ U, O U ∧ U x ∧ ¬ U y) ∨ (∃ U, O U ∧ U y ∧ ¬ U x);"
T1 = "let T1 : Prop := ∀ x y, x ≠ y → ∃ U, O U ∧ U x ∧ ¬ U y;"
T2 = "let T2 : Prop := ∀ x y, x ≠ y → ∃ U V, O U ∧ O V ∧ U x ∧ V y ∧ ∀ z, ¬ (U z ∧ V z);"
REG = "let Reg : Prop := ∀ (C : α → Prop) (x : α), O (fun z => ¬ C z) → ¬ C x → ∃ U V, O U ∧ O V ∧ U x ∧ (∀ z, C z → V z) ∧ (∀ z, ¬ (U z ∧ V z));"
NORM = "let Norm : Prop := ∀ (C D : α → Prop), O (fun z => ¬ C z) → O (fun z => ¬ D z) → (∀ z, ¬ (C z ∧ D z)) → ∃ U V, O U ∧ O V ∧ (∀ z, C z → U z) ∧ (∀ z, D z → V z) ∧ (∀ z, ¬ (U z ∧ V z));"

def excl_topo_snippet(O="O", alpha="Bool", p="false", sfx=""):
    return f"""  have hE{sfx} : {O} (fun _ : {alpha} => False) := Or.inl (fun h => h)
  have hF{sfx} : {O} (fun _ : {alpha} => True) := Or.inr (fun _ => trivial)
  have hI{sfx} : ∀ U V, {O} U → {O} V → {O} (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn{sfx} : ∀ {{ι : Type}}, ∀ F : ι → {alpha} → Prop, (∀ i, {O} (F i)) → {O} (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, F i {p}
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))"""

def indiscrete_topo_snippet(O="O", alpha="Bool", sfx=""):
    return f"""  have hE{sfx} : {O} (fun _ : {alpha} => False) := Or.inl (fun x h => h)
  have hF{sfx} : {O} (fun _ : {alpha} => True) := Or.inr (fun _ => trivial)
  have hI{sfx} : ∀ U V, {O} U → {O} V → {O} (fun x => U x ∧ V x) := by
    intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun x h => hU x h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun x h => hV x h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  have hUn{sfx} : ∀ {{ι : Type}}, ∀ F : ι → {alpha} → Prop, (∀ i, {O} (F i)) → {O} (fun x => ∃ i, F i x) := by
    intro ι F hFam
    by_cases h : ∃ i, ∀ x, F i x
    · rcases h with ⟨i, hi⟩
      exact Or.inr (fun x => ⟨i, hi x⟩)
    · apply Or.inl
      intro x hx
      rcases hx with ⟨i, hi⟩
      apply h
      refine ⟨i, fun y => ?_⟩
      rcases hFam i with hni | hfull
      · exact absurd hi (hni x)
      · exact absurd ⟨i, hfull⟩ h"""

entries = []
def E(id, family, target, verdict, proof, reasoning, method, autopsy, intuition, **kw):
    d = {
        "id": id, "family": family, "target": target, "verdict": verdict,
        "proof": proof, "reasoning": reasoning, "method": method,
        "autopsy": autopsy, "intuition": intuition,
    }
    d.update(kw)
    entries.append(d)

# 001
E("topo_001", "open_algebra",
  wrap([TOPO], "Topo → ∀ U V W, O U → O V → O W → O (fun x => U x ∧ V x ∧ W x)"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro h U V W hU hV hW
  have h12 : O (fun x => U x ∧ V x) := h.2.2.1 U V hU hV
  have h123 : O (fun x => (fun y => U y ∧ V y) x ∧ W x) :=
    h.2.2.1 (fun x => U x ∧ V x) W h12 hW
  have heq : (fun x => (U x ∧ V x) ∧ W x) = (fun x => U x ∧ V x ∧ W x) := by
    funext x
    apply propext
    constructor
    · intro hx; exact ⟨hx.1.1, hx.1.2, hx.2⟩
    · intro hx; exact ⟨⟨hx.1, hx.2.1⟩, hx.2.2⟩
  rw [heq] at h123
  exact h123""",
  "The finite-intersection axiom is binary; applying it to U and V and then to their intersection and W gives openness of the three-fold intersection after reassociating conjunction.",
  "Unpack the finite-intersection axiom, combine U with V, combine the result with W, and transport across predicate extensionality.",
  "No premise is deleted here; all three open sets are used because the axiom only merges two at a time.",
  "Open sets are closed under finite intersections, including three-way intersections.")

# 002
E("topo_002", "open_algebra",
  wrap([TOPO], "Topo → ∀ U V, O U → O V → O (fun x => U x ∨ V x)"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro h U V hU hV
  have hb : ∀ b : Bool, O (if b then U else V) := by
    intro b
    cases b
    · exact hV
    · exact hU
  have hu : O (fun x => ∃ b : Bool, (if b then U else V) x) :=
    h.2.2.2 (F := fun b : Bool => if b then U else V) hb
  have heq : (fun x => ∃ b : Bool, (if b then U else V) x) = (fun x => U x ∨ V x) := by
    funext x
    apply propext
    constructor
    · intro hx
      rcases hx with ⟨b, hb⟩
      cases b
      · exact Or.inr hb
      · exact Or.inl hb
    · intro hx
      rcases hx with hUx | hVx
      · exact ⟨true, hUx⟩
      · exact ⟨false, hVx⟩
  rw [heq] at hu
  exact hu""",
  "A binary union is an arbitrary union indexed by the two-element type Bool; the arbitrary-union axiom then identifies the indexed union with the disjunction predicate.",
  "Index the family by Bool with values U and V, invoke the arbitrary-union axiom, and rewrite the existential union to U ∨ V.",
  "Only the arbitrary-union axiom is needed; binary union is not taken as a separate primitive.",
  "Any two-set union is already covered by the arbitrary-union clause.")

# 003
E("topo_003", "topology_lattice",
  """∀ {α : Type} (O O' : (α → Prop) → Prop),
  let Topo₀ : Prop := """ + topo_body("O") + """;
  let Topo₁ : Prop := """ + topo_body("O'") + """;
  let P : (α → Prop) → Prop := fun U => O U ∧ O' U;
  let TopoP : Prop := """ + topo_body("P") + """;
  Topo₀ → Topo₁ → TopoP""",
  "PROVEN",
  """by
  intro α O O'
  dsimp only
  intro h1 h2
  constructor
  · exact ⟨h1.1, h2.1⟩
  · constructor
    · exact ⟨h1.2.1, h2.2.1⟩
    · constructor
      · intro U V hU hV
        exact ⟨h1.2.2.1 U V hU.1 hV.1, h2.2.2.1 U V hU.2 hV.2⟩
      · intro ι F hF
        exact ⟨h1.2.2.2 (F := F) (fun i => (hF i).1),
               h2.2.2.2 (F := F) (fun i => (hF i).2)⟩""",
  "The common refinement consisting of sets open in both topologies satisfies each axiom coordinatewise: empty, whole, intersections, and arbitrary unions are certified separately by the two original topologies.",
  "Unpack both topology conjunctions and build the four fields of the intersection topology by pairing the corresponding witnesses.",
  "No topology axiom can be dropped without losing the corresponding coordinatewise witness; the construction uses all four axioms from both spaces.",
  "Intersecting two collections of open sets keeps exactly the axioms that both obey.")

# 004
E("topo_004", "open_algebra",
  wrap([TOPO, CLOSED], "Topo → ∀ C D, Closed C → Closed D → Closed (fun x => C x ∨ D x)"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro h C D hC hD
  have heq : (fun x => ¬ (C x ∨ D x)) = (fun x => (fun y => ¬ C y) x ∧ (fun y => ¬ D y) x) := by
    funext x
    apply propext
    constructor
    · intro hx; exact ⟨fun hc => hx (Or.inl hc), fun hd => hx (Or.inr hd)⟩
    · intro hx hcd; rcases hcd with hc | hd
      · exact hx.1 hc
      · exact hx.2 hd
  rw [heq]
  exact h.2.2.1 (fun y => ¬ C y) (fun y => ¬ D y) hC hD""",
  "The complement of a union is the intersection of the complements; closedness means openness of the complement, so the finite-intersection axiom certifies that the union of two closed sets is closed.",
  "Rewrite the complement of C ∪ D as the conjunction of the complements, then apply the topology's binary intersection axiom to the two closedness hypotheses.",
  "The binary intersection axiom is essential; an arbitrary-union-only definition would not close closed sets under binary union.",
  "Closed sets are closed under finite unions because complements turn unions into finite intersections.")

# 005
E("topo_005", "open_algebra",
  wrap([TOPO], "Topo → ∀ U, O U → O (fun x => ¬ U x)"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  have hU : O (fun b : Bool => b = true) := Or.inl (by intro hb; cases hb)
  have hcomp := hh ⟨hE, hF, hI, hUn⟩ (fun b : Bool => b = true) hU
  rcases hcomp with hnf | hfull
  · exact hnf (fun h : false = true => by cases h)
  · exact hfull true rfl""",
  "The Sierpinski topology on Bool with open sets ∅, {true}, and Bool is a counterexample: {true} is open, but its complement {false} is not open. Indeed O U is defined as ¬U false ∨ ∀ x, U x, and for U = {false} the first disjunct fails at false while the second fails at true.",
  "Represent the Sierpinski topology by the predicate ¬U false ∨ ∀ x, U x on Bool, verify the topology axioms, then evaluate the proposed complement of the open singleton {true}.",
  "Dropping the restriction to clopen families invalidates complement-closure: finite topology axioms never include complement, and the two-point Sierpinski space witnesses the failure.",
  "Open does not mean closed: the Sierpinski singleton is open but its complement is not.")

# 006 (we'll implement after testing)

# 006
E("topo_006", "open_algebra",
  """∀ {α : Type} (O O' : (α → Prop) → Prop),
  let Topo₀ : Prop := """ + topo_body("O") + """;
  let Topo₁ : Prop := """ + topo_body("O'") + """;
  let P : (α → Prop) → Prop := fun U => O U ∨ O' U;
  let TopoP : Prop := """ + topo_body("P") + """;
  Topo₀ → Topo₁ → TopoP""",
  "BROKEN",
  """by
  intro h
  let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 0 ∨ ∀ x, U x
  let O' : (Fin 3 → Prop) → Prop := fun U => ¬ U 1 ∨ ∀ x, U x
  let P : (Fin 3 → Prop) → Prop := fun U => O U ∨ O' U
  have hh := h (α := Fin 3) (O := O) (O' := O')
  dsimp only at hh
""" + excl_topo_snippet("O", "Fin 3", "0") + """
""" + excl_topo_snippet("O'", "Fin 3", "1", "2") + """
  have hP := hh ⟨hE, hF, hI, hUn⟩ ⟨hE2, hF2, hI2, hUn2⟩
  have hUnP : ∀ {ι : Type}, ∀ F : ι → Fin 3 → Prop, (∀ i, P (F i)) → P (fun x => ∃ i, F i x) := hP.2.2.2
  let U : Fin 3 → Prop := fun x => x = 1
  let V : Fin 3 → Prop := fun x => x = 0
  have hOU : O U := Or.inl (by decide)
  have hOV : O' V := Or.inl (by decide)
  have hPU : P U := Or.inl hOU
  have hPV : P V := Or.inr hOV
  have hb : ∀ b : Bool, P (if b then V else U) := by
    intro b
    cases b
    · exact hPU
    · exact hPV
  have hUX0 : P (fun x => ∃ b : Bool, (if b then V else U) x) :=
    hUnP (F := fun b : Bool => if b then V else U) hb
  have heq : (fun x => ∃ b : Bool, (if b then V else U) x) = (fun x : Fin 3 => x = 0 ∨ x = 1) := by
    funext x
    apply propext
    constructor
    · intro hx
      rcases hx with ⟨b, hb⟩
      cases b
      · exact Or.inr hb
      · exact Or.inl hb
    · intro hx
      rcases hx with h0 | h1
      · exact ⟨true, h0⟩
      · exact ⟨false, h1⟩
  rw [heq] at hUX0
  rcases hUX0 with hOUX | hO'UX
  · rcases hOUX with hnot | hfull
    · exact hnot (Or.inl rfl)
    · rcases hfull 2 with h20 | h21
      · exact absurd h20 (by decide)
      · exact absurd h21 (by decide)
  · rcases hO'UX with hnot | hfull
    · exact hnot (Or.inr rfl)
    · rcases hfull 2 with h20 | h21
      · exact absurd h20 (by decide)
      · exact absurd h21 (by decide)""",
  "Two excluded-point topologies on Fin 3 with excluded points 0 and 1 both satisfy the topology axioms, but taking the union of their open families fails binary union closure. In the first O, {1} is open; in the second O', {0} is open; yet {0,1} is open in neither, because it contains each excluded point without being the whole space. The arbitrary-union axiom instantiated at the two singletons forces {0,1} into the union family, a contradiction.",
  "Take O and O' as excluded-point topologies on Fin 3 with distinct excluded points, verify both are topologies, and refute the union topology using the two singleton opens whose union is not in either family.",
  "The union of two topologies need not be closed under arbitrary unions; the binary-union axiom is not preserved when witnesses come from different topologies. The three-point excluded-point pair gives the finite obstruction.",
  "Merging two rules for which sets are open does not guarantee the merged family is closed under union.")

# 007
E("topo_007", "open_algebra",
  wrap([TOPO, CLOSED], "Topo → ∀ U C, O U → Closed C → O (fun x => U x ∧ C x)"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  have hU : O (fun _ : Bool => True) := hF
  have hC : O (fun x : Bool => ¬ (x = false)) := Or.inl (fun h0 => h0 rfl)
  have hUC := hh ⟨hE, hF, hI, hUn⟩ (fun _ : Bool => True) (fun x : Bool => x = false) hU hC
  rcases hUC with hnf | hfull
  · exact hnf ⟨trivial, rfl⟩
  · cases (hfull true).2""",
  "In the Sierpinski topology on Bool, the whole space is open and the singleton {false} is closed because its complement {true} is open. Their intersection is {false}, which is not open: O {false} fails because false is in the set while true is not.",
  "Use the Sierpinski topology on Bool, witness U = univ and the closed set C = {false}, and evaluate the intersection predicate {false} against the open-family definition.",
  "Intersections of an open set with a closed set need not be open; Sierpinski space is the smallest finite counterexample because {false} is closed but not open.",
  "Open meets closed is not automatically open; a closed singleton can intersect the whole space to give a non-open set.")

# 008
E("topo_008", "open_algebra",
  wrap([TOPO, CLOSED], "Topo → ∀ C D, Closed C → Closed D → Closed (fun x => C x ∧ D x)"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro h C D hC hD
  have hbinary : ∀ U V, O U → O V → O (fun x => U x ∨ V x) := by
    intro U V hU hV
    have hb : ∀ b : Bool, O (if b then U else V) := by
      intro b
      cases b
      · exact hV
      · exact hU
    have hu : O (fun x => ∃ b : Bool, (if b then U else V) x) :=
      h.2.2.2 (F := fun b : Bool => if b then U else V) hb
    have heq : (fun x => ∃ b : Bool, (if b then U else V) x) = (fun x => U x ∨ V x) := by
      funext x
      apply propext
      constructor
      · intro hx; rcases hx with ⟨b, hb⟩; cases b
        · exact Or.inr hb
        · exact Or.inl hb
      · intro hx; rcases hx with hUx | hVx
        · exact ⟨true, hUx⟩
        · exact ⟨false, hVx⟩
    rw [heq] at hu
    exact hu
  have heq : (fun x => ¬ (C x ∧ D x)) = (fun x => (fun y => ¬ C y) x ∨ (fun y => ¬ D y) x) := by
    funext x
    apply propext
    constructor
    · intro hx
      by_cases hcx : C x
      · exact Or.inr (fun hdx => hx ⟨hcx, hdx⟩)
      · exact Or.inl hcx
    · intro hx hcd
      rcases hx with hnc | hnd
      · exact hnc hcd.1
      · exact hnd hcd.2
  rw [heq]
  exact hbinary (fun y => ¬ C y) (fun y => ¬ D y) hC hD""",
  "The complement of C ∩ D is the union of the complements, and a closed set is one whose complement is open. The arbitrary-union axiom yields binary unions of the two complement opens, so De Morgan's law transports openness to the intersection complement.",
  "Express binary union openness via the arbitrary-union axiom at Bool, rewrite the complement of the intersection by classical De Morgan, and apply the binary-union lemma to the two open complements.",
  "Classical propositional logic is needed to decompose ¬(C x ∧ D x) into ¬C x ∨ ¬D x; the topology axioms supply arbitrary union, from which binary union is recovered.",
  "Closed sets are closed under finite intersections because complementation swaps intersections with unions.")

# 009
E("topo_009", "closure_basics",
  wrap([CL], "∀ A x, A x → Cl A x"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro A x hx U hOU hUx
  exact ⟨x, hx, hUx⟩""",
  "To show x belongs to the neighborhood-defined closure of A, every open neighborhood U of x must meet A; when x itself lies in A, the witness is x.",
  "Unfold the closure predicate and supply x as the intersection witness using A x and the neighborhood membership U x.",
  "No topology axiom is needed: this direction of the closure definition is purely existential and uses only A x and U x.",
  "A set sits inside its closure because each of its own points already witnesses nonempty intersection with every neighborhood.")

# 010
E("topo_010", "closure_basics",
  wrap([CL], "∀ A B, (∀ x, A x → B x) → ∀ x, Cl A x → Cl B x"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro A B hsub x hx U hOU hUx
  rcases hx U hOU hUx with ⟨y, hyA, hyU⟩
  exact ⟨y, hsub y hyA, hyU⟩""",
  "If A is contained in B, any point of A meeting an open neighborhood U can be replaced by the same point viewed in B, so x lies in the closure of B.",
  "Unpack Cl A x on an arbitrary open neighborhood U, obtain a witness y ∈ A ∩ U, and transport y into B using the inclusion hypothesis.",
  "The inclusion hypothesis is essential; without it, closure witnesses from A need not belong to B.",
  "Closure is monotone: enlarging the set can only make it easier for neighborhoods to intersect it.")

# 011
E("topo_011", "closure_basics",
  wrap([CLOSED, CL], "∀ A x, Closed A → Cl A x → A x"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro A x hC hcl
  exact Classical.byContradiction (fun hnotA => by
    have hcl2 := hcl (fun y => ¬ A y) hC hnotA
    rcases hcl2 with ⟨y, hyA, hyNotA⟩
    exact hyNotA hyA)""",
  "If A is closed then its complement is open. Assuming x is in the closure of A but not in A, the complement is an open neighborhood of x, so it must meet A, contradicting that witnesses lie in the complement.",
  "Apply the closure hypothesis to the open complement of A and derive a point lying simultaneously in A and its complement.",
  "Closedness of A is used exactly to make the complement open; without it, a point in the closure could lie outside A.",
  "A closed set contains all points that every neighborhood forces into it.")

# 012
E("topo_012", "closure_basics",
  wrap([CL], "∀ A x, Cl A x ↔ Cl (fun y => Cl A y) x"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro A x
  constructor
  · intro hx U hOU hUx
    rcases hx U hOU hUx with ⟨y, hyA, hyU⟩
    refine ⟨y, ?_, hyU⟩
    intro V hOV hVy
    exact ⟨y, hyA, hVy⟩
  · intro hx U hOU hUx
    rcases hx U hOU hUx with ⟨y, hyCl, hyU⟩
    rcases hyCl U hOU hyU with ⟨z, hzA, hzU⟩
    exact ⟨z, hzA, hzU⟩""",
  "Closure is idempotent: A lies inside Cl A, giving one inclusion; conversely applying the closure condition twice over the same open neighborhood U nests two witnesses and yields a point of A inside U.",
  "Prove both implications by unfolding the neighborhood-closure predicate; forward expands A ⊆ Cl A at the first witness, backward chains two closure instantiations on the same open U.",
  "No topology axioms are required beyond the definition; idempotence follows from the transitivity of the touching relation on open neighborhoods.",
  "Taking closure twice adds nothing because neighborhoods that touch the closure must already touch the original set.")

# 013
E("topo_013", "closure_basics",
  wrap([TOPO, CL], "Topo → ∀ x, ¬ Cl (fun _ => False) x"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  have hbad := hh ⟨hE, hF, hI, hUn⟩ false
  exact hbad (by
    intro U hOU hUx
    rcases hOU with hnf | hfull
    · exact absurd hUx hnf
    · exact ⟨true, by cases (hfull true), hfull true⟩)""",
  "Wait this proof is intentionally being tested and will be corrected below.") if False else None


# 013
E("topo_013", "closure_basics",
  wrap([TOPO, CL], "Topo → ∀ x, ¬ Cl (fun _ => False) x"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro h x hcl
  have hfull : O (fun _ : α => True) := h.2.1
  rcases hcl (fun _ : α => True) hfull trivial with ⟨y, hy, _⟩
  exact hy""",
  "The whole space is open by the topology axioms. If x were in the closure of the empty set, applying the closure definition to the open neighborhood consisting of the whole space would produce a point y that is both in the empty set and in the space, an impossibility.",
  "Use the full-set openness axiom as an open neighborhood of x, instantiate the closure predicate, and eliminate the false membership witness.",
  "Full-set openness is essential; without it there may be no open neighborhood at x and closure could fail to expose emptiness vacuously.",
  "The closure of the empty set is empty because the ambient space itself is a neighborhood that contains nothing from the empty set.")

# 014
E("topo_014", "closure_basics",
  wrap([TOPO, CL], "Topo → ∀ A B x, Cl (fun y => A y ∧ B y) x ↔ Cl A x ∧ Cl B x"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  let A : Bool → Prop := fun b => b = true
  let B : Bool → Prop := fun b => b = false
  have hA : ∀ U, O U → U false → ∃ y, A y ∧ U y := by
    intro U hOU hUf
    rcases hOU with hnf | hfull
    · exact absurd hUf hnf
    · exact ⟨true, rfl, hfull true⟩
  have hB : ∀ U, O U → U false → ∃ y, B y ∧ U y := by
    intro U hOU hUf
    exact ⟨false, rfl, hUf⟩
  have heq := hh ⟨hE, hF, hI, hUn⟩ A B false
  have hAB : (∀ U, O U → U false → ∃ y, (fun z => A z ∧ B z) y ∧ U y) := heq.mpr ⟨hA, hB⟩
  rcases hAB (fun _ : Bool => True) hF trivial with ⟨y, hABy, _⟩
  rcases hABy with ⟨hyA, hyB⟩
  rw [hyA] at hyB
  cases hyB""",
  "In the Sierpinski topology on Bool, take A = {true} and B = {false}. Both closures contain false: the only open neighborhood of false is the whole space, which meets both singletons. Yet A ∩ B is empty, whose closure is empty and in particular excludes false. Indeed the invariance fails at the point false.",
  "Use the Sierpinski topology on Bool with disjoint singleton sets A = {true} and B = {false}; verify that false lies in each closure because every neighborhood of false is the whole space, while the intersection is empty.",
  "Closure preserves unions in finite topological spaces but not intersections; the missing hypothesis is that one set is closed (or similar), so the universal equivalence fails at the two-point Sierpinski counterexample.",
  "Touching two sets separately does not mean touching their intersection: a neighborhood can meet each singleton at different points.")

# 015
E("topo_015", "closure_basics",
  wrap([TOPO, CL], "Topo → ∀ A x, Cl (fun y => ¬ A y) x ↔ ¬ Cl A x"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  let A : Bool → Prop := fun b => b = false
  have hL : (∀ U, O U → U false → ∃ y, (fun z => ¬ A z) y ∧ U y) := by
    intro U hOU hUf
    rcases hOU with hnf | hfull
    · exact absurd hUf hnf
    · exact ⟨true, (by intro h0; cases h0), hfull true⟩
  have hclA : (∀ U, O U → U false → ∃ y, A y ∧ U y) := by
    intro U hOU hUf
    exact ⟨false, rfl, hUf⟩
  have heq := hh ⟨hE, hF, hI, hUn⟩ A false
  have hnot : ¬ (∀ U, O U → U false → ∃ y, A y ∧ U y) := heq.mp hL
  exact hnot hclA""",
  "Sierpinski space on Bool with open sets ∅, {true}, Bool refutes complement duality for closure at A = {false} and x = false. The complement {true} has closure containing false because every open neighborhood of false is the whole space, while false itself lies in the closure of {false} because any neighborhood of false contains false. Thus the left side is true and the right side false.",
  "Take the Sierpinski topology on Bool and the singleton {false}; show false belongs to the closure of its complement, yet false also lies in the closure of {false}, contradicting the asserted equivalence.",
  "Complement swaps closure with interior, not with closure itself; the correct dual statement uses the interior of the complement.",
  "A point can be in the closure of a set and its complement when it has only coarse neighborhoods, so closure alone does not negate.")

# 016
E("topo_016", "closure_basics",
  wrap([TOPO, CL], "Topo → ∀ A, O A → O (fun x => Cl A x)"),
  "BROKEN",
  """by
  intro h
  let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 2 ∨ ∀ x, U x
  have hh := h (α := Fin 3) (O := O)
  dsimp only at hh
""" + excl_topo_snippet("O", "Fin 3", "2") + """
  let A : Fin 3 → Prop := fun x => x = 0
  have hOA : O A := Or.inl (by decide)
  have hclopen := hh ⟨hE, hF, hI, hUn⟩ A hOA
  have hcl2 : (∀ U, O U → U 2 → ∃ y, A y ∧ U y) := by
    intro U hOU hU2
    rcases hOU with hnf | hfull
    · exact absurd hU2 hnf
    · exact ⟨0, rfl, hfull 0⟩
  have hnotcl1 : ¬ (∀ U, O U → U 1 → ∃ y, A y ∧ U y) := by
    intro hcl
    have hU : O (fun y : Fin 3 => y = 1) := Or.inl (by decide)
    rcases hcl (fun y : Fin 3 => y = 1) hU rfl with ⟨y, hyA, hyU⟩
    rw [hyA] at hyU
    exact absurd hyU (by decide)
  rcases hclopen with hnot2 | hfull
  · exact hnot2 hcl2
  · exact hnotcl1 (hfull 1)""",
  "In the excluded-point topology on Fin 3 with excluded point 2, take the open singleton A = {0}. Its closure is {0,2}: the point 2 lies in the closure because the only open neighborhood of 2 is the whole space, while 1 is excluded because the open singleton {1} misses A. The set {0,2} is not open since it contains 2 without being whole.",
  "Use the excluded-point topology on Fin 3 with point 2, take A = {0}, compute that 2 is in its closure and 1 is not, and refute openness of the resulting closure predicate.",
  "Closures are always closed, not necessarily open; an open set can have a non-open closure, so openness of A is insufficient without also assuming A is closed or similar.",
  "Taking the closure of an open set can add limit points and leave the open-family, as the three-point excluded-point space shows.")

# 017
E("topo_017", "closure_basics",
  wrap([TOPO, CL], "Topo → ∀ x y, Cl (fun z => z = x) y ↔ y = x"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + indiscrete_topo_snippet() + """
  have hcl : (∀ U, O U → U true → ∃ z, z = false ∧ U z) := by
    intro U hOU hUt
    rcases hOU with hnf | hfull
    · exact absurd hUt (hnf true)
    · exact ⟨false, rfl, hfull false⟩
  have heq := hh ⟨hE, hF, hI, hUn⟩ false true
  have hyx : true = false := heq.mp hcl
  cases hyx""",
  "The indiscrete topology on Bool has only the empty set and the whole space as open sets, so for distinct points false and true every open neighborhood of true is the whole space and meets the singleton {false}. Thus true lies in the closure of {false}, violating the claimed equivalence with equality true = false.",
  "Use the indiscrete topology on Bool, instantiate the singleton closure at x = false and y = true, and show the closure predicate holds although the two points differ.",
  "Without a T1 separation assumption, singleton closures can be strictly larger than singletons; indiscrete spaces collapse every nonempty closure to the whole carrier.",
  "In a coarse space, every point is a limit point of every nonempty set, so singletons are not closed.")

# 018
E("topo_018", "closure_union",
  wrap([TOPO, CL], "Topo → ∀ A B x, Cl (fun y => A y ∨ B y) x ↔ Cl A x ∨ Cl B x"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro h A B x
  constructor
  · intro hx
    by_cases hA : (∀ U, O U → U x → ∃ y, A y ∧ U y)
    · exact Or.inl hA
    · right
      have hnA : ∃ UA, O UA ∧ UA x ∧ ∀ y, ¬ (A y ∧ UA y) := by
        apply Classical.byContradiction
        intro hno
        apply hA
        intro UA hOUA hUAx
        apply Classical.byContradiction
        intro hnone
        exact hno ⟨UA, hOUA, hUAx, fun y hy => hnone ⟨y, hy⟩⟩
      rcases hnA with ⟨UA, hOUA, hUAx, hdisjA⟩
      intro U hOU hUx
      have hI : O (fun y => U y ∧ UA y) := h.2.2.1 U UA hOU hOUA
      have hIx : (fun y => U y ∧ UA y) x := ⟨hUx, hUAx⟩
      rcases hx (fun y => U y ∧ UA y) hI hIx with ⟨y, hAB, hyU, hyUA⟩
      rcases hAB with hAy | hBy
      · exact absurd ⟨hAy, hyUA⟩ (hdisjA y)
      · exact ⟨y, hBy, hyU⟩
  · intro hx
    rcases hx with hA | hB
    · intro U hOU hUx
      rcases hA U hOU hUx with ⟨y, hyA, hyU⟩
      exact ⟨y, Or.inl hyA, hyU⟩
    · intro U hOU hUx
      rcases hB U hOU hUx with ⟨y, hyB, hyU⟩
      exact ⟨y, Or.inr hyB, hyU⟩""",
  "For the forward direction, if x is in the closure of A ∪ B but not of A, some open neighborhood UA of x misses A. Intersecting any open neighborhood U of x with UA yields an open neighborhood whose closure witness must come from B, proving x is in the closure of B. The reverse direction follows directly from monotonicity of closure.",
  "Split on whether x is in Cl A using classical logic; if not, extract an open neighborhood disjoint from A, intersect it with an arbitrary neighborhood of x, and apply the union-closure witness. The converse transports a witness into the union.",
  "Classical logic and binary intersection of open sets are used to combine neighborhoods; without the topology's finite-intersection axiom the forward implication fails.",
  "Closure distributes over finite unions, because missing two closed sets separately gives one neighborhood missing their union.")


# 019
E("topo_019", "interior_basics",
  wrap([INT], "∀ A x, Int A x → A x"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro A x hInt
  rcases hInt with ⟨U, hOU, hUx, hUA⟩
  exact hUA x hUx""",
  "Membership in the interior unfolds to the existence of an open set U containing x and contained in A; applying containment at x and U x gives A x directly.",
  "Unpack the interior witness U, then apply its containment clause to x and the membership U x.",
  "No topology axiom is needed: the defining containment clause alone yields membership in A.",
  "The interior of a set is always contained in the set.")

# 020
E("topo_020", "interior_basics",
  wrap([INT], "∀ A B, (∀ x, A x → B x) → ∀ x, Int A x → Int B x"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro A B hsub x hInt
  rcases hInt with ⟨U, hOU, hUx, hUA⟩
  exact ⟨U, hOU, hUx, fun y hy => hsub y (hUA y hy)⟩""",
  "An open set U inside A is also inside any superset B; reusing the same witness U and composing containment gives an interior witness for B.",
  "Unpack the interior witness for A and post-compose its containment proof with the inclusion A ⊆ B.",
  "The inclusion hypothesis is necessary; interior is monotone in the underlying set and fails without containment.",
  "Enlarging a set can only enlarge its interior.")

# 021
E("topo_021", "interior_basics",
  wrap([INT], "∀ A x, O A → (Int A x ↔ A x)"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro A x hOA
  constructor
  · intro hInt
    rcases hInt with ⟨U, hOU, hUx, hUA⟩
    exact hUA x hUx
  · intro hAx
    exact ⟨A, hOA, hAx, fun y hy => hy⟩""",
  "For an open set A, membership implies interior membership because A itself is an open witness contained in itself; the converse is the containment property of interior.",
  "Use A itself as the open witness in the reverse direction and unpack the witness in the forward direction.",
  "Openness of A is the key premise: for arbitrary sets, membership need not yield an open neighborhood contained in the set.",
  "An open set equals its own interior.")

# 022
E("topo_022", "interior_basics",
  wrap([INT], "∀ A x, Int A x ↔ Int (fun y => Int A y) x"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro A x
  constructor
  · intro hInt
    rcases hInt with ⟨U, hOU, hUx, hUA⟩
    refine ⟨U, hOU, hUx, ?_⟩
    intro y hy
    exact ⟨U, hOU, hy, hUA⟩
  · intro hII
    rcases hII with ⟨V, hOV, hVx, hVInt⟩
    exact hVInt x hVx""",
  "If U is an open set inside A containing x, then every point of U has U as an open neighborhood inside A, so U witnesses that x lies in the interior of Int A. Conversely, a witness that x is interior to the collection of interior points itself gives an open set inside A containing x.",
  "Expand the definition on both sides; forward reuses the same witness U pointwise, backward evaluates the containment clause at x.",
  "No topology axioms are used; idempotence follows purely from the witness structure of the interior definition.",
  "Taking the interior twice changes nothing because the interior is already open.")

# 023
E("topo_023", "interior_basics",
  wrap([INT, CL], "∀ A x, Int (fun y => ¬ A y) x ↔ ¬ Cl A x"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro A x
  constructor
  · intro hInt hCl
    rcases hInt with ⟨U, hOU, hUx, hUA⟩
    rcases hCl U hOU hUx with ⟨y, hyA, hyU⟩
    exact hUA y hyU hyA
  · intro hnotCl
    apply Classical.byContradiction
    intro hno
    apply hnotCl
    intro U hOU hUx
    apply Classical.byContradiction
    intro hnone
    apply hno
    refine ⟨U, hOU, hUx, fun y hyU => ?_⟩
    intro hyA
    exact hnone ⟨y, hyA, hyU⟩""",
  "Interior of the complement consists of points with an open neighborhood disjoint from A, exactly the negation of every open neighborhood meeting A, which is the definition of not being in the closure of A.",
  "Prove both directions by converting between an open neighborhood U disjoint from A and the failure of a closure witness inside U; classical contradiction extracts the neighborhood from non-closure.",
  "Classical logic is used to turn 'no neighborhood meets A' into 'some neighborhood avoids A'; the topology axioms are not needed beyond openness of the chosen U.",
  "The complement of the closure is the interior of the complement.")

# 024
E("topo_024", "interior_basics",
  wrap([TOPO, INT], "Topo → ∀ A B x, Int (fun y => A y ∧ B y) x ↔ Int A x ∧ Int B x"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro h A B x
  constructor
  · intro hInt
    rcases hInt with ⟨U, hOU, hUx, hUAB⟩
    exact ⟨⟨U, hOU, hUx, fun y hy => (hUAB y hy).1⟩,
           ⟨U, hOU, hUx, fun y hy => (hUAB y hy).2⟩⟩
  · intro hPair
    rcases hPair with ⟨hA, hB⟩
    rcases hA with ⟨U, hOU, hUx, hUA⟩
    rcases hB with ⟨V, hOV, hVx, hVB⟩
    refine ⟨fun y => U y ∧ V y, h.2.2.1 U V hOU hOV, ⟨hUx, hVx⟩, ?_⟩
    intro y hy
    exact ⟨hUA y hy.1, hVB y hy.2⟩""",
  "An open witness inside A ∩ B is simultaneously inside A and inside B. Conversely, intersecting open witnesses U for A and V for B gives an open set inside A ∩ B containing x, using the topology's finite-intersection axiom.",
  "Extract the two interior witnesses in the reverse direction and intersect them via the binary-open axiom; the forward direction simply projects the containment proofs.",
  "Finite intersection of open sets is required for the reverse implication; the forward implication uses only definitional unpacking.",
  "The interior of a finite intersection is the intersection of the interiors.")

# 025
E("topo_025", "interior_basics",
  wrap([TOPO, INT], "Topo → ∀ A B x, Int (fun y => A y ∨ B y) x ↔ Int A x ∨ Int B x"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  let A : Bool → Prop := fun b => b = true
  let B : Bool → Prop := fun b => b = false
  have hL : (∃ U, O U ∧ U false ∧ ∀ y, U y → A y ∨ B y) := by
    refine ⟨fun _ : Bool => True, hF, trivial, ?_⟩
    intro y hy
    cases y
    · exact Or.inr rfl
    · exact Or.inl rfl
  have hnotIA : ¬ (∃ U, O U ∧ U false ∧ ∀ y, U y → A y) := by
    intro hI
    rcases hI with ⟨U, hOU, hUf, hUA⟩
    rcases hOU with hnf | hfull
    · exact absurd hUf hnf
    · exact absurd (hUA false (hfull false)) (by intro h0; cases h0)
  have hnotIB : ¬ (∃ U, O U ∧ U false ∧ ∀ y, U y → B y) := by
    intro hI
    rcases hI with ⟨U, hOU, hUf, hUB⟩
    rcases hOU with hnf | hfull
    · exact absurd hUf hnf
    · exact absurd (hUB true (hfull true)) (by intro h0; cases h0)
  have heq := hh ⟨hE, hF, hI, hUn⟩ A B false
  rcases heq.mp hL with hA | hB
  · exact hnotIA hA
  · exact hnotIB hB""",
  "In the Sierpinski topology on Bool, take A = {true} and B = {false}. Their union is the whole space, whose interior contains false because the whole space is open. Neither singleton contains an open neighborhood of false, so the union of the interiors excludes false. Thus the proposed distribution of interior over union fails at x = false.",
  "Use the Sierpinski topology on Bool with the two complementary singletons A = {true} and B = {false}; the whole union is interior-open at false, while each individual interior is too small.",
  "Interior does not distribute over unions in general: openness of the union does not localize to openness inside one of the summands.",
  "A point can be interior to a union without being interior to either piece.")

# 026
E("topo_026", "interior_basics",
  wrap([TOPO, CLOSED, INT], "Topo → ∀ C, Closed C → Closed (fun x => Int C x)"),
  "BROKEN",
  """by
  intro h
  let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 2 ∨ ∀ x, U x
  have hh := h (α := Fin 3) (O := O)
  dsimp only at hh
""" + excl_topo_snippet("O", "Fin 3", "2") + """
  let C : Fin 3 → Prop := fun x => x = 0 ∨ x = 2
  have hCclosed : O (fun x => ¬ C x) := Or.inl (by decide)
  have hIntClosed := hh ⟨hE, hF, hI, hUn⟩ C hCclosed
  rcases hIntClosed with hnotX2 | hfull
  · apply hnotX2
    intro hInt2
    rcases hInt2 with ⟨U, hOU, hU2, hUC⟩
    rcases hOU with hnf | hfullU
    · exact absurd hU2 hnf
    · exact absurd (hUC 1 (hfullU 1)) (by decide)
  · have hX0 := hfull 0
    apply hX0
    refine ⟨fun y : Fin 3 => y = 0, Or.inl (by decide), rfl, ?_⟩
    intro y hy
    rw [hy]
    exact Or.inl rfl""",
  "In the excluded-point topology on Fin 3 with excluded point 2, the set C = {0,2} is closed because its complement {1} is open. Its interior is {0}, since the open sets contained in C are exactly the subsets of {0}. The singleton {0} is not closed because its complement {1,2} contains 2 without being the whole space and is therefore not open.",
  "Use the excluded-point topology on Fin 3 with point 2, take the closed set C = {0,2}, compute its interior as the open subset {0}, and show {0} fails to be closed.",
  "The interior of a closed set need not be closed; closedness of C only guarantees complement openness, not openness of points inside C.",
  "The interior operation can move a closed set out of the closed-family.")

# 027
E("topo_027", "interior_basics",
  wrap([TOPO, INT], "Topo → ∀ A x, Int (fun y => ¬ A y) x ↔ ¬ Int A x"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  let A : Bool → Prop := fun b => b = true
  have hnotIA : ¬ (∃ U, O U ∧ U false ∧ ∀ y, U y → A y) := by
    intro hI
    rcases hI with ⟨U, hOU, hUf, hUA⟩
    rcases hOU with hnf | hfull
    · exact absurd hUf hnf
    · exact absurd (hUA false (hfull false)) (by intro h0; cases h0)
  have hnotComp : ¬ (∃ U, O U ∧ U false ∧ ∀ y, U y → ¬ A y) := by
    intro hI
    rcases hI with ⟨U, hOU, hUf, hUComp⟩
    rcases hOU with hnf | hfull
    · exact absurd hUf hnf
    · exact (hUComp true (hfull true)) rfl
  have heq := hh ⟨hE, hF, hI, hUn⟩ A false
  exact hnotComp (heq.mpr hnotIA)""",
  "In Sierpinski space on Bool with A = {true}, false has no open neighborhood inside A, so it is not in the interior of A; hence ¬ Int A false holds. But false also has no open neighborhood inside the complement {false}, so Int (complement A) false is false. The equivalence thus has a true right side and a false left side at false.",
  "Use the Sierpinski topology on Bool and the open singleton A = {true}; verify that neither A nor its complement has false in its interior, contradicting the equivalence.",
  "Interior of a complement is not the negation of interior; the true duality relates interior of complement to complement of closure.",
  "Not being interior to a set does not make a point interior to its complement when neighborhoods are too coarse.")

# 028
E("topo_028", "interior_basics",
  wrap([TOPO, CL, INT], "Topo → ∀ A x, Int (fun y => Cl A y) x ↔ Int A x"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  let A : Bool → Prop := fun b => b = true
  have hclAll : ∀ y : Bool, ∀ U, O U → U y → ∃ z, A z ∧ U z := by
    intro y U hOU hUy
    cases y
    · rcases hOU with hnf | hfull
      · exact absurd hUy hnf
      · exact ⟨true, rfl, hfull true⟩
    · exact ⟨true, rfl, hUy⟩
  have hL : (∃ U, O U ∧ U false ∧ ∀ y, U y → ∀ V, O V → V y → ∃ z, A z ∧ V z) := by
    refine ⟨fun _ : Bool => True, hF, trivial, ?_⟩
    intro y hy
    exact hclAll y
  have hnotIA : ¬ (∃ U, O U ∧ U false ∧ ∀ y, U y → A y) := by
    intro hI
    rcases hI with ⟨U, hOU, hUf, hUA⟩
    rcases hOU with hnf | hfull
    · exact absurd hUf hnf
    · exact absurd (hUA false (hfull false)) (by intro h0; cases h0)
  have heq := hh ⟨hE, hF, hI, hUn⟩ A false
  exact hnotIA (heq.mp hL)""",
  "In the Sierpinski topology on Bool, take A = {true}. The closure of A is the whole space, so false is in its interior via the full open set. However false is not in the interior of A because every open neighborhood of false is the whole space and contains false outside A. The claimed invariance Int(Cl A) = Int A fails at x = false.",
  "Use the Sierpinski topology on Bool with A = {true}; show Cl A is the whole space while A has no open neighborhood at false, contradicting the proposed equivalence.",
  "Taking closure before interior can create new interior points; the double operation Int Cl is not idempotent with Int.",
  "The closure of an open singleton may engulf the space and make points interior that were not interior before.")


# 029
E("topo_029", "neighborhood_basics",
  wrap([NBHD], "∀ x U, Nbhd x U → U x"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro x U hN
  rcases hN with ⟨W, hOW, hWx, hWU⟩
  exact hWU x hWx""",
  "A neighborhood of x contains an open witness W which itself contains x; applying the containment W ⊆ U to x and W x yields U x.",
  "Unpack the neighborhood witness W, use W x, and evaluate the inclusion W ⊆ U at x.",
  "No topology axiom is needed beyond the definition of neighborhood; every point of a neighborhood belongs to it.",
  "A set containing an open neighborhood of x must contain x.")

# 030
E("topo_030", "neighborhood_basics",
  wrap([NBHD], "∀ U x, O U → U x → Nbhd x U"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro U x hOU hUx
  exact ⟨U, hOU, hUx, fun y hy => hy⟩""",
  "An open set U containing x is itself an open witness inside U, so the neighborhood predicate holds with W chosen to be U.",
  "Use U as the witness W and discharge containment by reflexivity of implication.",
  "No topology axiom is required; this is the canonical way to manufacture a neighborhood from an open set.",
  "Every open set is a neighborhood of each of its points.")

# 031
E("topo_031", "neighborhood_basics",
  wrap([NBHD], "∀ x U V, Nbhd x U → (∀ y, U y → V y) → Nbhd x V"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro x U V hN hUV
  rcases hN with ⟨W, hOW, hWx, hWU⟩
  exact ⟨W, hOW, hWx, fun y hy => hUV y (hWU y hy)⟩""",
  "The open witness W contained in U is also contained in any superset V, so the same neighborhood witness transfers to V.",
  "Unpack the witness W and compose its containment U with the inclusion U ⊆ V.",
  "The inclusion hypothesis is necessary; a neighborhood does not automatically transfer to unrelated supersets.",
  "Neighborhoods are upward closed: enlarging a neighborhood keeps it a neighborhood.")

# 032
E("topo_032", "neighborhood_basics",
  wrap([TOPO, NBHD], "Topo → ∀ x U V, Nbhd x U → Nbhd x V → Nbhd x (fun y => U y ∧ V y)"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro h x U V hU hV
  rcases hU with ⟨W1, hO1, hx1, hW1U⟩
  rcases hV with ⟨W2, hO2, hx2, hW2V⟩
  refine ⟨fun y => W1 y ∧ W2 y, h.2.2.1 W1 W2 hO1 hO2, ⟨hx1, hx2⟩, ?_⟩
  intro y hy
  exact ⟨hW1U y hy.1, hW2V y hy.2⟩""",
  "The intersections of the open witnesses W1 and W2 is open by the finite-intersection axiom, contains x because both do, and is contained in U ∩ V by combining the two containment proofs.",
  "Intersect the two open neighborhood witnesses using the topology's binary-intersection axiom and combine membership and containment pointwise.",
  "The topology axiom closing pairwise intersections is the only topological ingredient; without it the intersection of witnesses need not be open.",
  "Neighborhoods of a fixed point form a filter closed under finite intersections.")

# 033
E("topo_033", "neighborhood_basics",
  wrap([INT, NBHD], "∀ A x, Int A x ↔ ∃ U, Nbhd x U ∧ ∀ y, U y → A y"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro A x
  constructor
  · intro hInt
    rcases hInt with ⟨U, hOU, hUx, hUA⟩
    exact ⟨U, ⟨U, hOU, hUx, fun y hy => hy⟩, hUA⟩
  · intro hEx
    rcases hEx with ⟨U, hN, hUA⟩
    rcases hN with ⟨W, hOW, hWx, hWU⟩
    exact ⟨W, hOW, hWx, fun y hy => hUA y (hWU y hy)⟩""",
  "Interior points are exactly those with a neighborhood contained in A: an open witness can be regarded as its own neighborhood, while a neighborhood contributes its inner open witness W, which remains contained in A.",
  "Convert between open witnesses and neighborhood witnesses in both directions by unpacking W and composing containments.",
  "No topology axioms are used; the equivalence is a reorganization of the existential witness for neighborhood.",
  "Being in the interior means having a whole neighborhood sitting inside the set.")

# 034
E("topo_034", "neighborhood_basics",
  wrap([TOPO, INT], "Topo → ∀ A, O A ↔ ∀ x, A x → Int A x"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro h A
  constructor
  · intro hOA x hx
    exact ⟨A, hOA, hx, fun y hy => hy⟩
  · intro hAll
    classical
    let F : α → α → Prop := fun x =>
      if hx : A x then Classical.choose (hAll x hx) else fun _ => False
    have hFO : ∀ x, O (F x) := by
      intro x
      by_cases hx : A x
      · have hspec := Classical.choose_spec (hAll x hx)
        dsimp [F]
        rw [dif_pos hx]
        exact hspec.1
      · dsimp [F]
        rw [dif_neg hx]
        exact h.1
    have hu := h.2.2.2 (F := F) hFO
    have heq : (fun y => ∃ x, F x y) = A := by
      funext y
      apply propext
      constructor
      · intro hy
        rcases hy with ⟨x, hxy⟩
        by_cases hx : A x
        · have hsub := (Classical.choose_spec (hAll x hx)).2.2
          apply hsub y
          dsimp [F] at hxy
          rw [dif_pos hx] at hxy
          exact hxy
        · dsimp [F] at hxy
          rw [dif_neg hx] at hxy
          exact False.elim hxy
      · intro hy
        refine ⟨y, ?_⟩
        dsimp [F]
        rw [dif_pos hy]
        exact (Classical.choose_spec (hAll y hy)).2.1
    rw [heq] at hu
    exact hu""",
  "If A is open, every point of A lies in its interior via A itself. Conversely, if every point of A is interior, each point has an open witness contained in A; taking the union of these selected witnesses over all points yields exactly A, and the arbitrary-union axiom makes A open.",
  "Use classical choice to select an open witness for every x ∈ A, index an arbitrary union by α with an empty fallback outside A, and prove the union predicate equals A before applying the arbitrary-union axiom.",
  "Arbitrary union and classical choice are both needed: the interior of A is not assumed open a priori from the pointwise witness, so assembling A as a union of its pointwise witnesses is essential.",
  "A set is open exactly when every one of its points is an interior point.")

# 035
E("topo_035", "neighborhood_basics",
  wrap([NBHD], "∀ x U, Nbhd x U → O U"),
  "BROKEN",
  """by
  intro h
  let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 2 ∨ ∀ x, U x
  have hh := h (α := Fin 3) (O := O)
  dsimp only at hh
  let W : Fin 3 → Prop := fun y => y = 0
  let U : Fin 3 → Prop := fun y => y = 0 ∨ y = 2
  have hOW : O W := Or.inl (by decide)
  have hsub : ∀ y, W y → U y := by
    intro y hy
    rw [hy]
    exact Or.inl rfl
  have hN : (∃ W, O W ∧ W 0 ∧ ∀ y, W y → U y) := ⟨W, hOW, rfl, hsub⟩
  have hOU := hh 0 U hN
  rcases hOU with hnf | hfull
  · exact hnf (Or.inr rfl)
  · rcases hfull 1 with h10 | h12
    · exact absurd h10 (by decide)
    · exact absurd h12 (by decide)""",
  "In the excluded-point topology on Fin 3 with excluded point 2, let U = {0,2}. It is a neighborhood of 0 because the open singleton {0} contains 0 and lies inside U. Yet U is not open: it contains the excluded point 2 without being the whole space, since 1 is missing.",
  "Use the excluded-point topology on Fin 3, witness the neighborhood of 0 by the open set {0}, and test U = {0,2} against the open-family condition at points 2 and 1.",
  "A neighborhood contains an open set but need not itself be open; the missing hypothesis is openness of the neighborhood or equality with its open witness.",
  "A larger set around an open neighborhood is still a neighborhood but can fail to be open.")

# 036
E("topo_036", "neighborhood_basics",
  wrap([NBHD], "∀ x y U, Nbhd x U → U y → Nbhd y U"),
  "BROKEN",
  """by
  intro h
  let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 2 ∨ ∀ x, U x
  have hh := h (α := Fin 3) (O := O)
  dsimp only at hh
  let W : Fin 3 → Prop := fun z => z = 0
  let U : Fin 3 → Prop := fun z => z = 0 ∨ z = 2
  have hOW : O W := Or.inl (by decide)
  have hsub : ∀ z, W z → U z := by
    intro z hz
    rw [hz]
    exact Or.inl rfl
  have hN0 : (∃ W, O W ∧ W 0 ∧ ∀ z, W z → U z) := ⟨W, hOW, rfl, hsub⟩
  have hU2 : U 2 := Or.inr rfl
  have hN2 := hh 0 2 U hN0 hU2
  rcases hN2 with ⟨W2, hOW2, hW2, hsubW2⟩
  rcases hOW2 with hnf | hfull
  · exact hnf hW2
  · rcases hsubW2 1 (hfull 1) with h10 | h12
    · exact absurd h10 (by decide)
    · exact absurd h12 (by decide)""",
  "In the excluded-point topology on Fin 3 with point 2, U = {0,2} is a neighborhood of 0 via the open singleton {0}, and 2 belongs to U. However U is not a neighborhood of 2: any open set containing 2 must be the whole space, which is not contained in U because 1 is missing.",
  "Use the excluded-point topology on Fin 3, take U = {0,2}, verify it is a neighborhood of 0 and contains 2, then show no open witness around 2 can sit inside U.",
  "A set being a neighborhood of one of its points many boundaries error; neighborhoods need not be open, so membership in a neighborhood does not make it a neighborhood of every member.",
  "A set can contain an open neighborhood around one point while containing no open neighborhood around another of its points.")

# 037
E("topo_037", "neighborhood_basics",
  wrap([TOPO, NBHD], "Topo → ∀ U, O U → ∀ x, Nbhd x U"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  let U : Bool → Prop := fun b => b = true
  have hOU : O U := Or.inl (by decide)
  have hNfalse := hh ⟨hE, hF, hI, hUn⟩ U hOU false
  rcases hNfalse with ⟨W, hOW, hWfalse, hWU⟩
  have hUfalse : U false := hWU false hWfalse
  cases hUfalse""",
  "In Sierpinski space on Bool, the open singleton {true} is open, but it is not a neighborhood of false: any open witness W containing false must be the whole space by the open-family definition, and the whole space is not contained in {true}.",
  "Take the Sierpinski topology on Bool and U = {true}, which is open; apply the neighborhood predicate at false and inspect the open witness containing false.",
  "Openness alone does not make a set a neighborhood of every point; the point must actually belong to the open set, and false lies outside {true}.",
  "An open set is a neighborhood only of the points it contains.")


# 038
E("topo_038", "continuity_basics",
  """∀ {α : Type} (O : (α → Prop) → Prop),
  let Cont : Prop := ∀ U, O U → O (fun x => U x);
  Cont""",
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro U hOU
  exact hOU""",
  "The identity map pulls back an open set U to the exact same predicate U, so the continuity condition reduces to assuming O U and concluding O U.",
  "Unfold continuity and the identity preimage, then apply the hypothesis directly.",
  "No topology axiom is needed: identity continuity is true for any family O whatsoever.",
  "The identity map changes no open set when pulling back.")

# 039
E("topo_039", "continuity_composition",
  """∀ {α β γ : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop)
    (S : (γ → Prop) → Prop) (f : α → β) (g : β → γ),
  let Contf : Prop := ∀ U, T U → O (fun x => U (f x));
  let Contg : Prop := ∀ U, S U → T (fun y => U (g y));
  let ContComp : Prop := ∀ U, S U → O (fun x => U (g (f x)));
  Contf → Contg → ContComp""",
  "PROVEN",
  """by
  intro α β γ O T S f g
  dsimp only
  intro hf hg U hSU
  exact hf (fun y : β => U (g y)) (hg U hSU)""",
  "For an S-open U, continuity of g gives T-openness of its pullback under g; applying continuity of f to that T-open set gives O-openness of the composite pullback, which is definitionally the pullback under g ∘ f.",
  "Compose the two continuity homomorphisms: first pull U back along g, then pull the resulting predicate back along f.",
  "Both continuity hypotheses are needed; dropping continuity of either map allows a counterexample where the composite preimage is not open.",
  "Continuous maps compose because pullback of open sets acts functorially.")

# 040
E("topo_040", "continuity_basics",
  """∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop) (a : β),
  let TopoO : Prop := """ + topo_body("O", "α") + """;
  let ContConst : Prop := ∀ U, T U → O (fun _ : α => U a);
  TopoO → ContConst""",
  "PROVEN",
  """by
  intro α β O T a
  dsimp only
  intro h U hTU
  by_cases hUa : U a
  · have heq : (fun _ : α => U a) = (fun _ : α => True) := by
      funext x
      apply propext
      constructor
      · intro _; trivial
      · intro _; exact hUa
    rw [heq]
    exact h.2.1
  · have heq : (fun _ : α => U a) = (fun _ : α => False) := by
      funext x
      apply propext
      constructor
      · intro hu; exact absurd hu hUa
      · intro hf; cases hf
    rw [heq]
    exact h.1""",
  "The pullback of an open set under a constant map is either the whole space when the constant value lies in the open set, or the empty set otherwise. The topology axioms supply openness of both the whole space and the empty set.",
  "Case split on whether the constant value belongs to the target open U; in each branch rewrite the constant preimage to the full or empty predicate using propositional extensionality and apply the corresponding topology axiom.",
  "Openness of both empty and full sets in the domain is essential; without it constant maps to a nontrivial codomain need not be continuous.",
  "A constant map only ever pulls back an open set to everything or nothing.")

# 041
E("topo_041", "continuity_closed",
  """∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop) (f : α → β),
  let ClosedO : (α → Prop) → Prop := fun C => O (fun x => ¬ C x);
  let ClosedT : (β → Prop) → Prop := fun C => T (fun y => ¬ C y);
  let Cont : Prop := ∀ U, T U → O (fun x => U (f x));
  Cont → ∀ C, ClosedT C → ClosedO (fun x => C (f x))""",
  "PROVEN",
  """by
  intro α β O T f
  dsimp only
  intro hf C hC
  exact hf (fun y : β => ¬ C y) hC""",
  "A closed set C in the codomain has open complement, and continuity certifies openness of the preimage of that complement. That preimage is exactly the complement of the preimage of C, so the preimage of C is closed.",
  "Unfold both closedness predicates and instantiate continuity at the complement predicate of C.",
  "No topology axioms beyond continuity are needed; preimage commutes definitionally with complementation.",
  "Continuous maps pull closed sets back to closed sets because complements commute with preimages.")

# 042
E("topo_042", "continuity_closure",
  """∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop) (f : α → β),
  let ClO : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ z, A z ∧ U z;
  let ClT : (β → Prop) → β → Prop := fun B y => ∀ V, T V → V y → ∃ w, B w ∧ V w;
  let Cont : Prop := ∀ U, T U → O (fun x => U (f x));
  Cont → ∀ A x, ClO A x → ClT (fun y => ∃ z, A z ∧ f z = y) (f x)""",
  "PROVEN",
  """by
  intro α β O T f
  dsimp only
  intro hf A x hx V hTV hVfx
  have hpre : O (fun z : α => V (f z)) := hf V hTV
  have hprex : (fun z : α => V (f z)) x := hVfx
  rcases hx (fun z : α => V (f z)) hpre hprex with ⟨z, hAz, hVfz⟩
  exact ⟨f z, ⟨z, hAz, rfl⟩, hVfz⟩""",
  "Given a target-open neighborhood V of f x, continuity makes its preimage an open neighborhood of x; since x lies in the closure of A, some z in A lies in that preimage, so f z lies in the image of A and in V, proving f x lies in the closure of the image.",
  "Pull the target neighborhood V back along f, apply the closure condition for A to obtain z ∈ A ∩ f⁻¹V, and witness f z in the image closure.",
  "Continuity supplies the open preimage neighborhood; without it the preimage of V need not be open and the closure witness cannot be invoked.",
  "Continuous maps send closure points into the closure of the image.")

# 043
E("topo_043", "continuity_indiscrete",
  """∀ {α β : Type} (O : (α → Prop) → Prop) (f : α → β),
  let TopoO : Prop := """ + topo_body("O", "α") + """;
  let Indis : (β → Prop) → Prop := fun U => (∀ y, ¬ U y) ∨ (∀ y, U y);
  let Cont : Prop := ∀ U, Indis U → O (fun x => U (f x));
  TopoO → Cont""",
  "PROVEN",
  """by
  intro α β O f
  dsimp only
  intro h U hU
  rcases hU with hnone | hall
  · have heq : (fun x : α => U (f x)) = (fun _ : α => False) := by
      funext x
      apply propext
      constructor
      · intro hu; exact hnone (f x) hu
      · intro hf; cases hf
    rw [heq]
    exact h.1
  · have heq : (fun x : α => U (f x)) = (fun _ : α => True) := by
      funext x
      apply propext
      constructor
      · intro _; trivial
      · intro _; exact hall (f x)
    rw [heq]
    exact h.2.1""",
  "Every open set in the indiscrete codomain is either empty or the whole codomain. Its preimage under any function is respectively empty or full in the domain, and the topology axioms make both open, so every map into an indiscrete space is continuous.",
  "Unpack the indiscrete open set into its two possible cases, rewrite the preimage predicate to empty or full, and invoke the domain topology's empty and full axioms.",
  "The topology of the domain is used only for empty and full openness; the codomain topology is not required to satisfy any additional axiom in the definition of Indis.",
  "The indiscrete topology is final for continuity: every function into it is continuous.")

# 044
E("topo_044", "continuity_refinement",
  """∀ {α β : Type} (O O' : (α → Prop) → Prop) (T : (β → Prop) → Prop)
    (f : α → β),
  let ContO : Prop := ∀ U, T U → O (fun x => U (f x));
  let ContO' : Prop := ∀ U, T U → O' (fun x => U (f x));
  (∀ U, O U → O' U) → ContO → ContO'""",
  "PROVEN",
  """by
  intro α β O O' T f
  dsimp only
  intro hsub hc U hTU
  exact hsub (fun x => U (f x)) (hc U hTU)""",
  "If every O-open set is also O'-open, then any preimage that is O-open by continuity is automatically O'-open, so continuity persists when the domain topology is refined.",
  "Unpack both continuity definitions and transport the O-openness witness across the inclusion of open families.",
  "The refinement hypothesis is essential; an arbitrary new topology on the domain can destroy preimage openness.",
  "Making the domain topology finer can only make continuity easier.")

# 045
E("topo_045", "continuity_refinement",
  """∀ {α β : Type} (O : (α → Prop) → Prop) (T T' : (β → Prop) → Prop)
    (f : α → β),
  let ContT : Prop := ∀ U, T U → O (fun x => U (f x));
  let ContT' : Prop := ∀ U, T' U → O (fun x => U (f x));
  (∀ U, T' U → T U) → ContT → ContT'""",
  "PROVEN",
  """by
  intro α β O T T' f
  dsimp only
  intro hsub hc U hTU
  exact hc U (hsub U hTU)""",
  "If every T'-open set is T-open, then a continuous map into the finer T topology remains continuous into the coarser T' topology, because each T'-preimage is already covered by the T-continuity condition.",
  "Transport the T'-openness of U into T-openness using the inclusion, then apply continuity from T.",
  "The inclusion of open families is required; tightening the codomain topology can break continuity unless every new open set has open preimage.",
  "Making the codomain topology coarser can only make continuity easier.")

# 046
E("topo_046", "continuity_composition",
  """∀ {α β γ : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop)
    (S : (γ → Prop) → Prop) (f : α → β) (g : β → γ),
  let Contf : Prop := ∀ U, T U → O (fun x => U (f x));
  let Contg : Prop := ∀ U, S U → T (fun y => U (g y));
  let ContComp : Prop := ∀ U, S U → O (fun x => U (g (f x)));
  Contg → ContComp""",
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  let T : (Bool → Prop) → Prop := fun _ => True
  let S : (Bool → Prop) → Prop := fun _ => True
  have hh := h (α := Bool) (β := Bool) (γ := Bool) (O := O) (T := T) (S := S)
    (f := fun x : Bool => x) (g := fun x : Bool => x)
  dsimp only at hh
  have hcontg : ∀ U, S U → T (fun y : Bool => U y) := by
    intro U hU
    trivial
  have hcomp := hh hcontg
  have hbad := hcomp (fun b : Bool => b = true) trivial
  rcases hbad with hnf | hfull
  · exact hnf true rfl
  · exact absurd (hfull false) (by intro h0; cases h0)""",
  "Take Bool with O the indiscrete topology and T = S the discrete topology, and let f = g = id. The map g is continuous because its codomain and domain topologies are both discrete, but the composite is the identity from the indiscrete domain to the discrete codomain, whose preimage of {true} is {true} and is not O-open.",
  "Use indiscrete versus discrete topology on Bool for O, T, S; set f = g = identity so g is continuous while the composite identity has a non-open preimage of {true}.",
  "Dropping continuity of f leaves the middle topology uncoupled from the domain; continuity of g alone cannot control preimages in the coarser domain topology.",
  "A continuous second factor does not make a composite continuous if the first factor is discontinuous.")

# 047
E("topo_047", "continuity_open_maps",
  """∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop) (f : α → β),
  let TopoO : Prop := """ + topo_body("O", "α") + """;
  let TopoT : Prop := """ + topo_body("T", "β") + """;
  let Cont : Prop := ∀ U, T U → O (fun x => U (f x));
  TopoO → TopoT → Cont → ∀ U, O U → T (fun y => ∃ x, U x ∧ f x = y)""",
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun _ => True
  let T : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (β := Bool) (O := O) (T := T) (f := fun x : Bool => x)
  dsimp only at hh
""" + excl_topo_snippet("T", "Bool", "false") + """
  have hcont : ∀ U, T U → O (fun x : Bool => U x) := by
    intro U hTU; trivial
  let U : Bool → Prop := fun b => b = false
  have hres := hh ⟨trivial, trivial, by intro U V hU hV; trivial, by intro ι F hF; trivial⟩
    ⟨hE, hF, hI, hUn⟩ hcont U trivial
  rcases hres with hnot | hfull
  · exact hnot ⟨false, rfl, rfl⟩
  · rcases hfull true with ⟨x, hx1, hx2⟩
    rw [hx1] at hx2
    exact absurd hx2 (by intro h0; cases h0)""",
  "Take the domain Bool with the discrete topology and the codomain Bool with the Sierpinski topology, and let f be the identity. The identity map is continuous because every preimage of an open codomain set is open in the discrete domain. The open singleton {false} in the domain maps to {false}, which is not open in the Sierpinski topology since it contains the distinguished non-open point false without being the whole space.",
  "Use the discrete topology on the domain Bool and the Sierpinski topology on the codomain Bool with identity f; witness the open set U = {false} whose image fails openness.",
  "Continuity controls pullbacks, not direct images; openness of maps is a separate property requiring an open-set preservation hypothesis.",
  "A continuous bijection need not be an open map, as the identity from discrete to Sierpinski shows.")

# 048
E("topo_048", "continuity_homeomorphism",
  """∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop)
    (f : α → β) (g : β → α),
  let Contf : Prop := ∀ U, T U → O (fun x => U (f x));
  let Contg : Prop := ∀ U, O U → T (fun y => U (g y));
  Contf → (∀ x, g (f x) = x) → (∀ y, f (g y) = y) → Contg""",
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun _ => True
  let T : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (β := Bool) (O := O) (T := T)
    (f := fun x : Bool => x) (g := fun y : Bool => y)
  dsimp only at hh
  have hcontf : ∀ U, T U → O (fun x : Bool => U x) := by
    intro U hTU; trivial
  have hg := hh hcontf (fun x : Bool => rfl) (fun y : Bool => rfl)
  have hbad := hg (fun b : Bool => b = false) trivial
  rcases hbad with hnf | hfull
  · exact hnf rfl
  · exact absurd (hfull true) (by intro h0; cases h0)""",
  "The identity on Bool from the discrete topology to the Sierpinski topology is a continuous bijection with identity inverse laws. Its inverse, the identity from Sierpinski to discrete, is not continuous because the preimage of the discrete-open singleton {false} is {false}, which is not Sierpinski-open.",
  "Take the discrete domain and Sierpinski codomain on Bool with f = g = identity; verify f is continuous and both inverse equations hold, then evaluate continuity of g on the singleton {false}.",
  "A continuous bijection need not be a homeomorphism; the inverse may fail continuity unless the map is also open or closed, e.g. in the finite Sierpinski example.",
  "Bijective continuity does not symmetrize: the direction of preimage openness matters.")

# 049
E("topo_049", "continuity_preimage",
  """∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop) (f : α → β),
  let TopoO : Prop := """ + topo_body("O", "α") + """;
  let TopoT : Prop := """ + topo_body("T", "β") + """;
  TopoO → TopoT → ∀ U, T U → O (fun x => U (f x))""",
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  let T : (Bool → Prop) → Prop := fun _ => True
  have hh := h (α := Bool) (β := Bool) (O := O) (T := T) (f := fun x : Bool => x)
  dsimp only at hh
""" + excl_topo_snippet("O", "Bool", "false") + """
  let U : Bool → Prop := fun b => b = false
  have hres := hh ⟨hE, hF, hI, hUn⟩
    ⟨trivial, trivial, by intro U V hU hV; trivial, by intro ι F hF; trivial⟩ U trivial
  rcases hres with hnot | hfull
  · exact hnot rfl
  · exact absurd (hfull true) (by intro h0; cases h0)""",
  "Take the domain Bool with the Sierpinski topology, the codomain Bool with the discrete topology, and f the identity. The set U = {false} is open in the discrete codomain because every set is open, but its preimage {false} is not open in the Sierpinski topology. Hence preimages of open sets need not be open for an arbitrary function.",
  "Use Sierpinski domain, discrete codomain, and identity f on Bool; check that {false} is codomain-open while its preimage fails the domain open-set predicate.",
  "The missing hypothesis is continuity of f itself; without a preimage-openness or continuity assumption, arbitrary maps can pull open sets back to non-open sets.",
  "Only continuous maps guarantee open preimages; arbitrary functions need not.")

# 050
E("topo_050", "continuity_open_maps",
  """∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop) (f : α → β),
  let TopoO : Prop := """ + topo_body("O", "α") + """;
  let TopoT : Prop := """ + topo_body("T", "β") + """;
  let Cont : Prop := ∀ U, T U → O (fun x => U (f x));
  TopoO → TopoT → Cont → ∀ U, O (fun x => U (f x)) → T U""",
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun _ => True
  let T : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (β := Bool) (O := O) (T := T) (f := fun _ : Bool => false)
  dsimp only at hh
""" + excl_topo_snippet("T", "Bool", "false") + """
  have hcont : ∀ U, T U → O (fun x : Bool => U false) := by
    intro U hTU; trivial
  let U : Bool → Prop := fun b => b = false
  have hres := hh ⟨trivial, trivial, by intro U V hU hV; trivial, by intro ι F hF; trivial⟩
    ⟨hE, hF, hI, hUn⟩ hcont U trivial
  rcases hres with hnot | hfull
  · exact hnot rfl
  · exact absurd (hfull true) (by intro h0; cases h0)""",
  "Take the domain Bool with the discrete topology, the codomain Bool with the Sierpinski topology, and f the constant false map. The map is continuous because every preimage is open in the discrete domain. The constant preimage of the non-open set U = {false} is the whole domain, which is open, so preimage openness of U holds even though U itself is not open in the codomain.",
  "Use discrete domain, Sierpinski codomain, and constant false f on Bool; preimages are always open trivially, but U = {false} is not open in the codomain.",
  "Continuity does not reflect openness of sets; a constant map pulls back non-open sets to the full set, so the converse implication fails.",
  "Open preimages do not force the target set to be open unless the map is sufficiently surjective and open-behaving.")

# 051
E("topo_051", "continuity_basics",
  """∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop) (a : β),
  let ContConst : Prop := ∀ U, T U → O (fun _ : α => U a);
  ContConst""",
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun _ => False
  let T : (Bool → Prop) → Prop := fun _ => True
  have hh := h (α := Bool) (β := Bool) (O := O) (T := T) (a := true)
  dsimp only at hh
  have hbad := hh (fun _ : Bool => True) trivial
  exact hbad""",
  "Dropping the domain topology hypothesis allows the empty open family O = fun _ => False. Let α = β = Bool, T be the discrete family T U = True, a = true, and U = fun _ => True. Then T U holds, but the constant preimage predicate is fun _ => U true = fun _ => True, and O of it is False. Thus the constant map is not continuous into the discrete codomain.",
  "Take the pathological empty family O on Bool, discrete family T, constant value true, and full open U; evaluate the continuity requirement O (fun _ => U true), which is False.",
  "The deleted hypothesis was the domain topology axiom, specifically openness of the full set; without it constant maps need not pull back open sets to open sets.",
  "Constant maps rely on the target topology of the domain containing the whole space.")


# 052
E("topo_052", "separation_basics",
  wrap([T1, T2], "T2 → T1"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro hT2 x y hne
  rcases hT2 x y hne with ⟨U, V, hOU, hOV, hUx, hVy, hdisj⟩
  refine ⟨U, hOU, hUx, ?_⟩
  intro hUy
  exact hdisj y ⟨hUy, hVy⟩""",
  "Hausdorff separation provides disjoint open neighborhoods U of x and V of y. Since V contains y and U avoids V, U cannot contain y, and together with U x gives the directed T1 separation of x from y.",
  "Unpack the T2 witnesses for ordered pair (x,y), project U, and use disjointness with V y to prove ¬ U y.",
  "The directed T1 conclusion is obtained from just one of the two Hausdorff neighborhoods; no topology axiom is required.",
  "Hausdorff separation is stronger than T1 separation, so T2 spaces are T1.")

# 053
E("topo_053", "separation_basics",
  wrap([T0, T1], "T1 → T0"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro hT1 x y hne
  rcases hT1 x y hne with ⟨U, hOU, hUx, hnotUy⟩
  exact Or.inl ⟨U, hOU, hUx, hnotUy⟩""",
  "T1 gives a directed open witness separating x from y for every ordered pair of distinct points. T0 only asks for the disjunction that one of the two points has an open set avoiding the other, so the left disjunct is satisfied.",
  "Apply T1 at (x,y) and inject the resulting witness into the left disjunct of T0.",
  "No topology axiom is used; T1 is a stronger point-separation condition than T0.",
  "Being able to separate points in a specified direction implies being able to separate them in at least one direction.")

# 054
E("topo_054", "separation_basics",
  wrap([T1], "T1 → ∀ x y, (∀ U, O U → U x → U y) → x = y"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro hT1 x y hspec
  exact Classical.byContradiction (fun hne => by
    rcases hT1 x y hne with ⟨U, hOU, hUx, hnotUy⟩
    exact hnotUy (hspec U hOU hUx))""",
  "If every open neighborhood of x contains y, T1 would give for distinct x and y an open set containing x but not y, contradicting the specialization hypothesis. Hence x and y must coincide.",
  "Assume x ≠ y, extract the T1 open separator U for (x,y), and apply the specialization hypothesis to obtain U y, contradicting ¬ U y.",
  "The ordered T1 hypothesis is crucial: it supplies an open set around x avoiding y, contrary to the one-way specialization condition.",
  "In a T1 space, no distinct point can be forced into every neighborhood of another point.")

# 055
E("topo_055", "separation_basics",
  wrap([T2], "T2 → ∀ x y, (∀ U V, O U → O V → U x → V y → ∃ z, U z ∧ V z) → x = y"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro hT2 x y hinter
  exact Classical.byContradiction (fun hne => by
    rcases hT2 x y hne with ⟨U, V, hOU, hOV, hUx, hVy, hdisj⟩
    rcases hinter U V hOU hOV hUx hVy with ⟨z, hUz, hVz⟩
    exact hdisj z ⟨hUz, hVz⟩)""",
  "Distinct points in a Hausdorff space have disjoint open neighborhoods. The hypothesis that every pair of neighborhoods of x and y intersects contradicts that disjointness, so the points must be equal.",
  "Assume x ≠ y, obtain disjoint T2 neighborhoods U of x and V of y, and apply the intersection hypothesis to produce a common point z, contradicting disjointness.",
  "The hypothesis is an intersection property for all neighborhoods of x,y; Hausdorff separation directly negates it for distinct points.",
  "In a Hausdorff space, distinct points have non-intersecting neighborhood filters.")

# 056
E("topo_056", "separation_regular",
  wrap([T0, REG, T2], "T0 → Reg → T2"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro hT0 hReg x y hne
  have key : ∀ a b U, O U → U a → ¬ U b → ∃ A B, O A ∧ O B ∧ A a ∧ B b ∧ ∀ z, ¬ (A z ∧ B z) := by
    intro a b U hOU hUa hnotUb
    let C : α → Prop := fun z => ¬ U z
    have hCopen : O (fun z => ¬ C z) := by
      have heq : (fun z : α => ¬ C z) = U := by
        funext z
        apply propext
        constructor
        · intro hnn
          exact Classical.byContradiction (fun hnu => hnn hnu)
        · intro hu hnu
          exact hnu hu
      rw [heq]
      exact hOU
    have hnotCa : ¬ C a := fun hca => hca hUa
    rcases hReg C a hCopen hnotCa with ⟨A, B, hOA, hOB, hAa, hCB, hdisj⟩
    refine ⟨A, B, hOA, hOB, hAa, ?_, hdisj⟩
    have hCb : C b := hnotUb
    exact hCB b hCb
  rcases hT0 x y hne with hxy | hyx
  · rcases hxy with ⟨U, hOU, hUx, hnotUy⟩
    rcases key x y U hOU hUx hnotUy with ⟨A, B, hOA, hOB, hAx, hBy, hdisj⟩
    exact ⟨A, B, hOA, hOB, hAx, hBy, hdisj⟩
  · rcases hyx with ⟨U, hOU, hUy, hnotUx⟩
    rcases key y x U hOU hUy hnotUx with ⟨A, B, hOA, hOB, hAy, hBx, hdisj⟩
    exact ⟨B, A, hOB, hOA, hBx, hAy, fun z hz => hdisj z ⟨hz.2, hz.1⟩⟩""",
  "T0 gives for distinct x,y an open U around one point excluding the other, say U x and ¬U y. The complement C of U is closed and contains y but not x; regularity separates the point x from the closed set C via disjoint open sets A containing x and B containing C, hence containing y. This yields a Hausdorff separation of x and y, and the symmetric case swaps the roles.",
  "Use T0 in each orientation: turn an open separator U into the closed complement C, apply Reg to the point outside C and C itself, and extract disjoint open neighborhoods of the two points.",
  "Both T0 and regularity are needed: Reg alone fails to imply T2 in indiscrete spaces, while T0 alone fails in Sierpinski space; classical logic also converts double complement openness back to openness.",
  "A regular space that can distinguish points at all must distinguish them by disjoint open neighborhoods.")

# 057
E("topo_057", "separation_basics",
  wrap([T2], "∀ Uall : (α → Prop) → Prop, (∀ U, Uall U) → T2 Uall") if False else None
) if False else None

# 057 (actual: discrete-as-all-sets is T2; use separate topology symbol directly)
E("topo_057", "separation_basics",
  """∀ {α : Type} (O : (α → Prop) → Prop),
  let T2 : Prop := ∀ x y, x ≠ y → ∃ U V, O U ∧ O V ∧ U x ∧ V y ∧ ∀ z, ¬ (U z ∧ V z);
  (∀ U, O U) → T2""",
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro hAll x y hne
  refine ⟨fun z => z = x, fun z => z = y, hAll (fun z => z = x), hAll (fun z => z = y), rfl, rfl, ?_⟩
  intro z hz
  exact hne (hz.1.symm.trans hz.2)""",
  "If every predicate is open, then the singletons {x} and {y} are open for distinct points x,y. They contain x and y respectively and are disjoint because a shared point z would satisfy x = z = y.",
  "Choose the singleton predicates of x and y as the two open witnesses and verify disjointness from x ≠ y.",
  "The hypothesis that all predicates are open is exactly what supplies openness of the chosen singletons; no topology axioms need be checked separately.",
  "The discrete topology separates any two distinct points by their singleton open sets.")

# 058
E("topo_058", "separation_basics",
  wrap([T1, CL], "T1 → ∀ x y, Cl (fun z => z = x) y ↔ y = x"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro hT1 x y
  constructor
  · intro hcl
    exact Classical.byContradiction (fun hne => by
      rcases hT1 y x hne with ⟨U, hOU, hUy, hnotUx⟩
      rcases hcl U hOU hUy with ⟨z, hzx, hzU⟩
      rw [hzx] at hzU
      exact hnotUx hzU)
  · intro hyx
    rw [hyx]
    intro U hOU hUx
    exact ⟨x, rfl, hUx⟩""",
  "If y lies in the closure of {x} and y ≠ x, T1 supplies an open neighborhood of y avoiding x, which cannot meet {x}; hence y = x. Conversely, when y = x, the point x itself witnesses the intersection of every neighborhood of y with {x}.",
  "Use T1 at (y,x) to contradict closure membership when y ≠ x; in the reverse direction rewrite y to x and choose x as the intersection witness.",
  "The T1 (or at least T1 directed) separation is essential; in an indiscrete space the closure of {x} contains every point.",
  "In T1 spaces, singletons are closed, so the closure of a singleton is just itself.")

# 059
E("topo_059", "separation_basics",
  wrap([T0, T1], "T0 → T1"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  have hT0 : ∀ x y : Bool, x ≠ y → (∃ U, O U ∧ U x ∧ ¬ U y) ∨ (∃ U, O U ∧ U y ∧ ¬ U x) := by
    intro x y hne
    cases x <;> cases y
    · exact absurd rfl hne
    · exact Or.inr ⟨fun b : Bool => b = true, Or.inl (by decide), rfl, by decide⟩
    · exact Or.inl ⟨fun b : Bool => b = true, Or.inl (by decide), rfl, by decide⟩
    · exact absurd rfl hne
  have hT1 := hh hT0
  rcases hT1 false true (by decide) with ⟨U, hOU, hUfalse, hnotUtrue⟩
  rcases hOU with hnf | hfull
  · exact hnf hUfalse
  · exact hnotUtrue (hfull true)""",
  "The Sierpinski topology on Bool with open sets ∅, {true}, Bool satisfies T0: it distinguishes false and true because {true} is open and contains true but not false. It fails T1 because there is no open set containing false while excluding true, since every open set containing false must be the whole space.",
  "Use the Sierpinski open family ¬U false ∨ ∀ x, U x on Bool; verify T0 by case analysis on the two points, then refute the T1 requirement for ordered pair (false,true).",
  "Dropping symmetry of point separation loses T1: T0 only requires one direction per pair, and Sierpinski space separates true from false but not false from true.",
  "Distinguishing two points in at least one direction does not let one separate either specified point from the other.")

# 060
E("topo_060", "separation_basics",
  wrap([T0, T2], "T0 → T2"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  have hT0 : ∀ x y : Bool, x ≠ y → (∃ U, O U ∧ U x ∧ ¬ U y) ∨ (∃ U, O U ∧ U y ∧ ¬ U x) := by
    intro x y hne
    cases x <;> cases y
    · exact absurd rfl hne
    · exact Or.inr ⟨fun b : Bool => b = true, Or.inl (by decide), rfl, by decide⟩
    · exact Or.inl ⟨fun b : Bool => b = true, Or.inl (by decide), rfl, by decide⟩
    · exact absurd rfl hne
  have hT2 := hh hT0
  rcases hT2 false true (by decide) with ⟨U, V, hOU, hOV, hUf, hVt, hdisj⟩
  rcases hOU with hnf | hfull
  · exact hnf hUf
  · exact hdisj true ⟨hfull true, hVt⟩""",
  "Sierpinski space on Bool is T0 but not Hausdorff: any open neighborhood U of false must contain true since the only open sets containing false is the whole space. Therefore every neighborhood of false meets every neighborhood of true, so disjoint separation of false and true is impossible.",
  "Take the Sierpinski topology on Bool, verify T0, and refute T2 at the pair (false,true) by forcing the open neighborhood of false to be full and intersect the neighborhood of true.",
  "T0 separation is much weaker than Hausdorff separation; the open set separating true from false cannot be chosen symmetrically, so disjoint neighborhoods do not exist.",
  "The Sierpinski two-point space is the standard witness that T0 does not imply Hausdorff.")


# 061
E("topo_061", "regular_normal",
  wrap([REG], "(∀ U, O U) → Reg"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro hAll C x hC hnotCx
  refine ⟨fun z => z = x, C, hAll (fun z => z = x), hAll C, rfl, ?_, ?_⟩
  · intro z hz
    exact hz
  · intro z hz
    rw [hz.1] at hz
    exact hnotCx hz.2""",
  "If every subset is open, regularity is immediate: separate the point x from the closed set C using the open singleton {x} and the open set C itself. They are disjoint because x is assumed not to belong to C.",
  "Choose U = {x} and V = C, verify both are open by the all-sets hypothesis, and derive disjointness from ¬ C x.",
  "The all-sets-open hypothesis is what makes the chosen singleton and set open; without it the witness sets need not be open.",
  "A discrete space is regular because a point and a closed set disjoint from it can be separated by the singleton and the set itself.")

# 062
E("topo_062", "regular_normal",
  wrap([NORM], "(∀ U, O U) → Norm"),
  "PROVEN",
  """by
  intro α O
  dsimp only
  intro hAll C D hC hD hdisj
  exact ⟨C, D, hAll C, hAll D, fun z hz => hz, fun z hz => hz, hdisj⟩""",
  "In a space where every subset is open, any two disjoint closed sets C and D are already disjoint open sets containing themselves.",
  "Use C and D themselves as the open witnesses and discharge containment reflexively, leaving disjointness as the hypothesis.",
  "Every set being open is the only needed hypothesis; disjoint closedness supplies the required disjointness.",
  "A discrete space is normal because disjoint closed sets are themselves disjoint open neighborhoods.")

# 063
E("topo_063", "regular_normal",
  """∀ {α : Type} (p : α),
  let O : (α → Prop) → Prop := fun U => ¬ U p ∨ ∀ x, U x;
  """ + NORM + """
  Norm""",
  "PROVEN",
  """by
  intro α p
  dsimp only
  intro C D hOC hOD hdisj
  by_cases hCp : C p
  · have hDempty : ∀ z, ¬ D z := by
      rcases hOD with hnnD | hemptyD
      · have hDp : D p := Classical.byContradiction (fun hnp => hnnD hnp)
        exact False.elim (hdisj p ⟨hCp, hDp⟩)
      · exact hemptyD
    refine ⟨fun _ : α => True, fun _ : α => False, ?_, ?_, ?_, ?_, ?_⟩
    · exact Or.inr (fun _ => trivial)
    · exact Or.inl (fun h => h)
    · intro z hz; trivial
    · intro z hz; exact hDempty z hz
    · intro z hz; exact hz.2
  · have hCempty : ∀ z, ¬ C z := by
      rcases hOC with hnnC | hemptyC
      · exact False.elim (hnnC hCp)
      · exact hemptyC
    refine ⟨fun _ : α => False, fun _ : α => True, ?_, ?_, ?_, ?_, ?_⟩
    · exact Or.inl (fun h => h)
    · exact Or.inr (fun _ => trivial)
    · intro z hz; exact hCempty z hz
    · intro z hz; trivial
    · intro z hz; exact hz.1""",
  "In the excluded-point topology, a closed set either contains the excluded point p or is empty. If C contains p, disjointness forces D to be empty, so C and D are separated by the whole space and the empty set; if C excludes p, closedness forces C empty, and empty versus whole separates C from D.",
  "Case split on whether p belongs to C; use the definition of closedness O(¬C) to show the other side is empty, then choose whole and empty as disjoint open witnesses.",
  "The excluded-point open family is not assumed to satisfy topology axioms here; the proof uses only the explicit disjunction defining O to classify closed sets.",
  "Excluded-point spaces are normal because two disjoint closed sets cannot both contain the excluded point.")

# 064
E("topo_064", "separation_basics",
  """∀ {α : Type} (p : α),
  let O : (α → Prop) → Prop := fun U => ¬ U p ∨ ∀ x, U x;
  """ + T0 + """
  T0""",
  "PROVEN",
  """by
  intro α p
  dsimp only
  intro x y hne
  by_cases hxp : x = p
  · have hyp : ¬ y = p := by
      intro hyp
      exact hne (hxp.trans hyp.symm)
    refine Or.inr ⟨fun z => z = y, ?_, rfl, ?_⟩
    · exact Or.inl (fun h => hyp h.symm)
    · intro hxy
      exact hne hxy
  · refine Or.inl ⟨fun z => z = x, ?_, rfl, ?_⟩
    · exact Or.inl (fun h => hxp h.symm)
    · intro hyx
      exact hne hyx.symm""",
  "For the excluded-point topology, if x is not the excluded point p, the open singleton {x} separates x from y. If x equals p, then y differs from p, and the open singleton {y} separates y from x, which is enough for the symmetric disjunction T0.",
  "Split on x = p; when x ≠ p use the open singleton {x}, and when x = p use the open singleton {y} to witness the right disjunct of T0.",
  "The disjunctive nature of T0 is used when x is the excluded point, since no non-whole open set can contain p.",
  "The excluded-point topology is T0 because every point other than the excluded point has an open singleton that separates it from any other point.")

# 065
E("topo_065", "separation_basics",
  """∀ {α : Type} (p : α),
  let O : (α → Prop) → Prop := fun U => U p ∨ ∀ x, ¬ U x;
  """ + T0 + """
  T0""",
  "PROVEN",
  """by
  intro α p
  dsimp only
  intro x y hne
  by_cases hxp : x = p
  · refine Or.inl ⟨fun z => z = p, Or.inl rfl, hxp, ?_⟩
    intro hyp
    exact hne (hxp.trans hyp.symm)
  · by_cases hyp : y = p
    · exact Or.inr ⟨fun z => z = p, Or.inl rfl, hyp, hxp⟩
    · refine Or.inl ⟨fun z => z = p ∨ z = x, Or.inl (Or.inl rfl), Or.inr rfl, ?_⟩
      intro h
      rcases h with hpy | hyx
      · exact hyp hpy
      · exact hne hyx.symm""",
  "In the particular-point topology every nonempty open set contains p. To separate distinct x and y, if one is p use the open singleton {p}; otherwise use the open set {p,x}, which contains x and excludes y.",
  "Split on whether x = p and y = p; choose {p} when one point is p and {p,x} otherwise, checking openness from p membership and nonmembership of the other point.",
  "The proof uses the disjunction in the open predicate U p ∨ (∀ x, ¬ U x); sets avoiding p are only open when empty, which is why nonempty separators must include p.",
  "The particular-point topology is T0 because the distinguished point can be used to build a small open set containing any chosen point and avoiding another.")

# 066
E("topo_066", "explicit_topologies",
  """∀ {α : Type} (p : α),
  let O : (α → Prop) → Prop := fun U => ¬ U p ∨ ∀ x, U x;
  let Topo : Prop := """ + topo_body("O", "α") + """;
  Topo""",
  "PROVEN",
  """by
  intro α p
  dsimp only
  refine ⟨Or.inl (fun h => h), Or.inr (fun _ => trivial), ?_, ?_⟩
  · intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun h => hU h.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun h => hV h.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  · intro ι F hFam
    by_cases h : ∃ i, F i p
    · rcases h with ⟨i, hi⟩
      rcases hFam i with hni | hfull
      · exact absurd hi hni
      · exact Or.inr (fun x => ⟨i, hfull x⟩)
    · exact Or.inl (fun hex => h (by rcases hex with ⟨i, hi⟩; exact ⟨i, hi⟩))""",
  "The excluded-point open family on any type is a topology: empty and whole are open, intersections preserve the disjunction because if both sets avoid p so does their intersection (or one is full), and arbitrary unions are handled by splitting on whether any member contains p.",
  "Verify the four topology clauses directly from the defining disjunction ¬U p ∨ ∀ x, U x, using by_cases on whether the index family contains a member at p for arbitrary unions.",
  "The proof is uniform in α and p; no decidable equality or finiteness assumptions are needed because the disjunction concerns membership at the single point p.",
  "Adjoining the whole space to all sets avoiding a fixed point always defines a topology.")

# 067
E("topo_067", "explicit_topologies",
  """∀ {α : Type} (p : α),
  let O : (α → Prop) → Prop := fun U => U p ∨ ∀ x, ¬ U x;
  let Topo : Prop := """ + topo_body("O", "α") + """;
  Topo""",
  "PROVEN",
  """by
  intro α p
  dsimp only
  refine ⟨Or.inr (fun x h => h), Or.inl trivial, ?_, ?_⟩
  · intro U V hU hV
    rcases hU with hUp | hUe
    · rcases hV with hVp | hVe
      · exact Or.inl ⟨hUp, hVp⟩
      · exact Or.inr (fun x hx => hVe x hx.2)
    · exact Or.inr (fun x hx => hUe x hx.1)
  · intro ι F hFam
    by_cases h : ∃ i, F i p
    · exact Or.inl h
    · refine Or.inr ?_
      intro x hx
      rcases hx with ⟨i, hi⟩
      rcases hFam i with hip | hempty
      · exact h ⟨i, hip⟩
      · exact hempty x hi""",
  "The particular-point open family is a topology: empty is open by avoiding every point, full contains p, intersections of nonempty opens retain p or one factor is empty, and arbitrary unions either contain some member at p or consist entirely of empty sets.",
  "Check each topology axiom directly from U p ∨ (∀ x, ¬ U x); for arbitrary unions split on whether some member contains p and otherwise refute any membership using each member's emptiness clause.",
  "The single-point predicate at p drives every axiom; no special properties of α or p are required.",
  "Taking all sets containing a fixed point together with the empty set forms a topology.")

# 068
E("topo_068", "explicit_topologies",
  """∀ {α : Type},
  let O : (α → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x);
  let Topo : Prop := """ + topo_body("O", "α") + """;
  Topo""",
  "PROVEN",
  """by
  intro α
  dsimp only
  refine ⟨Or.inl (fun x h => h), Or.inr (fun _ => trivial), ?_, ?_⟩
  · intro U V hU hV
    rcases hU with hU | hU
    · exact Or.inl (fun x hx => hU x hx.1)
    · rcases hV with hV | hV
      · exact Or.inl (fun x hx => hV x hx.2)
      · exact Or.inr (fun x => ⟨hU x, hV x⟩)
  · intro ι F hFam
    by_cases h : ∃ i, ∀ x, F i x
    · rcases h with ⟨i, hi⟩
      exact Or.inr (fun x => ⟨i, hi x⟩)
    · refine Or.inl ?_
      intro x hx
      rcases hx with ⟨i, hi⟩
      apply h
      refine ⟨i, fun y => ?_⟩
      rcases hFam i with hni | hfull
      · exact absurd hi (hni x)
      · exact absurd ⟨i, hfull⟩ h""",
  "The indiscrete family containing only the empty set and the whole space forms a topology on every type: the four axioms are immediate, with arbitrary unions split on whether some indexed member is full.",
  "Unpack every predicate into the disjunction empty-or-full, handle intersections by case analysis, and for arbitrary unions decide whether there exists an index whose member is full.",
  "No topology axioms are assumed as premises; the verification is uniform over all types including empty ones.",
  "Only two open sets suffice to build a topology on any set.")

# 069
E("topo_069", "finite_countermodels",
  """∀ (O : (Bool → Prop) → Prop),
  let Topo : Prop := """ + topo_body("O", "Bool") + """;
  let T1 : Prop := ∀ x y, x ≠ y → ∃ U, O U ∧ U x ∧ ¬ U y;
  Topo → T1 → ∀ U, O U""",
  "PROVEN",
  """by
  intro O
  dsimp only
  intro hTop hT1 U
  have hOpenFalse : O (fun z : Bool => z = false) := by
    rcases hT1 false true (by decide) with ⟨W, hOW, hWf, hnotWt⟩
    have heq : (fun z : Bool => z = false) = W := by
      funext z
      apply propext
      constructor
      · intro hz
        rw [hz]
        exact hWf
      · intro hWz
        cases z
        · rfl
        · exact absurd hWz hnotWt
    rw [heq]
    exact hOW
  have hOpenTrue : O (fun z : Bool => z = true) := by
    rcases hT1 true false (by decide) with ⟨W, hOW, hWt, hnotWf⟩
    have heq : (fun z : Bool => z = true) = W := by
      funext z
      apply propext
      constructor
      · intro hz
        rw [hz]
        exact hWt
      · intro hWz
        cases z
        · exact absurd hWz hnotWf
        · rfl
    rw [heq]
    exact hOW
  by_cases hf : U false
  · by_cases ht : U true
    · have heq : U = (fun _ : Bool => True) := by
        funext z
        apply propext
        cases z
        · exact ⟨fun _ => trivial, fun _ => hf⟩
        · exact ⟨fun _ => trivial, fun _ => ht⟩
      rw [heq]
      exact hTop.2.1
    · have heq : U = (fun z : Bool => z = false) := by
        funext z
        apply propext
        cases z
        · exact ⟨fun _ => rfl, fun _ => hf⟩
        · exact ⟨fun hu => absurd hu ht, fun hz => absurd hz (by decide)⟩
      rw [heq]
      exact hOpenFalse
  · by_cases ht : U true
    · have heq : U = (fun z : Bool => z = true) := by
        funext z
        apply propext
        cases z
        · exact ⟨fun hu => absurd hu hf, fun hz => absurd hz (by decide)⟩
        · exact ⟨fun _ => rfl, fun _ => ht⟩
      rw [heq]
      exact hOpenTrue
    · have heq : U = (fun _ : Bool => False) := by
        funext z
        apply propext
        cases z
        · exact ⟨fun hu => absurd hu hf, fun hf0 => False.elim hf0⟩
        · exact ⟨fun hu => absurd hu ht, fun hf0 => False.elim hf0⟩
      rw [heq]
      exact hTop.1""",
  "On a two-point space, T1 separates false from true by an open set containing false not true, which on Bool must be exactly {false}, and similarly yields openness of {true}. Every subset of Bool is then one of the empty set, the whole space, {false}, or {true}, all of which are open; hence any T1 topology on Bool is discrete.",
  "Use T1 at the two ordered pairs (false,true) and (true,false) to obtain openness of the two singletons via predicate extensionality, then exhaust the four cases for U false and U true to identify U with a known open set.",
  "Finiteness of the carrier Bool is essential: with only two points every predicate is one of four explicit forms, so T1 separation generates all subsets as opens.",
  "Every T1 topology on a two-point set is discrete.")

# 070
E("topo_070", "continuity_preimage",
  """∀ {α β : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop) (f : α → β),
  let TopoT : Prop := """ + topo_body("T", "β") + """;
  let Cont : Prop := ∀ U, T U → O (fun x => U (f x));
  TopoT → Cont → ∀ U V, T U → T V → O (fun x => U (f x) ∧ V (f x))""",
  "PROVEN",
  """by
  intro α β O T f
  dsimp only
  intro hT hCont U V hU hV
  exact hCont (fun y : β => U y ∧ V y) (hT.2.2.1 U V hU hV)""",
  "The intersection of two target-open sets is target-open by the topology's finite-intersection axiom; continuity pulls that intersection back to an open set in the domain, and the preimage of a conjunction is the conjunction of the preimages definitionally.",
  "Apply the target topology's binary-intersection axiom to U and V, then apply continuity to the resulting predicate.",
  "The target topology's finite-intersection axiom is required; removing it leaves no guarantee that the predicate being pulled back is open.",
  "Continuous maps preserve finite intersections of open preimages because preimages commute with intersections.")

# 071
E("topo_071", "closure_basics",
  """∀ {α : Type} {ι : Type} (O : (α → Prop) → Prop) (F : ι → α → Prop) (i : ι) (x : α),
  let Cl : (α → Prop) → α → Prop := fun A x => ∀ U, O U → U x → ∃ y, A y ∧ U y;
  Cl (F i) x → Cl (fun y => ∃ j, F j y) x""",
  "PROVEN",
  """by
  intro α ι O F i x
  dsimp only
  intro hx U hOU hUx
  rcases hx U hOU hUx with ⟨y, hyF, hyU⟩
  exact ⟨y, ⟨i, hyF⟩, hyU⟩""",
  "A point in the closure of a member F i of a family has every open neighborhood meeting F i, hence meeting the union predicate ∃ j, F j y. The same witness y works for the union.",
  "Unpack the closure witness for F i at an arbitrary neighborhood U and inject the member index i into the existential union predicate.",
  "No topology axiom is needed; this is the monotonicity of closure with respect to the inclusion of each member into the union.",
  "The closure of a union of sets contains the closure of every member.")

# 072
E("topo_072", "regular_normal",
  """∀ {α : Type},
  let O : (α → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x);
  """ + NORM + """
  Norm""",
  "PROVEN",
  """by
  intro α
  dsimp only
  intro C D hOC hOD hdisj
  rcases hOC with hnnC | hCempty
  · have hCfull : ∀ z, C z := fun z => Classical.byContradiction (fun hz => hnnC z hz)
    have hDempty : ∀ z, ¬ D z := fun z hDz => hdisj z ⟨hCfull z, hDz⟩
    refine ⟨fun _ : α => True, fun _ : α => False, ?_, ?_, ?_, ?_, ?_⟩
    · exact Or.inr (fun _ => trivial)
    · exact Or.inl (fun x h => h)
    · intro z hz; trivial
    · intro z hz; exact hDempty z hz
    · intro z hz; exact hz.2
  · refine ⟨fun _ : α => False, fun _ : α => True, ?_, ?_, ?_, ?_, ?_⟩
    · exact Or.inl (fun x h => h)
    · exact Or.inr (fun _ => trivial)
    · intro z hz; exact hCempty z hz
    · intro z hz; trivial
    · intro z hz; exact hz.1""",
  "In the indiscrete topology a closed set is either empty or the whole space. If C is full, disjointness forces D empty and the whole space and empty set separate them; if C is empty, empty and whole separate C and D.",
  "Analyze the two disjuncts of O(¬C): the first forces C full classically, the second makes C empty, and choose whole/empty open witnesses accordingly.",
  "Classical logic converts ¬¬C z into C z in the first branch; no topology axioms are assumed, only the explicit indiscrete formula for O.",
  "Indiscrete spaces are normal because closed sets are only the two trivial subsets.")


# 073
E("topo_073", "separation_regular",
  wrap([REG, T2], "Reg → T2"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hReg : ∀ (C : Bool → Prop) (x : Bool), O (fun z => ¬ C z) → ¬ C x →
      ∃ U V, O U ∧ O V ∧ U x ∧ (∀ z, C z → V z) ∧ (∀ z, ¬ (U z ∧ V z)) := by
    intro C x hOC hnotCx
    rcases hOC with hnnC | hCempty
    · exact False.elim (hnnC x hnotCx)
    · refine ⟨fun _ : Bool => True, fun _ : Bool => False, ?_, ?_, ?_, ?_, ?_⟩
      · exact Or.inr (fun _ => trivial)
      · exact Or.inl (fun z h => h)
      · trivial
      · intro z hz; exact hCempty z hz
      · intro z hz; exact hz.2
  have hT2 := hh hReg
  rcases hT2 false true (by decide) with ⟨U, V, hOU, hOV, hUf, hVt, hdisj⟩
  rcases hOU with hnf | hfull
  · exact hnf false hUf
  · exact hdisj true ⟨hfull true, hVt⟩""",
  "The indiscrete topology on Bool has only the empty set and the whole space as open sets, and satisfies regularity because any closed set disjoint from x is either empty or no point lies outside it. Yet it is not Hausdorff: any open neighborhood of false and any open neighborhood of true both contain true, so they cannot be disjoint. Hence Reg alone does not imply T2.",
  "On Bool with the indiscrete open family (empty or full), verify Reg by case analysis on closedness of the complement and choose whole/empty witnesses, then refute T2 at distinct points false and true.",
  "This is the mutation deleting the T0 hypothesis from the valid implication T0 + Reg → T2: without T0 there is no way to obtain an initial separating open set, and the indiscrete two-point space is regular but not Hausdorff.",
  "Regularity without any point-distinguishing hypothesis does not produce disjoint neighborhoods between points.")

# 074
E("topo_074", "separation_regular",
  wrap([NORM, T1], "Norm → T1"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hNorm : ∀ (C D : Bool → Prop), O (fun z => ¬ C z) → O (fun z => ¬ D z) →
      (∀ z, ¬ (C z ∧ D z)) → ∃ U V, O U ∧ O V ∧ (∀ z, C z → U z) ∧ (∀ z, D z → V z) ∧ (∀ z, ¬ (U z ∧ V z)) := by
    intro C D hOC hOD hdisj
    rcases hOC with hnnC | hCempty
    · have hCfull : ∀ z, C z := fun z => Classical.byContradiction (fun hz => hnnC z hz)
      have hDempty : ∀ z, ¬ D z := fun z hDz => hdisj z ⟨hCfull z, hDz⟩
      refine ⟨fun _ : Bool => True, fun _ : Bool => False, ?_, ?_, ?_, ?_, ?_⟩
      · exact Or.inr (fun _ => trivial)
      · exact Or.inl (fun z h => h)
      · intro z hz; trivial
      · intro z hz; exact hDempty z hz
      · intro z hz; exact hz.2
    · refine ⟨fun _ : Bool => False, fun _ : Bool => True, ?_, ?_, ?_, ?_, ?_⟩
      · exact Or.inl (fun z h => h)
      · exact Or.inr (fun _ => trivial)
      · intro z hz; exact hCempty z hz
      · intro z hz; trivial
      · intro z hz; exact hz.1
  have hT1 := hh hNorm
  rcases hT1 false true (by decide) with ⟨U, hOU, hUfalse, hnotUtrue⟩
  rcases hOU with hnf | hfull
  · exact hnf false hUfalse
  · exact hnotUtrue (hfull true)""",
  "The indiscrete topology on Bool is normal because its only closed sets are the empty set and the whole space, which are trivially separable by empty and full open sets. It fails T1 because any open set containing false is the whole space and also contains true, so no open neighborhood of false avoids true.",
  "Use the indiscrete family on Bool, prove normality by splitting on the two closed-set cases and choosing empty/full witnesses, then refute T1 at ordered pair (false,true).",
  "Normality does not force any separation between points; without T1 the indiscrete topology is normal but cannot distinguish distinct points.",
  "A normal space can be completely unable to separate individual points.")

# 075
E("topo_075", "separation_regular",
  wrap([NORM, REG], "Norm → Reg"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hNorm : ∀ (C D : Bool → Prop), O (fun z => ¬ C z) → O (fun z => ¬ D z) →
      (∀ z, ¬ (C z ∧ D z)) → ∃ U V, O U ∧ O V ∧ (∀ z, C z → U z) ∧ (∀ z, D z → V z) ∧ (∀ z, ¬ (U z ∧ V z)) := by
    intro C D hOC hOD hdisj
    rcases hOC with hnnCf | hCempty
    · have hCfalse : C false := Classical.byContradiction (fun hnc => hnnCf hnc)
      rcases hOD with hnnDf | hDempty
      · have hDfalse : D false := Classical.byContradiction (fun hnd => hnnDf hnd)
        exact False.elim (hdisj false ⟨hCfalse, hDfalse⟩)
      · refine ⟨fun _ : Bool => True, fun _ : Bool => False, ?_, ?_, ?_, ?_, ?_⟩
        · exact Or.inr (fun _ => trivial)
        · exact Or.inl (fun h => h)
        · intro z hz; trivial
        · intro z hz; exact hDempty z hz
        · intro z hz; exact hz.2
    · refine ⟨fun _ : Bool => False, fun _ : Bool => True, ?_, ?_, ?_, ?_, ?_⟩
      · exact Or.inl (fun h => h)
      · exact Or.inr (fun _ => trivial)
      · intro z hz; exact hCempty z hz
      · intro z hz; trivial
      · intro z hz; exact hz.1
  have hReg := hh hNorm
  let C : Bool → Prop := fun z => z = false
  have hCclosed : O (fun z => ¬ C z) := Or.inl (fun h0 => h0 rfl)
  have hnotCtrue : ¬ C true := by decide
  rcases hReg C true hCclosed hnotCtrue with ⟨U, V, hOU, hOV, hUtrue, hCV, hdisj⟩
  have hVfalse : V false := hCV false rfl
  rcases hOV with hnfV | hfullV
  · exact hnfV hVfalse
  · exact hdisj true ⟨hUtrue, hfullV true⟩""",
  "Sierpinski space on Bool is normal: its closed sets are empty, {false}, and Bool, and any two disjoint closed sets can be separated by empty and full open sets because at most one of a disjoint pair contains false. It is not regular because the closed singleton {false} cannot be separated from the point true: any open set containing false is the whole space and thus intersects every open set containing true, including any open set containing {false}.",
  "Take O U ≡ ¬U false ∨ ∀ x, U x on Bool, verify normality by classifying closed sets through the two disjuncts, then refute Reg for C = {false} and point true by forcing V false and showing V must meet U at true.",
  "Normality only separates disjoint closed sets; without T1 singletons need not be closed and point-versus-closed-set separation can fail. Sierpinski space is the finite witness.",
  "A normal space need not be regular when points are not closed.")

# 076
E("topo_076", "separation_regular",
  wrap([REG, T0], "Reg → T0"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  have hReg : ∀ (C : Bool → Prop) (x : Bool), O (fun z => ¬ C z) → ¬ C x →
      ∃ U V, O U ∧ O V ∧ U x ∧ (∀ z, C z → V z) ∧ (∀ z, ¬ (U z ∧ V z)) := by
    intro C x hOC hnotCx
    rcases hOC with hnnC | hCempty
    · exact False.elim (hnnC x hnotCx)
    · refine ⟨fun _ : Bool => True, fun _ : Bool => False, ?_, ?_, ?_, ?_, ?_⟩
      · exact Or.inr (fun _ => trivial)
      · exact Or.inl (fun z h => h)
      · trivial
      · intro z hz; exact hCempty z hz
      · intro z hz; exact hz.2
  have hT0 := hh hReg
  rcases hT0 false true (by decide) with hxy | hyx
  · rcases hxy with ⟨U, hOU, hUf, hnotUt⟩
    rcases hOU with hnf | hfull
    · exact hnf false hUf
    · exact hnotUt (hfull true)
  · rcases hyx with ⟨U, hOU, hUt, hnotUf⟩
    rcases hOU with hnf | hfull
    · exact hnf true hUt
    · exact hnotUf (hfull false)""",
  "The indiscrete topology on Bool has only empty and full open sets, so no open set can contain one of two distinct points while excluding the other. Regularity holds trivially as in the other indiscrete examples, but T0 fails at distinct false and true because neither directed separation exists.",
  "Take the indiscrete family on Bool, verify Reg by splitting on closedness of the complement, then refute both disjuncts of T0 at distinct false and true.",
  "Regularity is a point-versus-closed-set separation property and does not imply point-versus-point distinguishability; the indiscrete two-point space is regular but not even T0.",
  "A regular space can fail to distinguish any pair of points.")

# 077
E("topo_077", "finite_countermodels",
  """let O : (Fin 3 → Prop) → Prop := fun U => U 0 ∨ ∀ x, ¬ U x;
  let T1 : Prop := ∀ x y, x ≠ y → ∃ U, O U ∧ U x ∧ ¬ U y;
  T1""",
  "BROKEN",
  """by
  intro h
  dsimp only at h
  rcases h 1 0 (by decide) with ⟨U, hOU, hU1, hnotU0⟩
  rcases hOU with hU0 | hUempty
  · exact hnotU0 hU0
  · exact hUempty 1 hU1""",
  "The particular-point topology on Fin 3 with distinguished point 0 has open sets ∅ and all subsets containing 0. For distinct points 1 and 0, T1 would require an open set containing 1 but not 0; however every nonempty open set contains 0, and the empty set does not contain 1.",
  "Use the particular-point open predicate U 0 ∨ ∀ x, ¬ U x on Fin 3 and evaluate the T1 requirement at ordered pair (1,0).",
  "The distinguished point 0 belongs to every nonempty open set, preventing directed separation of 1 from 0; dropping this point-containment restriction would change the topology entirely.",
  "A particular-point topology is T0 but not T1 because no open set can contain a non-distinguished point while excluding the distinguished one.")

# 078
E("topo_078", "finite_countermodels",
  """let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 2 ∨ ∀ x, U x;
  let T2 : Prop := ∀ x y, x ≠ y → ∃ U V, O U ∧ O V ∧ U x ∧ V y ∧ ∀ z, ¬ (U z ∧ V z);
  T2""",
  "BROKEN",
  """by
  intro h
  dsimp only at h
  rcases h 2 0 (by decide) with ⟨U, V, hOU, hOV, hU2, hV0, hdisj⟩
  rcases hOU with hnf | hfull
  · exact hnf hU2
  · exact hdisj 0 ⟨hfull 0, hV0⟩""",
  "The excluded-point topology on Fin 3 with excluded point 2 has open sets all sets avoiding 2 together with the whole space. For distinct points 2 and 0, any open neighborhood of 2 must be the whole space, which contains 0; hence it cannot be disjoint from any open neighborhood of 0.",
  "Use the excluded-point open predicate ¬ U 2 ∨ ∀ x, U x on Fin 3 and refute Hausdorff separation at pair (2,0) by forcing an open neighborhood of 2 to be full.",
  "Every non-whole open set avoids the excluded point 2, so point 2 has only the whole space as neighborhood and cannot be Hausdorff-separated from another point.",
  "The excluded-point space is T0 but fails Hausdorff separation at the excluded point.")

# 079
E("topo_079", "finite_countermodels",
  """let O : (Fin 3 → Prop) → Prop := fun U => U 0 ∨ ∀ x, ¬ U x;
  """ + REG.replace("α", "Fin 3") + """
  Reg""",
  "BROKEN",
  """by
  intro h
  dsimp only at h
  let C : Fin 3 → Prop := fun z => z = 1
  have hCclosed : (fun U : Fin 3 → Prop => U 0 ∨ ∀ x, ¬ U x) (fun z => ¬ C z) := Or.inl (by decide)
  have hnotC0 : ¬ C 0 := by decide
  rcases h C 0 hCclosed hnotC0 with ⟨U, V, hOU, hOV, hU0, hCV, hdisj⟩
  have hV1 : V 1 := hCV 1 rfl
  rcases hOV with hV0 | hVempty
  · exact hdisj 0 ⟨hU0, hV0⟩
  · exact hVempty 1 hV1""",
  "In the particular-point topology on Fin 3 with distinguished point 0, the singleton C = {1} is closed because its complement {0,2} contains 0 and is open. The point 0 lies outside C, but any open set V containing C is nonempty and hence contains 0; thus it intersects every neighborhood U of 0, so regularity fails.",
  "Use the particular-point topology on Fin 3, take C = {1} and x = 0, verify C is closed, then observe that any open set containing 1 must contain 0, contradicting disjointness with U containing 0.",
  "In a particular-point space every nonempty open set contains the distinguished point, so no closed nonempty set avoiding that point can be separated from it by disjoint opens.",
  "A particular-point space is not regular because all nonempty opens must meet at the distinguished point.")

# 080
E("topo_080", "finite_countermodels",
  """let O : (Fin 3 → Prop) → Prop := fun U => U 0 ∨ ∀ x, ¬ U x;
  """ + NORM.replace("α", "Fin 3") + """
  Norm""",
  "BROKEN",
  """by
  intro h
  dsimp only at h
  let C : Fin 3 → Prop := fun z => z = 1
  let D : Fin 3 → Prop := fun z => z = 2
  have hCclosed : (fun U : Fin 3 → Prop => U 0 ∨ ∀ x, ¬ U x) (fun z => ¬ C z) := Or.inl (by decide)
  have hDclosed : (fun U : Fin 3 → Prop => U 0 ∨ ∀ x, ¬ U x) (fun z => ¬ D z) := Or.inl (by decide)
  have hdisj : ∀ z : Fin 3, ¬ (C z ∧ D z) := by
    intro z hz
    rw [hz.1] at hz
    exact absurd hz.2 (by decide)
  rcases h C D hCclosed hDclosed hdisj with ⟨U, V, hOU, hOV, hCU, hDV, hsepd⟩
  have hU1 : U 1 := hCU 1 rfl
  have hV2 : V 2 := hDV 2 rfl
  have hU0 : U 0 := by
    rcases hOU with hU0 | hUempty
    · exact hU0
    · exact False.elim (hUempty 1 hU1)
  have hV0 : V 0 := by
    rcases hOV with hV0 | hVempty
    · exact hV0
    · exact False.elim (hVempty 2 hV2)
  exact hsepd 0 ⟨hU0, hV0⟩""",
  "In the particular-point topology on Fin 3 with point 0, the singletons C = {1} and D = {2} are disjoint closed sets since their complements contain the distinguished point 0 and are open. Any open set containing C or D is nonempty and therefore contains 0, so two such open sets necessarily intersect at 0; normality fails.",
  "Take C = {1} and D = {2} in the particular-point topology on Fin 3 with distinguished point 0, verify both are disjoint closed, force any open supersets of nonempty C and D to contain 0, and derive a common point.",
  "The complement of a singleton not containing 0 is open, so distinct non-distinguished singletons give disjoint closed sets, while every nonempty open set includes 0, obstructing disjoint open separation.",
  "A particular-point space is not normal because all nonempty open sets share the distinguished point.")

# 081
E("topo_081", "finite_countermodels",
  "∀ U : Fin 3 → Prop, ¬ U 2 ∨ ∀ x, U x",
  "BROKEN",
  """by
  intro h
  have hbad := h (fun x : Fin 3 => x = 2)
  rcases hbad with hnf | hfull
  · exact hnf rfl
  · exact absurd (hfull 0) (by decide)""",
  "The excluded-point topology on Fin 3 is not discrete: the singleton {2} containing the excluded point 2 is not open. Indeed the proposed open-family predicate for U = {2} fails because U 2 is true so the first disjunct is false, while U 0 is false so U is not full.",
  "Take U = {2} in Fin 3 and evaluate the excluded-point open predicate ¬ U 2 ∨ ∀ x, U x, obtaining contradictions in both disjuncts.",
  "Only sets avoiding 2 plus the full space are open, so the singleton {2} is a concrete finite witness to non-discreteness.",
  "A nontrivial excluded-point topology is not discrete because the excluded point has no small open neighborhood.")

# 082
E("topo_082", "finite_countermodels",
  """let O : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x);
  let T0 : Prop := ∀ x y, x ≠ y → (∃ U, O U ∧ U x ∧ ¬ U y) ∨ (∃ U, O U ∧ U y ∧ ¬ U x);
  T0""",
  "BROKEN",
  """by
  intro h
  dsimp only at h
  rcases h false true (by decide) with hxy | hyx
  · rcases hxy with ⟨U, hOU, hUf, hnotUt⟩
    rcases hOU with hnf | hfull
    · exact hnf false hUf
    · exact hnotUt (hfull true)
  · rcases hyx with ⟨U, hOU, hUt, hnotUf⟩
    rcases hOU with hnf | hfull
    · exact hnf true hUt
    · exact hnotUf (hfull false)""",
  "The indiscrete topology on Bool has only the empty set and the whole space as opens. Neither can contain false without true or contain true without false in a way that separates the two distinct points, so neither disjunct of T0 holds for the pair (false,true).",
  "Take the indiscrete family on Bool and refute both disjuncts of T0 at distinct false and true by noting every open set is either empty or full.",
  "With only trivial open sets no exclusion U x ∧ ¬ U y is possible between distinct x,y, so T0 fails.",
  "An indiscrete space with at least two points cannot distinguish any pair of points.")

# 083
E("topo_083", "finite_countermodels",
  """let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 2 ∨ ∀ x, U x;
  """ + REG.replace("α", "Fin 3") + """
  Reg""",
  "BROKEN",
  """by
  intro h
  dsimp only at h
  let C : Fin 3 → Prop := fun z => z = 2
  have hCclosed : (fun U : Fin 3 → Prop => ¬ U 2 ∨ ∀ x, U x) (fun z => ¬ C z) := by
    refine Or.inl ?_
    intro h0
    exact h0 rfl
  have hnotC0 : ¬ C 0 := by decide
  rcases h C 0 hCclosed hnotC0 with ⟨U, V, hOU, hOV, hU0, hCV, hdisj⟩
  have hV2 : V 2 := hCV 2 rfl
  rcases hOV with hnfV | hfullV
  · exact hnfV hV2
  · exact hdisj 0 ⟨hU0, hfullV 0⟩""",
  "In the excluded-point topology on Fin 3 with point 2, C = {2} is closed since its complement avoids 2 and is open. The point 0 lies outside C, and any open V containing C must contain 2, forcing V to be the whole space; hence V contains 0 and intersects every neighborhood U of 0, defeating regularity.",
  "Use excluded-point topology on Fin 3, C = {2}, and x = 0; show C is closed, then force any open V containing C to be full because it contains the excluded point 2.",
  "Any open set containing the excluded point is full, so it cannot be disjoint from a nonempty neighborhood of another point; regularity fails at the excluded-point singleton.",
  "The excluded-point space is normal but not regular because closed sets containing the excluded point meet every neighborhood of every other point.")


# 084
E("topo_084", "open_algebra",
  wrap([TOPO, CLOSED], "Topo → ∀ C, Closed C → O C"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  let C : Bool → Prop := fun x => x = false
  have hC : O (fun x => ¬ C x) := Or.inl (fun h0 => h0 rfl)
  have hOC := hh ⟨hE, hF, hI, hUn⟩ C hC
  rcases hOC with hnf | hfull
  · exact hnf rfl
  · exact absurd (hfull true) (by intro h0; cases h0)""",
  "In Sierpinski space on Bool, C = {false} is closed because its complement {true} is open. However C itself is not open: the open-family predicate ¬U false ∨ ∀ x, U x fails for {false} because false belongs to it while true does not.",
  "Take the Sierpinski topology on Bool, witness C = {false} with its open complement {true}, then refute openness of C by evaluating the open predicate.",
  "Closedness means the complement is open, not that the set itself is open; without assuming clopen sets the implication fails.",
  "Closed sets are not automatically open in a non-discrete topology.")

# 085
E("topo_085", "open_algebra",
  wrap([TOPO, CLOSED], "Topo → ∀ U V, O U → O V → Closed (fun x => U x ∨ V x)"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  let U : Bool → Prop := fun z => z = true
  let V : Bool → Prop := fun z => False
  have hOU : O U := Or.inl (by decide)
  have hOV : O V := Or.inl (fun h0 => h0)
  have hClosed := hh ⟨hE, hF, hI, hUn⟩ U V hOU hOV
  rcases hClosed with hnf | hfull
  · apply hnf
    intro h0
    rcases h0 with h1 | h2
    · cases h1
    · exact h2
  · exact (hfull true) (Or.inl rfl)""",
  "In Sierpinski space on Bool, the singleton U = {true} is open and the empty set V is open, so their union is {true}. This union is not closed because its complement contains false but is not the whole space; explicitly the closedness predicate requires openness of the complement predicate ¬(U ∨ V), which fails at true and false.",
  "Use Sierpinski space on Bool with U = {true} and V = empty; evaluate closedness of their union by checking the complement predicate against the open-family definition.",
  "Open sets are not automatically closed, so a union of opens can fail to be closed; the missing hypothesis would be that the opens are clopen.",
  "Being open does not imply being closed, and unions of open sets can remain non-closed.")

# 086
E("topo_086", "open_algebra",
  wrap([TOPO], "Topo → ∀ U V, O U → O V → O (fun x => U x ∧ ¬ V x)"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  let U : Bool → Prop := fun _ => True
  let V : Bool → Prop := fun z => z = true
  have hOU : O U := Or.inr (fun _ => trivial)
  have hOV : O V := Or.inl (by decide)
  have hDiff := hh ⟨hE, hF, hI, hUn⟩ U V hOU hOV
  rcases hDiff with hnf | hfull
  · apply hnf
    exact ⟨trivial, (fun h0 : false = true => by cases h0)⟩
  · exact (hfull true).2 rfl""",
  "Take Sierpinski space on Bool with U the whole space and V = {true}. Both are open, but U \\ V = {false} is not open in the Sierpinski topology because the set contains false and omits true.",
  "Use U = Bool and V = {true} in the Sierpinski topology on Bool, evaluate the set-difference predicate at false and true, and contradict both disjuncts of the open-family definition.",
  "Set difference of open sets need not be open: it is U ∩ Vᶜ and complements of open sets need not be open.",
  "Removing an open set from another open set can leave a non-open remainder.")

# 087
E("topo_087", "open_algebra",
  wrap([TOPO, CLOSED], "Topo → ∀ U V, O U → O V → Closed (fun x => U x ∧ V x)"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  let U : Bool → Prop := fun _ => True
  let V : Bool → Prop := fun z => z = true
  have hOU : O U := Or.inr (fun _ => trivial)
  have hOV : O V := Or.inl (by decide)
  have hClosed := hh ⟨hE, hF, hI, hUn⟩ U V hOU hOV
  rcases hClosed with hnf | hfull
  · apply hnf
    intro h0
    cases h0.2
  · exact (hfull true) ⟨trivial, rfl⟩""",
  "In Sierpinski space on Bool, the whole space and the singleton {true} are open, and their intersection is {true}. That singleton is not closed because its complement {false} is not open; the closedness predicate for the intersection fails under the open-family definition.",
  "Take U = Bool and V = {true} in the Sierpinski topology on Bool, evaluate the complement of their intersection against the open predicate, and refute both disjuncts.",
  "Intersecting open sets yields an open set, not necessarily a closed one; complementing that intersection need not stay open.",
  "An intersection of open sets is open but need not be closed.")

# 088
E("topo_088", "interior_basics",
  wrap([TOPO, CLOSED, INT], "Topo → ∀ A, Closed (fun x => Int A x)"),
  "BROKEN",
  """by
  intro h
  let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 2 ∨ ∀ x, U x
  have hh := h (α := Fin 3) (O := O)
  dsimp only at hh
""" + excl_topo_snippet("O", "Fin 3", "2") + """
  let A : Fin 3 → Prop := fun x => x = 0 ∨ x = 2
  have hIntClosed := hh ⟨hE, hF, hI, hUn⟩ A
  rcases hIntClosed with hnotX2 | hfull
  · apply hnotX2
    intro hInt2
    rcases hInt2 with ⟨U, hOU, hU2, hUC⟩
    rcases hOU with hnf | hfullU
    · exact absurd hU2 hnf
    · exact absurd (hUC 1 (hfullU 1)) (by decide)
  · have hX0 := hfull 0
    apply hX0
    refine ⟨fun y : Fin 3 => y = 0, Or.inl (by decide), rfl, ?_⟩
    intro y hy
    rw [hy]
    exact Or.inl rfl""",
  "This is the mutation of topo_026 obtained by deleting the closedness hypothesis on A. The same excluded-point topology on Fin 3 with excluded point 2 and A = {0,2} still refutes the conclusion: the interior of A is {0}, and {0} is not closed because its complement {1,2} is not open.",
  "Use the excluded-point topology on Fin 3 with point 2, take the arbitrary set A = {0,2}, compute Int A = {0}, and show the complement of Int A fails to be open.",
  "Deleting Closed A leaves the interior operation applied to an arbitrary set whose interior need not be closed; the original hypothesis merely checked that a specific closed set's interior was closed, and even that failed.",
  "The interior of an arbitrary set need not be closed.")

# 089
E("topo_089", "closure_basics",
  wrap([TOPO, CL], "Topo → ∀ A, O (fun x => Cl A x)"),
  "BROKEN",
  """by
  intro h
  let O : (Fin 3 → Prop) → Prop := fun U => ¬ U 2 ∨ ∀ x, U x
  have hh := h (α := Fin 3) (O := O)
  dsimp only at hh
""" + excl_topo_snippet("O", "Fin 3", "2") + """
  let A : Fin 3 → Prop := fun x => x = 0
  have hclopen := hh ⟨hE, hF, hI, hUn⟩ A
  have hcl2 : (∀ U, O U → U 2 → ∃ y, A y ∧ U y) := by
    intro U hOU hU2
    rcases hOU with hnf | hfull
    · exact absurd hU2 hnf
    · exact ⟨0, rfl, hfull 0⟩
  have hnotcl1 : ¬ (∀ U, O U → U 1 → ∃ y, A y ∧ U y) := by
    intro hcl
    have hU : O (fun y : Fin 3 => y = 1) := Or.inl (by decide)
    rcases hcl (fun y : Fin 3 => y = 1) hU rfl with ⟨y, hyA, hyU⟩
    rw [hyA] at hyU
    exact absurd hyU (by decide)
  rcases hclopen with hnot2 | hfull
  · exact hnot2 hcl2
  · exact hnotcl1 (hfull 1)""",
  "This is the mutation of topo_016 obtained by deleting the openness hypothesis O A. In the excluded-point topology on Fin 3 with point 2, take the arbitrary set A = {0}; its closure is {0,2}, which is not open since it contains 2 without being the whole space and omits 1.",
  "Use excluded-point topology on Fin 3 with point 2 and A = {0}; show 2 lies in the closure, 1 does not, and the resulting closure predicate fails the open-set condition.",
  "Dropping openness of A only weakens the hypotheses; the broader assertion that every closure is open still fails, witnessed by a non-open A whose closure {0,2} is not open.",
  "Closures of arbitrary sets need not be open.")

# 090
E("topo_090", "continuity_composition",
  """∀ {α β γ : Type} (O : (α → Prop) → Prop) (T : (β → Prop) → Prop)
    (S : (γ → Prop) → Prop) (f : α → β) (g : β → γ),
  let Contf : Prop := ∀ U, T U → O (fun x => U (f x));
  let ContComp : Prop := ∀ U, S U → O (fun x => U (g (f x)));
  Contf → ContComp""",
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  let T : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  let S : (Bool → Prop) → Prop := fun _ => True
  have hh := h (α := Bool) (β := Bool) (γ := Bool) (O := O) (T := T) (S := S)
    (f := fun x : Bool => x) (g := fun x : Bool => x)
  dsimp only at hh
  have hcontf : ∀ U, T U → O (fun x : Bool => U x) := by
    intro U hU
    exact hU
  have hcomp := hh hcontf
  have hbad := hcomp (fun b : Bool => b = false) trivial
  rcases hbad with hnf | hfull
  · exact hnf rfl
  · exact absurd (hfull true) (by intro h0; cases h0)""",
  "Take O = T = Sierpinski topology on Bool and S = discrete topology on Bool, with f = g = identity. The map f is continuous because its domain and codomain topologies agree, but the composite is the identity from Sierpinski to discrete, whose preimage of {false} is {false}, not Sierpinski-open.",
  "Use Sierpinski O and T, discrete S, and identity f,g on Bool; verify continuity of f trivially and evaluate continuity of the composite on the discrete-open predicate {false}.",
  "Deleting continuity of g leaves continuity of f insufficient to control the pullback of S-open sets through g; the middle map can destroy openness.",
  "A continuous first factor does not make a composite continuous when the second factor is discontinuous.")

# 091
E("topo_091", "closure_basics",
  wrap([TOPO, CL], "Topo → ∀ A x, Cl A x → ∀ U, O U → U x → ∃ y, A y ∧ U y ∧ y ≠ x"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun _ => True
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
  let A : Bool → Prop := fun z => z = false
  have hcl : (∀ U, O U → U false → ∃ y, A y ∧ U y) := by
    intro U hOU hUf
    exact ⟨false, rfl, hUf⟩
  have hTop : O (fun _ : Bool => False) ∧ O (fun _ : Bool => True) ∧
      (∀ U V, O U → O V → O (fun x => U x ∧ V x)) ∧
      (∀ {ι : Type}, ∀ F : ι → Bool → Prop, (∀ i, O (F i)) → O (fun x => ∃ i, F i x)) := by
    refine ⟨trivial, trivial, ?_, ?_⟩
    · intro U V hU hV; trivial
    · intro ι F hF; trivial
  have hbad := hh hTop A false hcl (fun z : Bool => z = false) trivial rfl
  rcases hbad with ⟨y, hyA, hyU, hyne⟩
  exact hyne hyA""",
  "Take Bool with the discrete topology (every predicate open) and A = {false}, x = false. Then x lies in the closure of A, but the open neighborhood U = {false} of x meets A only at x itself; every open neighborhood of x in the conclusion would need a witness y ∈ A distinct from x, impossible since A has only x.",
  "Use the discrete topology on Bool, A = {false}, x = false, and U = {false}; apply the claimed property to obtain a point y in A ∩ U with y ≠ false, contradicting A y = (y = false).",
  "Closure membership only requires every neighborhood to meet A, not to meet A away from x; isolated points of A defeat the distinct-witness conclusion.",
  "Isolated points belong to their own closure but are not limit points.")

# 092
E("topo_092", "closure_basics",
  wrap([TOPO], "Topo → ∀ (A : α → Prop) (x : α), ¬ A x → ∃ U, O U ∧ U x ∧ ∀ y, A y → ¬ U y"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  let A : Bool → Prop := fun z => z = true
  have hnotAfalse : ¬ A false := by decide
  have hsep := hh ⟨hE, hF, hI, hUn⟩ A false hnotAfalse
  rcases hsep with ⟨U, hOU, hUfalse, hdisj⟩
  rcases hOU with hnf | hfull
  · exact hnf hUfalse
  · exact hdisj true rfl (hfull true)""",
  "Take Sierpinski space on Bool with A = {true} and x = false, so x is outside A. Every open neighborhood U of false must be the whole space, which contains the point true of A; hence there is no open neighborhood of x avoiding A. Openness of A's complement is what would be needed, but A is not closed.",
  "Use the Sierpinski topology on Bool, A = {true}, x = false; force any open U containing false to be full and therefore to meet A at true, contradicting the asserted separation.",
  "Points outside A need an open neighborhood avoiding A only when A is closed; without closedness a point outside A can lie in the closure of A and every neighborhood must meet A.",
  "Being outside a set does not give a neighborhood avoiding it unless the set is closed.")

# 093
E("topo_093", "closure_basics",
  wrap([TOPO, CL], "Topo → ∀ A B, (∀ x, Cl A x) → (∀ x, Cl B x) → ∀ x, Cl (fun y => A y ∧ B y) x"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + indiscrete_topo_snippet() + """
  let A : Bool → Prop := fun z => z = false
  let B : Bool → Prop := fun z => z = true
  have hA : ∀ x : Bool, ∀ U, O U → U x → ∃ y, A y ∧ U y := by
    intro x U hOU hUx
    rcases hOU with hnf | hfull
    · exact False.elim (hnf x hUx)
    · exact ⟨false, rfl, hfull false⟩
  have hB : ∀ x : Bool, ∀ U, O U → U x → ∃ y, B y ∧ U y := by
    intro x U hOU hUx
    rcases hOU with hnf | hfull
    · exact False.elim (hnf x hUx)
    · exact ⟨true, rfl, hfull true⟩
  have hbad := hh ⟨hE, hF, hI, hUn⟩ A B hA hB false
  rcases hbad (fun _ : Bool => True) hF trivial with ⟨y, hAB, _⟩
  rcases hAB with ⟨hyA, hyB⟩
  rw [hyA] at hyB
  exact absurd hyB (by intro h0; cases h0)""",
  "In the indiscrete topology on Bool, every nonempty set is dense because every nonempty open set is the whole space. Thus A = {false} and B = {true} are both dense, yet A ∩ B is empty and its closure is empty, so false is not in the closure of the intersection.",
  "Use the indiscrete topology on Bool, take disjoint nonempty dense sets A = {false} and B = {true}, verify both closures are full, and show the intersection closure fails at false using the full open neighborhood.",
  "Density is not preserved under finite intersections in general; the missing hypothesis is openness or a Baire-type condition, and the indiscrete two-point space is a finite witness.",
  "Two dense sets can have empty intersection in a coarse space.")

# 094
E("topo_094", "interior_basics",
  wrap([TOPO, INT], "Topo → ∀ A, (∃ x, A x) → ∃ x, Int A x"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  let A : Bool → Prop := fun z => z = false
  have hnonempty : ∃ x : Bool, A x := ⟨false, rfl⟩
  have hbad := hh ⟨hE, hF, hI, hUn⟩ A hnonempty
  rcases hbad with ⟨x, hInt⟩
  rcases hInt with ⟨U, hOU, hUx, hUA⟩
  cases x
  · rcases hOU with hnf | hfull
    · exact absurd hUx hnf
    · exact absurd (hUA true (hfull true)) (by intro h0; cases h0)
  · exact absurd (hUA true hUx) (by intro h0; cases h0)""",
  "In Sierpinski space on Bool, the nonempty singleton A = {false} has empty interior: no open neighborhood of false is contained in {false} because every open set containing false is the whole space and contains true. Thus a nonempty set can have no interior points.",
  "Take A = {false} in the Sierpinski topology on Bool, assume an interior point x exists, and refute both possibilities x = false and x = true using openness of the witness U.",
  "Nonemptiness does not force interior nonemptiness; without assuming A is open (or has nonempty open subset) the conclusion fails.",
  "A nonempty subset can have empty interior, as the Sierpinski singleton shows.")

# 095
E("topo_095", "interior_basics",
  wrap([TOPO, CL, INT], "Topo → ∀ A x, Cl (fun y => Int A y) x ↔ Cl A x"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  let A : Bool → Prop := fun z => z = false
  have hClA : (∀ U, O U → U false → ∃ y, A y ∧ U y) := by
    intro U hOU hUf
    exact ⟨false, rfl, hUf⟩
  have hNotClInt : ¬ (∀ U, O U → U false → ∃ y, (fun z => ∃ W, O W ∧ W z ∧ ∀ w, W w → A w) y ∧ U y) := by
    intro hcl
    rcases hcl (fun _ : Bool => True) hF trivial with ⟨y, hIntY, _⟩
    rcases hIntY with ⟨W, hOW, hWy, hWA⟩
    cases y
    · rcases hOW with hnf | hfullW
      · exact absurd hWy hnf
      · exact absurd (hWA true (hfullW true)) (by intro h0; cases h0)
    · exact absurd (hWA true hWy) (by intro h0; cases h0)
  have heq := hh ⟨hE, hF, hI, hUn⟩ A false
  exact hNotClInt (heq.mpr hClA)""",
  "In Sierpinski space on Bool, take A = {false} and x = false. The set A has empty interior because no open set containing false is contained in {false}; hence the closure of Int A is empty and excludes false. However false lies in the closure of A directly since any neighborhood of false contains false. Thus Cl(Int A) and Cl A differ at false.",
  "Use Sierpinski space on Bool with A = {false}; show Int A is empty so its closure excludes false, while false belongs to Cl A by the witness false.",
  "Taking interior before closure loses boundary points of a non-open set, so Cl(Int A) need not equal Cl A; the inclusion Cl(Int A) ⊆ Cl A is monotone but may be strict.",
  "The closure of the interior can be strictly smaller than the closure of the set.")


# 096
E("topo_096", "separation_basics",
  """∀ {α : Type} (O O' : (α → Prop) → Prop),
  let TopoO : Prop := """ + topo_body("O", "α") + """;
  let TopoO' : Prop := """ + topo_body("O'", "α") + """;
  let T1O : Prop := ∀ x y, x ≠ y → ∃ U, O U ∧ U x ∧ ¬ U y;
  let T1O' : Prop := ∀ x y, x ≠ y → ∃ U, O' U ∧ U x ∧ ¬ U y;
  TopoO → TopoO' → T1O → (∀ U, O' U → O U) → T1O'""",
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun _ => True
  let O' : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  have hh := h (α := Bool) (O := O) (O' := O')
  dsimp only at hh
""" + indiscrete_topo_snippet("O'", "Bool") + """
  have hT1 : ∀ x y : Bool, x ≠ y → ∃ U, O U ∧ U x ∧ ¬ U y := by
    intro x y hne
    exact ⟨fun z : Bool => z = x, trivial, rfl, fun hyx => hne hyx.symm⟩
  have hsub : ∀ U, O' U → O U := by
    intro U hU
    trivial
  have hT1' := hh ⟨trivial, trivial, by intro U V hU hV; trivial, by intro ι F hF; trivial⟩
    ⟨hE, hF, hI, hUn⟩ hT1 hsub
  rcases hT1' false true (by decide) with ⟨U, hOU, hUf, hnotUt⟩
  rcases hOU with hnf | hfull
  · exact hnf false hUf
  · exact hnotUt (hfull true)""",
  "Take O to be the discrete topology and O' the indiscrete topology on Bool. The indiscrete topology is coarser because every indiscrete-open set (empty or full) is discrete-open, and the discrete topology is T1 because singletons separate points. However the coarser indiscrete topology is not T1: no open set contains false without containing true.",
  "Compare the discrete and indiscrete topologies on Bool; verify O' is a coarser topology with O' U → O U, O is T1, and refute T1 for O' at ordered pair (false,true).",
  "T1 separation is not preserved when passing to a coarser topology, since removing open sets can destroy separating witnesses; the premise T1 O plus O'⊆O is insufficient.",
  "Making a topology coarser can destroy even weak point separation such as T1.")

# 097
E("topo_097", "interior_basics",
  wrap([TOPO, CL, INT], "Topo → ∀ (A : α → Prop) (x : α), A x → Int (fun y => Cl A y) x"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  let A : Bool → Prop := fun z => z = false
  have hInt := hh ⟨hE, hF, hI, hUn⟩ A false rfl
  rcases hInt with ⟨U, hOU, hUf, hUsub⟩
  rcases hOU with hnf | hfull
  · exact hnf hUf
  · have hClTrue : (∀ V, O V → V true → ∃ y, A y ∧ V y) := hUsub true (hfull true)
    have hnotCl : ¬ (∀ V, O V → V true → ∃ y, A y ∧ V y) := by
      intro hcl
      have hOV : O (fun z : Bool => z = true) := Or.inl (by decide)
      rcases hcl (fun z : Bool => z = true) hOV rfl with ⟨y, hyA, hyV⟩
      rw [hyA] at hyV
      exact absurd hyV (by decide)
    exact hnotCl hClTrue""",
  "In Sierpinski space on Bool, let A = {false} and x = false, so A x holds. The closure of A is A itself, and A has empty interior because no open neighborhood of false is contained in {false}: the only open neighborhood of false is the whole space. Thus x is not in the interior of Cl A, contradicting the claimed regular-open property A ⊆ Int(Cl A).",
  "Use the Sierpinski topology on Bool with A = {false} and x = false; any interior witness U of Cl A containing false must be full, but Cl A excludes true because the open singleton {true} misses A, yielding a contradiction.",
  "Membership in A does not imply membership in the interior of its closure; the formula Int(Cl A) is the regularization of A and can strictly omit points of A unless A is open in the right sense.",
  "A point of a set need not be interior to the closure of that set.")

# 098
E("topo_098", "continuity_refinement",
  """∀ {α β : Type} (O : (α → Prop) → Prop) (T T' : (β → Prop) → Prop)
    (f : α → β),
  let ContT : Prop := ∀ U, T U → O (fun x => U (f x));
  let ContT' : Prop := ∀ U, T' U → O (fun x => U (f x));
  ContT → (∀ U, T U → T' U) → ContT'""",
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  let T : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  let T' : (Bool → Prop) → Prop := fun _ => True
  have hh := h (α := Bool) (β := Bool) (O := O) (T := T) (T' := T') (f := fun x : Bool => x)
  dsimp only at hh
  have hcontT : ∀ U, T U → O (fun x : Bool => U x) := by
    intro U hU
    exact hU
  have hsub : ∀ U, T U → T' U := by
    intro U hU
    trivial
  have hcontT' := hh hcontT hsub
  have hbad := hcontT' (fun b : Bool => b = true) trivial
  rcases hbad with hnf | hfull
  · exact hnf true rfl
  · exact absurd (hfull false) (by intro h0; cases h0)""",
  "Take O and T to be the indiscrete topology on Bool, T' the discrete topology, and f the identity. The inclusion T U → T' U holds because every open set of T is open in the discrete topology T', and the identity is continuous from O to T since they coincide. But continuity into T' fails: the discrete-open singleton {true} pulls back to a non-open set in the indiscrete domain O.",
  "Use indiscrete O and T, discrete T', and identity f on Bool; verify continuity into T and the refinement inclusion T⊆T', then test the new T'-open singleton {true} against O-openness.",
  "Refining the codomain topology adds new open sets whose preimages need not be open; continuity into a coarser topology does not survive making the codomain finer.",
  "A continuous map into a coarse codomain need not remain continuous when the codomain is refined.")

# 099
E("topo_099", "continuity_refinement",
  """∀ {α β : Type} (O O' : (α → Prop) → Prop) (T : (β → Prop) → Prop)
    (f : α → β),
  let ContO : Prop := ∀ U, T U → O (fun x => U (f x));
  let ContO' : Prop := ∀ U, T U → O' (fun x => U (f x));
  ContO → (∀ U, O' U → O U) → ContO'""",
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun _ => True
  let O' : (Bool → Prop) → Prop := fun U => (∀ x, ¬ U x) ∨ (∀ x, U x)
  let T : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (β := Bool) (O := O) (O' := O') (T := T) (f := fun x : Bool => x)
  dsimp only at hh
  have hcontO : ∀ U, T U → O (fun x : Bool => U x) := by
    intro U hU
    trivial
  have hsub : ∀ U, O' U → O U := by
    intro U hU
    trivial
  have hcontO' := hh hcontO hsub
  have hTU : T (fun b : Bool => b = true) := Or.inl (by decide)
  have hbad := hcontO' (fun b : Bool => b = true) hTU
  rcases hbad with hnf | hfull
  · exact hnf true rfl
  · exact absurd (hfull false) (by intro h0; cases h0)""",
  "Take O to be the discrete topology, O' the indiscrete topology on Bool, T the Sierpinski topology, and f the identity. The inclusion O' U → O U holds because O contains all sets, and continuity with respect to the finer domain O is trivial since every preimage is open. But continuity with respect to the coarser O' fails for the Sierpinski-open singleton {true}, whose preimage {true} is not indiscrete-open.",
  "Use discrete O, indiscrete O', Sierpinski T, and identity f on Bool; verify ContO trivially and the coarsening inclusion O'⊆O, then test ContO' on the T-open predicate {true}.",
  "Coarsening the domain topology removes open sets that may be needed as preimages, so a map continuous with respect to a finer domain topology need not remain continuous for a coarser one.",
  "A map continuous out of a finer domain need not be continuous out of a coarser domain.")

# 100
E("topo_100", "open_algebra",
  wrap([TOPO, CLOSED], "Topo → ∀ C, Closed C → Closed (fun x => ¬ C x)"),
  "BROKEN",
  """by
  intro h
  let O : (Bool → Prop) → Prop := fun U => ¬ U false ∨ ∀ x, U x
  have hh := h (α := Bool) (O := O)
  dsimp only at hh
""" + excl_topo_snippet() + """
  let C : Bool → Prop := fun x => x = false
  have hC : O (fun x => ¬ C x) := Or.inl (fun h0 => h0 rfl)
  have hClosedComp := hh ⟨hE, hF, hI, hUn⟩ C hC
  rcases hClosedComp with hnf | hfull
  · exact hnf (fun h0 => h0 rfl)
  · exact (hfull true) (fun h0 : true = false => by cases h0)""",
  "In the Sierpinski topology on Bool, C = {false} is closed because its complement {true} is open. Its complement {true} is not closed: closedness of {true} would require the complement {false} to be open, but O {false} fails because false is in it and true is not. Thus the complement of a closed set need not itself be closed.",
  "Take Sierpinski space on Bool with C = {false}; verify C is closed via openness of {true}, then evaluate closedness of the complement predicate of C and refute both disjuncts of the open predicate.",
  "Complements of closed sets are open by definition, but not necessarily closed; the family of clopen sets is strictly smaller than the closed family in Sierpinski space.",
  "A closed set and its complement need not both be closed.")



# Record meaningful premise-deletion mutations against their original targets.
_by_id = {e["id"]: e for e in entries}
_mutations = {
    "topo_046": ("topo_039", "Contf (continuity of f from O to T)"),
    "topo_051": ("topo_040", "TopoO (domain topology axioms)"),
    "topo_073": ("topo_056", "T0 (point-separation hypothesis)"),
    "topo_088": ("topo_026", "Closed C (closedness of the set whose interior is taken)"),
    "topo_089": ("topo_016", "O A (openness of A)"),
    "topo_090": ("topo_039", "Contg (continuity of g from T to S)"),
}
for _mid, (_src, _drop) in _mutations.items():
    _by_id[_mid]["original_target"] = _by_id[_src]["target"]
    _by_id[_mid]["dropped_hypothesis"] = _drop

if __name__ == "__main__":
    lean_lines = []
    for e in entries:
        t = e["target"]
        p = e["proof"]
        if e["verdict"] == "PROVEN":
            lean_lines.append(f"theorem {e['id']}_cert : ({t}) := {p}\n#print axioms {e['id']}_cert\n")
        else:
            lean_lines.append(f"theorem {e['id']}_cert : ¬ ({t}) := {p}\n#print axioms {e['id']}_cert\n")
    open("dataset/topology/Batch.lean", "w").write("\n".join(lean_lines))
    with open("dataset/topology/claims.jsonl", "w") as f:
        for e in entries:
            f.write(json.dumps(e, ensure_ascii=False) + "\n")
    from collections import Counter
    print(len(entries), Counter(e["verdict"] for e in entries))
