#!/usr/bin/env python3
"""Build and submit one savant_bulk02 s31 solver record by number (1-5)."""
import json, subprocess, sys
from pathlib import Path

ROOT = Path('/home/naren/.t3/projects/elenchus')
SHARD = ROOT / 'research/savant_bulk02/s31'
ROWS = [json.loads(l) for l in (SHARD / 'manifest.jsonl').read_text().splitlines()]
BY_ID = {r['id']: r for r in ROWS}

CODES = {}

CODES['8d8960aaebc4aabf2d9be4ac-0'] = '''import Mathlib

universe u_1

theorem claim : ¬ (∀ {α : Type u_1} [DecidableEq α] [Fintype α] {f : Equiv.Perm α}, 1 < f.supportFinset.card) := by
  intro h
  have h1 := h (α := PUnit.{u_1+1}) (f := 1)
  simp at h1

theorem joint : ∃ (α : Type u_1) (_ : DecidableEq α) (_ : Fintype α) (f : Equiv.Perm α),
    ¬ (1 < f.supportFinset.card) ∧ f = 1 := by
  refine ⟨PUnit.{u_1+1}, inferInstance, inferInstance, 1, ?_, rfl⟩
  simp
'''

CODES['7ca974418738d186dd5ad11d-mpr'] = '''import Mathlib

open scoped Pointwise

universe u_1 u_2

theorem claim : ∀ {ι : Type u_1} {α : ι → Type u_2} [inst : DecidableEq ι] [inst_1 : (i : ι) → Zero (α i)] {s : Finset ι}
  {f : Π₀ (i : ι), α i} [inst_2 : (i : ι) → DecidableEq (α i)] {t : Π₀ (i : ι), Finset (α i)},
  t.support ⊆ s → (∀ (i : ι), f i ∈ t i) → f ∈ s.dfinsupp ⇑t := by
  intro ι α _ _ s f _ t ht h
  rw [Finset.mem_dfinsupp_iff]
  refine ⟨?_, fun i _ => h i⟩
  intro i hi
  rw [DFinsupp.mem_support_iff] at hi
  exact ht (DFinsupp.mem_support_iff.mpr fun h0 => hi (by
    have := h i
    rw [h0] at this
    simpa using this))
'''

CODES['7fecb3639d7e78a8873b35f0-0'] = '''import Mathlib

universe u v

theorem claim : ¬ (∀ {R : Type u} {M : Type v} [CommRing R] [AddCommGroup M] [Module R M]
    [Module.Free R M] [Module.Finite R M] {f : M →ₗ[R] M} [Nontrivial R],
    (minpoly R f).coeff 0 ≠ 0) := by
  intro h
  have hM : Module.Finite (ULift.{u} ℚ) (ULift.{v} ℚ) := by
    constructor
    rw [Submodule.fg_def]
    refine ⟨{1}, Set.finite_singleton 1, ?_⟩
    rw [eq_top_iff]
    intro y _
    rw [Submodule.mem_span_singleton]
    exact ⟨ULift.up.{u} y.down, by ext; simp⟩
  letI := hM
  have h0 : (minpoly (ULift.{u} ℚ) (0 : ULift.{v} ℚ →ₗ[ULift.{u} ℚ] ULift.{v} ℚ)).coeff 0 = 0 := by
    rw [minpoly.zero]
    simp
  exact h (R := ULift.{u} ℚ) (M := ULift.{v} ℚ) (f := 0) h0

theorem joint : ∃ (R : Type u) (M : Type v) (_ : CommRing R) (_ : AddCommGroup M) (_ : Module R M)
    (_ : Module.Free R M) (_ : Module.Finite R M) (f : M →ₗ[R] M) (_ : Nontrivial R),
    ¬ ((minpoly R f).coeff 0 ≠ 0) ∧ ¬ Function.Injective f := by
  refine ⟨ULift.{u} ℚ, ULift.{v} ℚ, inferInstance, inferInstance, inferInstance, inferInstance, ?_, 0, inferInstance, ?_, ?_⟩
  · constructor
    rw [Submodule.fg_def]
    refine ⟨{1}, Set.finite_singleton 1, ?_⟩
    rw [eq_top_iff]
    intro y _
    rw [Submodule.mem_span_singleton]
    exact ⟨ULift.up.{u} y.down, by ext; simp⟩
  · show ¬ ((minpoly (ULift.{u} ℚ) (0 : ULift.{v} ℚ →ₗ[ULift.{u} ℚ] ULift.{v} ℚ)).coeff 0 ≠ 0)
    rw [minpoly.zero]
    simp
  · show ¬ Function.Injective (0 : ULift.{v} ℚ →ₗ[ULift.{u} ℚ] ULift.{v} ℚ)
    intro hinj
    have h10 := hinj (show (0 : ULift.{v} ℚ →ₗ[ULift.{u} ℚ] ULift.{v} ℚ) 1 = (0 : ULift.{v} ℚ →ₗ[ULift.{u} ℚ] ULift.{v} ℚ) 0 from rfl)
    exact one_ne_zero h10
'''

CODES['c474b585461e67d664b53c96-mp'] = '''import Mathlib

universe u_1

theorem claim : ∀ {R : Type u_1} [CommRing R] [IsDomain R] (I : Ideal R), I.FG → IsIdempotentElem I → I = ⊥ ∨ I = ⊤ := by
  intro R _ _ I hI HI
  rcases eq_or_ne I ⊥ with h | h
  · exact Or.inl h
  right
  obtain ⟨r, hr, hr'⟩ := Submodule.exists_mem_and_smul_eq_self_of_fg_of_le_smul I I hI (by
    rw [Ideal.smul_eq_mul]
    exact HI.ge)
  have hr1 : r = 1 := by
    obtain ⟨x, hx, hx0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot h
    have hx' := hr' x hx
    rw [smul_eq_mul] at hx'
    have hzero : (r - 1) * x = 0 := by rw [sub_mul, one_mul, hx', sub_self]
    rcases mul_eq_zero.mp hzero with h' | h'
    · linear_combination h'
    · exact absurd h' hx0
  have h1 : (1 : R) ∈ I := hr1 ▸ hr
  exact Ideal.eq_top_of_unit_mem I 1 1 h1 (one_mul 1)
'''

CODES['b6bdfa6db6d1639518c7da0e-0'] = '''import Mathlib

universe u_3 u_4

def e : ULift.{u_3} ℕ ≃ ULift.{u_4} ℕ where
  toFun x := ULift.up.{u_4} x.down
  invFun y := ULift.up.{u_3} y.down
  left_inv x := by ext; rfl
  right_inv y := by ext; rfl

theorem claim : ¬ (∀ {α : Type u_3} {β : Type u_4} [Preorder α] [Preorder β] {e : α ≃ β} (s : Set α), Antitone ⇑(e.image s)) := by
  intro h
  have hanti := h (e := e) (s := Set.univ)
  have hab : (⟨ULift.up (0 : ℕ), by trivial⟩ : ↥(Set.univ : Set (ULift.{u_3} ℕ))) ≤ ⟨ULift.up (1 : ℕ), by trivial⟩ := by
    change (0 : ℕ) ≤ 1
    norm_num
  have hle := hanti hab
  have hle' : (e (ULift.up.{u_3} (1 : ℕ)) : ULift.{u_4} ℕ) ≤ (e (ULift.up.{u_3} (0 : ℕ)) : ULift.{u_4} ℕ) := hle
  have hle'' : (1 : ℕ) ≤ 0 := by simpa [e] using hle'
  omega

theorem joint : ∃ (α : Type u_3) (β : Type u_4) (_ : Preorder α) (_ : Preorder β) (e : α ≃ β) (s : Set α),
    ¬ Antitone ⇑(e.image s) ∧ ¬ Antitone ⇑e := by
  refine ⟨ULift.{u_3} ℕ, ULift.{u_4} ℕ, inferInstance, inferInstance, e, Set.univ, ?_, ?_⟩
  · intro h
    have hab : (⟨ULift.up (0 : ℕ), by trivial⟩ : ↥(Set.univ : Set (ULift.{u_3} ℕ))) ≤ ⟨ULift.up (1 : ℕ), by trivial⟩ := by
      change (0 : ℕ) ≤ 1
      norm_num
    have hle := h hab
    have hle' : (e (ULift.up.{u_3} (1 : ℕ)) : ULift.{u_4} ℕ) ≤ (e (ULift.up.{u_3} (0 : ℕ)) : ULift.{u_4} ℕ) := hle
    have hle'' : (1 : ℕ) ≤ 0 := by simpa [e] using hle'
    omega
  · intro h
    have h01 : (ULift.up.{u_3} (0 : ℕ) : ULift.{u_3} ℕ) ≤ ULift.up.{u_3} (1 : ℕ) := by
      change (0 : ℕ) ≤ 1
      norm_num
    have hle := h h01
    have hle' : (e (ULift.up.{u_3} (1 : ℕ)) : ULift.{u_4} ℕ) ≤ (e (ULift.up.{u_3} (0 : ℕ)) : ULift.{u_4} ℕ) := hle
    have hle'' : (1 : ℕ) ≤ 0 := by simpa [e] using hle'
    omega
'''

VIEWS = {}

VIEWS['8d8960aaebc4aabf2d9be4ac-0'] = {
 'reasoning': r'''To refute a universal statement it is enough to exhibit one admissible instance where the conclusion fails. Take the one-element type $\alpha$ in the prescribed universe and the identity permutation $f = 1$. The support of the identity is empty, because no point is moved, so the support Finset has cardinality $0$. The strict inequality $1 < 0$ is false, hence the universally quantified assertion fails. The type is chosen to satisfy both typeclass requirements: it is finite and has decidable equality. The same argument works for any inhabited type, but a one-element type is the cleanest witness because the support computation is immediate.''',
 'method': r'''The target is a universally quantified inequality about permutation supports. The only hypothesis that constrains the permutation is the one being deleted, so the natural search is for the smallest permutation: the identity. In Lean the negation is proven by introducing the assumed universal statement, instantiating it with `PUnit` at the successor universe (so that its type is exactly `Type u_1`), with the canonical instances and with `f := 1`, and then simplifying the resulting proposition. The simplification reduces the support of the identity to the empty Finset, whose cardinal is zero, producing the contradiction $1 < 0$.''',
 'hypothesis': r'''The deleted hypothesis is `h : f ≠ 1`, which excludes precisely the permutation with the smallest support. In the installed library, `supportFinset_eq_empty_iff` states that a permutation has empty support exactly when it is the identity, and `card_supportFinset_eq_zero` restates this at the level of cardinalities. With `h` present, a moved point exists, so the support is nonempty; moreover `card_supportFinset_ne_one` shows the cardinality cannot be exactly one, because a permutation's moved points lie on cycles of length at least two. Hence the original conclusion $1 < \#\operatorname{supp}(f)$ holds. Removing `h` admits the identity, for which the cardinality is zero, so the conclusion becomes false. The remaining assumptions `DecidableEq α` and `Fintype α` are computational requirements for forming the support Finset and counting it; they do not exclude the witness.''',
 'intuition': r'''A permutation's support measures how many points it actually moves. The inequality $1 < \#\operatorname{supp}(f)$ bundles two claims: the permutation is not the identity (the cardinality is not $0$), and it does not move exactly one point (the cardinality is not $1$). The second is a structural fact about cycles, but the first is exactly the deleted hypothesis. Without it, the identity is allowed and the counting assertion collapses. Realizing this needs only a finite type with decidable equality; one element suffices, and `PUnit` provides such a type in every universe.''',
 'textbook': r'''Let $\alpha$ be a finite type with decidable equality and let $f$ be a permutation of $\alpha$. The support is $\operatorname{supp}(f) = \{x \in \alpha : f(x) \neq x\}$. For the identity permutation this set is empty, so $\#\operatorname{supp}(1) = 0$ and the claim $1 < \#\operatorname{supp}(1)$ is false. Therefore the assertion "for every permutation $f$, $1 < \#\operatorname{supp}(f)$" is false. The original theorem avoids this by assuming $f \neq 1$: then the support is nonempty, and since every moved point lies on a cycle of length at least two, the cardinality is in fact at least two. The counterexample is valid on any inhabited finite type, in particular on the one-point type.''',
 'translation': 'Lean 4 proposition: ' + BY_ID['8d8960aaebc4aabf2d9be4ac-0']['lean']['target'],
 'conjecture': r'''Formulate a precise conjecture for investigation.
Let $\alpha$ be a finite type with decidable equality and let $f$ be a permutation of $\alpha$. What are the possible cardinalities of the support of $f$, and which additional hypothesis on $f$ makes the inequality $1 < \#\operatorname{supp}(f)$ valid? Characterize those permutations for which the strict inequality holds.''',
 'extension': r'''Several related results describe the support cardinality completely. `card_supportFinset_eq_zero` identifies cardinality zero with the identity; `card_supportFinset_ne_one` forbids cardinality one; `card_supportFinset_le_one` states that cardinality at most one is equivalent to being the identity. Consequently the cardinality is either zero (identity) or at least two. Restoring `h : f ≠ 1` recovers the true statement. A natural refinement is a lower bound in terms of the cycle structure, for example that the support cardinality is at least the length of the longest nontrivial cycle, or an exact formula as a sum of cycle lengths minus the number of cycles of length one.''',
}

VIEWS['7ca974418738d186dd5ad11d-mpr'] = {
 'reasoning': r'''Assume $t$ is supported on $s$ and that $f$ is pointwise a member of $t$, i.e. $f(i) \in t(i)$ for every $i$. We must show $f \in s.\mathrm{dfinsupp}(t)$. By the general membership lemma, an element of a finitely supported product of Finsets belongs to $s.\mathrm{dfinsupp}(t)$ exactly when its support is contained in $s$ and its value at every $i \in s$ lies in $t(i)$. The second condition is exactly the pointwise hypothesis restricted to $s$. For the first, take $i$ in the support of $f$; then $f(i) \neq 0$, and since $f(i) \in t(i)$ we get $t(i) \neq 0$, i.e. $i$ is in the support of $t$, which is contained in $s$ by hypothesis. Hence the support of $f$ lies in $s$ and the membership follows.''',
 'method': r'''Reduce the goal to the general characterization `Finset.mem_dfinsupp_iff`, which decomposes membership in a finitely supported product into a support condition and a pointwise condition. The pointwise condition is immediate from the hypothesis. For the support condition, use the implication $f(i) \neq 0 \to t(i) \neq 0$ derived from $f(i) \in t(i)$, together with the support containment $t.\mathrm{support} \subseteq s$. In Lean the support membership is handled by rewriting with `DFinsupp.mem_support_iff` on both sides, then deriving a contradiction from $t(i) = 0$ and $f(i) \in t(i)$.''',
 'hypothesis': r'''Two hypotheses drive the proof. The pointwise hypothesis $\forall i, f(i) \in t(i)$ supplies the second component of the membership characterization and also implies that wherever $f$ is nonzero, $t$ is nonzero. The support containment $t.\mathrm{support} \subseteq s$ then upgrades that implication to containment of the support of $f$ inside $s$. Without the support containment, the first component could fail at indices outside $s$ where $t$ is nonzero but $s$ is not: indeed the implication is false in that case, because the left side forces the support into $s$ while the right side does not constrain indices outside $s$.''',
 'intuition': r'''$s.\mathrm{dfinsupp}(t)$ consists of functions supported inside $s$ whose values at $i$ lie in the Finset $t(i)$. If $t$ is supported inside $s$, then any function that is pointwise in $t$ automatically has support inside $s$: it can only be nonzero where $t$ is nonzero, and $t$ vanishes outside $s$. So the support condition is free and only the pointwise condition remains. This is exactly the content of the implication from right to left.''',
 'textbook': r'''Let $s$ be a Finset of indices, $t$ a finitely supported family of finite sets with $\operatorname{supp}(t) \subseteq s$, and $f$ a finitely supported family with $f(i) \in t(i)$ for all $i$. For $i \in \operatorname{supp}(f)$ we have $f(i) \neq 0$, hence $t(i) \neq 0$, so $i \in \operatorname{supp}(t) \subseteq s$. Therefore $\operatorname{supp}(f) \subseteq s$, and together with the pointwise condition this gives $f \in s.\mathrm{dfinsupp}(t)$ by the definition of the finitely supported product of Finsets. Note that the zero of the family of Finsets is the pointwise singleton $\{0\}$, so $t(i) \neq 0$ exactly means $t(i)$ is not the singleton zero; this is the form used in the formal proof.''',
 'translation': 'Lean 4 proposition: ' + BY_ID['7ca974418738d186dd5ad11d-mpr']['lean']['target'],
 'conjecture': r'''Formulate a precise conjecture for investigation.
Let $\iota$ be a type with decidable equality, $\alpha$ a family of types with zero elements and decidable equality, $s$ a Finset of indices, $t$ a finitely supported family of Finsets supported on $s$, and $f$ a finitely supported family. Investigate whether being pointwise in $t$ is sufficient for membership of $f$ in the finitely supported product $s.\mathrm{dfinsupp}(t)$, and determine precisely where the support condition on $t$ is used.''',
 'extension': r'''The reverse implication is also true and does not need the support hypothesis: if $f \in s.\mathrm{dfinsupp}(t)$ then $f(i) \in t(i)$ for all $i$, as the general membership lemma shows. The support hypothesis $t.\mathrm{support} \subseteq s$ is only needed for the direction proven here. A useful corollary is the full equivalence $f \in s.\mathrm{dfinsupp}(t) \leftrightarrow \forall i, f(i) \in t(i)$ under that hypothesis. One can also ask what happens when $s$ is enlarged: the statement remains true for any $s$ containing the support of $t$, which shows the implication is stable under weakening of the support hypothesis.''',
}

VIEWS['7fecb3639d7e78a8873b35f0-0'] = {
 'reasoning': r'''The statement claims that for every commutative ring $R$, every finite free module $M$ and every endomorphism $f$, the constant coefficient of the minimal polynomial of $f$ is nonzero, provided $R$ is nontrivial. This is false without injectivity. Take $R = M = \mathbb{Q}$ lifted to the prescribed universes and $f = 0$. The minimal polynomial of the zero endomorphism is $X$, whose constant coefficient is $0$. The zero endomorphism is not injective because the module is nontrivial: it sends both $1$ and $0$ to $0$. All the retained hypotheses hold: the ring is a nontrivial commutative ring and the module is finite and free, so the conclusion fails.''',
 'method': r'''Universes matter: the target quantifies over $R : \mathrm{Type}\ u$ and $M : \mathrm{Type}\ v$, so the counterexample is built from $\mathrm{ULift}(\mathbb{Q})$ at the two universes. The module structure comes from the canonical lifting instances, freeness is inherited, and finite generation is proven directly by exhibiting the spanning set $\{1\}$ of the top submodule. The zero endomorphism has minimal polynomial $X$ by the general lemma for $\mathrm{minpoly}$ of zero in a nontrivial algebra, and injectivity fails on any nonzero element.''',
 'hypothesis': r'''The deleted hypothesis is injectivity of $f$. For an injective endomorphism, $0$ is not an eigenvalue, and this is reflected by the fact that $X$ does not divide the minimal polynomial; equivalently its constant coefficient is nonzero. The zero endomorphism is the extreme opposite case: its minimal polynomial is exactly $X$, whose constant coefficient vanishes. Nontriviality of the module is what makes the zero map non-injective, and nontriviality of the ring is retained as a hypothesis, so the witness satisfies every remaining assumption. The other retained hypotheses (finite, free module over a commutative ring) are satisfied by the one-dimensional vector space.''',
 'intuition': r'''The constant coefficient of the minimal polynomial is, up to sign, the product of the eigenvalues of the endomorphism (when the polynomial splits), and it vanishes exactly when $0$ is an eigenvalue. An injective endomorphism has no zero eigenvalue, hence a nonzero constant coefficient. Dropping injectivity allows the zero endomorphism, whose only eigenvalue is $0$, so the constant coefficient is necessarily zero. A one-dimensional module over a field is the smallest place where this can happen.''',
 'textbook': r'''Let $k$ be a field, $M = k$ and $f = 0$. The minimal polynomial of the zero endomorphism of a nonzero $k$-vector space is the polynomial $X$: indeed $X$ annihilates $0$, and no nonzero constant polynomial does because $1 \cdot m = m \neq 0$ for $m \neq 0$ while $0(m) = 0$. The constant coefficient of $X$ is $0$. The endomorphism $0$ is not injective since $M \neq 0$. Thus the assertion "for every finite free module over a nontrivial commutative ring and every endomorphism $f$, the constant coefficient of the minimal polynomial of $f$ is nonzero" is false. The injectivity hypothesis in the original theorem is essential: for injective $f$ one shows $X \nmid \mathrm{minpoly}(f)$, hence the constant coefficient does not vanish.''',
 'translation': 'Lean 4 proposition: ' + BY_ID['7fecb3639d7e78a8873b35f0-0']['lean']['target'],
 'conjecture': r'''Formulate a precise conjecture for investigation.
Let $R$ be a nontrivial commutative ring, $M$ a finite free $R$-module and $f : M \to M$ an $R$-linear endomorphism. Under what conditions on $f$ is the constant coefficient of the minimal polynomial of $f$ nonzero, and which property of $f$ is equivalent to its vanishing? Investigate the relation between the vanishing of that coefficient and the injectivity of $f$.''',
 'extension': r'''For injective endomorphisms the constant coefficient is nonzero, as in the source theorem. More precisely, the constant coefficient vanishes if and only if $X$ divides the minimal polynomial, which happens exactly when the endomorphism is not injective on a finite-dimensional space over a field. Over a general commutative ring, the same argument works whenever the module is finite and free: $X \mid \mathrm{minpoly}(f)$ means $f$ has a nonzero kernel vector in the appropriate sense. A natural extension is to characterize the exact power of $X$ dividing the minimal polynomial in terms of the kernel filtration of $f$.''',
}

VIEWS['c474b585461e67d664b53c96-mp'] = {
 'reasoning': r'''Assume $I$ is a finitely generated ideal with $I \cdot I = I$. If $I$ is the zero ideal there is nothing to prove. Otherwise pick a nonzero $x \in I$. Since $I$ is finitely generated and $I \le I \cdot I$, the Nakayama-type lemma for submodules produces an element $r \in I$ acting as the identity on $I$: $r \cdot y = y$ for every $y \in I$. Applying this to the nonzero $x$ gives $(r - 1)x = 0$; the ring is a domain, so $r = 1$. Hence $1 \in I$ and $I$ is the whole ring. Therefore an idempotent finitely generated ideal in a domain is either zero or the unit ideal.''',
 'method': r'''Split on whether $I = \bot$. In the nonzero case, feed finite generation and the inequality $I \le I \cdot I$ (from idempotence) into `Submodule.exists_mem_and_smul_eq_self_of_fg_of_le_smul`, which yields $r \in I$ acting as identity on $I$. Use a nonzero element of $I$ and the absence of zero divisors to force $r = 1$, then conclude $I = \top$ from $1 \in I$ via `Ideal.eq_top_of_unit_mem`.''',
 'hypothesis': r'''Three hypotheses interact. Finite generation $I.FG$ is what makes the Nakayama argument available: the element acting as identity on $I$ exists only for finitely generated submodules. Idempotence $I \cdot I = I$ provides the inclusion $I \le I \cdot I$ needed to apply that lemma. Being a domain is used at the end: from $(r-1)x = 0$ with $x \neq 0$ it forces $r - 1 = 0$, i.e. $r = 1$. Without the domain assumption an idempotent element could be a nontrivial idempotent, producing a proper nontrivial ideal, as happens in product rings. The conclusion is a disjunction reflecting the two possible idempotents in a domain: $0$ and $1$.''',
 'intuition': r'''Idempotent ideals behave like idempotent scalars: $I^2 = I$ says the ideal is a projection. In a domain the only idempotent scalars are $0$ and $1$, and finite generation lets the scalar act on the whole ideal, so the ideal itself must be $0$ or the whole ring. The finite generation is essential: without it one can have idempotent ideals that are neither zero nor the unit ideal.''',
 'textbook': r'''Let $R$ be a commutative ring, $I$ a finitely generated ideal with $I^2 = I$. Suppose $I \neq 0$ and choose $0 \neq x \in I$. By the finite generation of $I$ there exists $r \in I$ with $r y = y$ for all $y \in I$ (a standard consequence of Nakayama's lemma applied to $I$ as a submodule of $R$). In particular $r x = x$, so $(r - 1)x = 0$. If $R$ is a domain and $x \neq 0$, then $r = 1$. Thus $1 \in I$, i.e. $I = R$. Hence in a domain every finitely generated idempotent ideal is either $0$ or $R$.''',
 'translation': 'Lean 4 proposition: ' + BY_ID['c474b585461e67d664b53c96-mp']['lean']['target'],
 'conjecture': r'''Formulate a precise conjecture for investigation.
Let $R$ be a commutative ring and $I$ a finitely generated ideal satisfying $I^2 = I$. Determine the possible values of $I$ when $R$ is an integral domain, and investigate how the classification changes when the domain hypothesis is weakened to the presence of nontrivial idempotents.''',
 'extension': r'''A companion theorem, `isIdempotentElem_iff_of_fg`, shows that a finitely generated idempotent ideal is generated by a single idempotent element: $I = (e)$ with $e^2 = e$. In a domain the idempotent $e$ is $0$ or $1$, which recovers the classification proven here. In a general commutative ring, idempotent elements correspond to clopen subsets of the spectrum, so finitely generated idempotent ideals are exactly the ideals generated by idempotents, one for each direct factor of the ring. The finite generation hypothesis can also be replaced by a Noetherian assumption on the ring.''',
}

VIEWS['b6bdfa6db6d1639518c7da0e-0'] = {
 'reasoning': r'''The statement claims that for any equivalence $e$ between preorders and any set $s$, the map $e.image(s) : s \to e''s$ is antitone. This is false when $e$ is monotone but not antitone. Take $\alpha = \beta = \mathbb{N}$ lifted to the prescribed universes, $e$ the identity equivalence, and $s = \mathrm{univ}$. Then $e.image(s)$ is essentially the identity on $\mathbb{N}$, which is monotone. Applied to $0 \le 1$ antitonicity would require $1 \le 0$, a contradiction. The equivalence itself is also not antitone, so the deleted hypothesis fails at the same witness.''',
 'method': r'''Both the conclusion and the deleted hypothesis must fail at one witness. Choose the identity equivalence between universe-lifted copies of $\mathbb{N}$ and the full set $s = \mathrm{univ}$; the subtype $\mathrm{univ}$ is then order-isomorphic to $\mathbb{N}$ itself. For the conclusion, apply antitonicity to the pair $0 \le 1$ and derive $1 \le 0$ after reducing the subtype order and the image equivalence. For the deleted hypothesis, apply antitonicity of $e$ to the same pair and derive the same contradiction. The universe lifting ensures the types live exactly in $\mathrm{Type}\ u_3$ and $\mathrm{Type}\ u_4$.''',
 'hypothesis': r'''The deleted hypothesis is $\mathrm{Antitone}\ e$, i.e. that the equivalence reverses the order. It is exactly what would make the image map antitone: the image map sends $x \mapsto e(x)$, and the subtype orders are inherited, so antitonicity of the image map is the restriction of antitonicity of $e$. Without it, $e$ may be the identity, and the image map is the identity on the full subtype, which is monotone. On a two-element chain monotonicity and antitonicity are incompatible, which yields the failure. The remaining hypotheses are only the preorder structures, and $\mathbb{N}$ with its usual order provides them in any universe via lifting.''',
 'intuition': r'''An equivalence between preorders can be monotone or antitone; the statement asserts that the restriction of $e$ to a set is always order-reversing, which could only hold if $e$ itself reverses order. The identity is the clearest counterexample: it preserves order and reverses it only on trivial (subsingleton) orders. Choosing the full set keeps the subtype as large as the ambient type, so a two-point chain survives the restriction. Lifting $\mathbb{N}$ to the required universes preserves all the order structure.''',
 'textbook': r'''Let $\alpha = \beta = \mathbb{N}$ with the usual order, $e$ the identity equivalence and $s = \mathbb{N}$. The map $e.image(s) : s \to e''s$ is, after identifying both subtypes with $\mathbb{N}$, the identity. Since $0 \le 1$ but $1 \nleq 0$, this map is not antitone. The equivalence $e$ itself is also not antitone. Hence the assertion "for every equivalence $e$ between preorders and every set $s$, the image equivalence $s \to e''s$ is antitone" is false. The original theorem assumes $e$ antitone, and under that assumption the image map is the composite of $e$ with the monotone subtype inclusions, hence antitone.''',
 'translation': 'Lean 4 proposition: ' + BY_ID['b6bdfa6db6d1639518c7da0e-0']['lean']['target'],
 'conjecture': r'''Formulate a precise conjecture for investigation.
Let $\alpha$ and $\beta$ be preorders, $e : \alpha \simeq \beta$ an equivalence and $s$ a subset of $\alpha$. Characterize the order-theoretic properties of $e$ that are inherited by the restricted equivalence $s \to e''s$, and determine for which $s$ the monotonicity or antitonicity of $e$ transfers to the image map.''',
 'extension': r'''The true statements are: if $e$ is monotone then $e.image(s)$ is monotone, and if $e$ is antitone then $e.image(s)$ is antitone; both hold because the subtype inclusions are monotone and can be composed on either side. A refinement asks when the converse holds, i.e. when antitonicity of the restriction on a large set forces antitonicity of $e$; this fails for subsingleton sets, where the restriction is vacuously both monotone and antitone. For $s = \mathrm{univ}$ the image map is order-isomorphic to $e$, so the converse does hold there.''',
}

ORDER = [
 '8d8960aaebc4aabf2d9be4ac-0',
 '7ca974418738d186dd5ad11d-mpr',
 '7fecb3639d7e78a8873b35f0-0',
 'c474b585461e67d664b53c96-mp',
 'b6bdfa6db6d1639518c7da0e-0',
]

def build(i):
    rid = ORDER[i]
    row = BY_ID[rid]
    verdict = 'BROKEN' if 'drop' in row else 'PROVEN'
    rec = {
        'id': rid,
        'verdict': verdict,
        'target': row['lean']['target'],
        'code': CODES[rid],
        'views': VIEWS[rid],
    }
    return rec

if __name__ == '__main__':
    i = int(sys.argv[1]) - 1
    rec = build(i)
    rid = rec['id']
    assert not (SHARD / 'solver' / (rid + '.json')).exists(), 'record already exists'
    out = subprocess.run(
        ['python3', 'scripts/stream_queue.py', 'research/savant_bulk02/s31', 'submit'],
        input=json.dumps(rec, ensure_ascii=False) + '\n', text=True, cwd=ROOT,
        capture_output=True)
    print('submit', rid, 'rc', out.returncode)
    print(out.stdout)
    print(out.stderr)
