#!/usr/bin/env python3
"""Build the five solver records for s23part6 from the compiled attempt files."""
import json
from pathlib import Path

BASE = Path(__file__).resolve().parent
ROOT = BASE.parent
MANIFEST = ROOT / "manifest.jsonl"
ATT = BASE / "attempts"
SRC = BASE / "sources"

rows = [json.loads(l) for l in MANIFEST.read_text().splitlines() if l.strip()]

VIEWS = {}

VIEWS["d1aea280eaabf987dbe1f39c-1"] = {
    "reasoning": r"""The source proof composes two purely inseparable extensions with `IsPurelyInseparable.trans`, so it needs both $f$ and $g$ to be purely inseparable. The deleted hypothesis is exactly the second one. Take $F = E = \mathbb{Q}$ and $K = \mathbb{R}$, with $f = \operatorname{id}_{\mathbb{Q}}$ and $g$ the inclusion. The identity is purely inseparable because it is an isomorphism, but $g$ is not: $\sqrt{2}$ is separable over $\mathbb{Q}$ (it is integral, with monic polynomial $X^2 - 2$, and the characteristic is zero) yet $\sqrt{2} \notin \mathbb{Q} = \operatorname{range} g$. Hence $g \circ f = g$ is not purely inseparable.""",
    "method": r"""Refute at $F = E = \mathbb{Q}$ and $K = \mathbb{R}$ with $f$ the identity and $g$ the algebra map. The identity is purely inseparable. For $g$, use the defining criterion of pure inseparability: every separable element must lie in the range of the algebra map. The element $\sqrt{2}$ is separable over $\mathbb{Q}$ but irrational, giving the required violation.""",
    "hypothesis": r"""The dropped premise $g.IsPurelyInseparable$ is essential for composition. Pure inseparability is not preserved by an arbitrary extension of the codomain: post-composing with a separable algebraic extension destroys it. The retained premise only constrains $f$, while $g \circ f$ also depends on $g$; when $f$ is the identity the composite is literally $g$.""",
    "intuition": r"""Purely inseparable means "no separable part". The identity has none, but the inclusion $\mathbb{Q} \hookrightarrow \mathbb{R}$ has a large separable part: $\sqrt{2}$ is a separable algebraic element that is not rational. Composing with the identity cannot remove that separable part, so the composite keeps it.""",
    "textbook": r"""The statement is false. Let $F = E = \mathbb{Q}$, $K = \mathbb{R}$, $f = \operatorname{id}$ and let $g$ be the inclusion. Since $f$ is an isomorphism it is purely inseparable. But $g$ is not: the element $\sqrt{2} \in \mathbb{R}$ is separable over $\mathbb{Q}$, because in characteristic zero every integral element is separable and $\sqrt{2}$ is a root of the monic polynomial $X^2 - 2$; yet $\sqrt{2} \notin \mathbb{Q} = \operatorname{im} g$. Thus the retained hypothesis holds while $g \circ f = g$ is not purely inseparable.""",
    "translation": None,
    "conjecture": r"""Formulate a precise conjecture for investigation.
Let $F$, $E$, $K$ be fields and $f : F \to E$, $g : E \to K$ ring homomorphisms. If $f$ is purely inseparable, must $g \circ f$ be purely inseparable? Formulate the precise additional condition on $g$, or on the pair $(f, g)$, under which composition preserves pure inseparability.""",
    "extension": r"""Restoring $g.IsPurelyInseparable$ gives Mathlib's `RingHom.IsPurelyInseparable.comp`. The deletion separates the two roles: $f$ purely inseparable removes the separable part of $E/F$, but the composite $K/F$ can still acquire separable elements from $K/E$. In particular the theorem is a transitivity statement for pure inseparability, not a statement about the first map alone.""",
}

VIEWS["9470b3d29f262a904a0d9c1d-2"] = {
    "reasoning": r"""The source proof replaces $f$ by an a.e. equal nonnegative simple function and then applies `setToSimpleFunc_nonneg'`, whose hypothesis is exactly $hT_{nonneg}$: each operator $T s$ maps nonnegative values to nonnegative values. Without that hypothesis $T s$ is an arbitrary continuous linear map, so a nonnegative simple function can be sent to a negative value. The retained hypotheses $h_{zero}$ and finite additivity constrain $T$ as an additive set function only, not its sign.""",
    "method": r"""Take $\alpha$ a singleton, $\mu$ the Dirac measure at its point, $G' = G'' = \mathbb{R}$, and $T s = -\operatorname{id}$ when the point lies in $s$ and $T s = 0$ otherwise. This is finitely additive on disjoint measurable sets and vanishes on $\mu$-null sets. The constant simple function $f = 1$ is nonnegative, but $setToL1S\, T\, f = T(\mathrm{univ})(1) = -1 < 0$.""",
    "hypothesis": r"""The deleted hypothesis is essential: it is the only positivity assumption on the operators $T s$. Finite additivity and the null-set condition both hold for $s \mapsto -(\text{indicator of } s) \cdot \operatorname{id}$, yet the conclusion $0 \le setToL1S\, T\, f$ for $f \ge 0$ is precisely positivity of the integral against $T$. The retained hypotheses describe how $T$ decomposes a set, not which sign it assigns to positive values.""",
    "intuition": r"""An integral built from a signed operator can be negative even on a nonnegative function. The Dirac measure concentrates everything at one point, so the whole construction is decided by what $T$ does at that point, where we are free to choose $-1$. Null sets and additivity say nothing about that choice of sign.""",
    "textbook": r"""The statement is false. Let $\alpha$ be a singleton, $\mu$ the Dirac measure at its point, $G' = G'' = \mathbb{R}$, and $T s = -\operatorname{id}$ if the point lies in $s$, $T s = 0$ otherwise. Then $T$ is finitely additive on disjoint measurable sets, and $T s = 0$ whenever $\mu s = 0$. The constant function $f = 1$ is a nonnegative simple function, and $setToL1S\, T\, f = T(\mathrm{univ})(1) = -1$, which is not $\ge 0$.""",
    "translation": None,
    "conjecture": r"""Formulate a precise conjecture for investigation.
Let $T$ be a finitely additive map from measurable sets to continuous linear operators that vanishes on null sets. For which $T$ is the associated operator $setToL1S\, T$ positive on nonnegative simple functions? Formulate a precise necessary and sufficient condition on $T$.""",
    "extension": r"""Restoring $hT_{nonneg}$ gives Mathlib's `MeasureTheory.L1.SimpleFunc.setToL1S_nonneg`. The deletion shows the theorem is a two-part statement: $setToL1S\, T$ is additive using only $h_{zero}$ and finite additivity, while positivity needs positivity of every $T s$. A correct variant replaces $hT_{nonneg}$ by positivity of $T$ on the sets appearing in the support of $f$.""",
}

VIEWS["4c5d19e5cff2b0c1c59f3a9a-0"] = {
    "reasoning": r"""The source proof shows $z = z(yx) = (zy)x \in I$ for every $z$, so $I = \top$ as soon as $x \in I$ and $yx = 1$. The deleted hypothesis $x \in I$ is the only link between the unit $x$ and the ideal $I$; the equation $yx = 1$ alone constrains $x$ and $y$ but says nothing about which ideal contains $x$. In a nontrivial ring the zero ideal contains no unit, so the conclusion fails.""",
    "method": r"""Refute at the bottom ideal. In $\mathbb{Z}$ take $I = (0)$ and $x = y = 1$. Then $yx = 1$ holds, while $I \ne \top$ because $1 \notin (0)$.""",
    "hypothesis": r"""The dropped premise $x \in I$ is essential. It is what lets the proof place $z(yx)$ in $I$: $zy$ is arbitrary and $x \in I$ absorbs it. Without it, $yx = 1$ merely exhibits $x$ as a unit with left inverse $y$, and units need not lie in a proper ideal; the bottom ideal of a nontrivial ring is proper and contains no unit.""",
    "intuition": r"""A product equal to one makes $x$ a unit, not a member of every ideal. Ideals are closed under multiplication by arbitrary elements, so if $x \in I$ then $1 = yx \in I$ and $I$ is everything; if $x \notin I$ nothing propagates. The zero ideal of a nontrivial ring is the extreme case: it is proper and contains no unit.""",
    "textbook": r"""The statement is false. Let $R$ be any nontrivial ring, for instance $\mathbb{Z}$, let $I = 0$ be the zero ideal and take $x = y = 1$. Then $y \cdot x = 1 \cdot 1 = 1$. But $I \ne R$ since $1 \ne 0$ in a nontrivial ring, so the conclusion $I = \top$ fails. The deleted hypothesis fails too: $1 \notin (0)$.""",
    "translation": None,
    "conjecture": r"""Formulate a precise conjecture for investigation.
Let $\alpha$ be a semiring, $I$ an ideal of $\alpha$, and $x, y \in \alpha$ with $yx = 1$. Must $I$ be the whole ring? Formulate a precise necessary and sufficient condition on $x$ and $I$ for $I = \top$.""",
    "extension": r"""Restoring $x \in I$ gives Mathlib's `Ideal.eq_top_of_unit_mem`. The deletion isolates that the lemma is really about units: an ideal containing a unit is the whole ring. A correct variant without $x \in I$ would assume that $x$ is a unit of $I$, or conclude that the ideal generated by $x$ is $\top$.""",
}

VIEWS["4582d7024460fea4c9569be9-1"] = {
    "reasoning": r"""`consEquiv` identifies $v :: m$ with `Option m` by sending the occurrence of $v$ whose index is $m.\mathrm{count}\, v$ to `none` and every other occurrence to `some`. The deleted hypothesis $x.2 = m.\mathrm{count}\, v$ says precisely that $x$ is that occurrence. Without it, $x$ can be an earlier copy of $v$; its index is then $< m.\mathrm{count}\, v$ and `consEquiv` returns `some`, not `none`.""",
    "method": r"""Take $m = \{v\}$ with $v = 1$ in $\mathbb{Z}$ and the occurrence $x = (1, 0)$ of the cons multiset $\{1, 1\}$; its index $0$ is not $m.\mathrm{count}\, 1 = 1$, and `consEquiv` sends it to `some`.""",
    "hypothesis": r"""The dropped premise is essential: it is exactly the condition that makes the `if` in the definition of `consEquiv` take the `none` branch. The retained premise $x.1 = v$ only says which element $x$ is, not which of its $m.\mathrm{count}\, v + 1$ occurrences it is.""",
    "intuition": r"""An element of a multiset type is a pair of an element and an occurrence index. The equivalence with `Option m` peels off one distinguished occurrence of $v$, the last one. Knowing the element is $v$ does not tell you whether you hold the distinguished occurrence; only the index does.""",
    "textbook": r"""The statement is false. Take $\alpha = \mathbb{Z}$, $m = \{1\}$, $v = 1$, and $x = (1, 0) \in 1 :: \{1\}$. Its index is $0$, while $m.\mathrm{count}\, 1 = 1$. Since $x.1 = v$ but $x.2 \ne m.\mathrm{count}\, v$, `consEquiv` takes the `some` branch, so `consEquiv x` is not `none`.""",
    "translation": None,
    "conjecture": r"""Formulate a precise conjecture for investigation.
Let $\alpha$ be a type with decidable equality, $m$ a multiset on $\alpha$, $v \in \alpha$, and $x$ an element of the multiset $v :: m$. If the underlying element of $x$ is $v$, must the equivalence $v :: m \simeq \operatorname{Option} m$ send $x$ to `none`? Formulate the exact index condition under which it does.""",
    "extension": r"""Restoring $x.2 = m.\mathrm{count}\, v$ gives Mathlib's `Multiset.coe_consEquiv_of_eq_of_eq`. The companion lemma `coe_consEquiv_of_eq_of_lt` shows that a smaller index gives `some`; together they describe the full fibre of `consEquiv` over `none`, which consists of the single occurrence of $v$ at index $m.\mathrm{count}\, v$.""",
}

VIEWS["70625ac76fb156c72ec0b07b-0"] = {
    "reasoning": r"""`signVariations` maps `sign` over the list, discards zero signs, and counts the drops of the resulting list. A zero entry therefore contributes nothing. If $a = 0$, the left-hand side equals $signVariations (b :: as)$, while the right-hand side adds $1$ because $sign\, 0 = 0$ differs from $sign\, b \ne 0$. The deleted hypothesis $a \ne 0$ is exactly what rules this out.""",
    "method": r"""Take $a = 0$, $b = 1$ and $as = []$ in $\mathbb{Z}$: $signVariations [0,1] = signVariations [1] = 0$, but $signVariations [1] + 1 = 1$.""",
    "hypothesis": r"""The dropped premise $a \ne 0$ is essential for the recursion: the source proof treats $sign\, a$ as a nonzero sign comparable with $sign\, b$. When $a = 0$ the sign is discarded by `signVariations`, but the correction term still counts a change.""",
    "intuition": r"""The identity counts sign changes while scanning the list. A leading zero is invisible to the scan, so it should add no variation; the right-hand side nevertheless charges one because $sign\, 0$ differs from every nonzero sign. A nonzero $a$ makes the leading entry visible.""",
    "textbook": r"""The statement is false. In $\mathbb{Z}$ take $a = 0$, $b = 1$ and $as = []$. The list $[0,1]$ has sign sequence $[0,1]$, which after removing zeros is $[1]$, so $signVariations [0,1] = 0$. On the other hand $signVariations [1] = 0$ and $sign\, 0 \ne sign\, 1$, so the right-hand side is $0 + 1 = 1$. The two sides differ.""",
    "translation": None,
    "conjecture": r"""Formulate a precise conjecture for investigation.
Let $\alpha$ be a linearly ordered type with zero and let $a, b \in \alpha$ with $b \ne 0$. Must the sign-variation count of $a :: b :: as$ equal that of $b :: as$ plus one exactly when $sign\, a \ne sign\, b$? Determine for which $a$ the recursion holds without assuming $a \ne 0$.""",
    "extension": r"""Restoring $a \ne 0$ gives Mathlib's `List.signVariations_cons_cons_of_ne_zero`. The zero cases are covered by the neighbouring lemmas `signVariations_zero_cons` and `signVariations_cons_zero_cons`: a zero entry never changes the count, so the recursion must not charge for it either. A correct unconditional variant adds $1$ only when $a \ne 0$.""",
}

SOURCES = {
    "d1aea280eaabf987dbe1f39c-1": """Source: Mathlib/RingTheory/RingHom/PurelyInseparable.lean:50 RingHom.IsPurelyInseparable.comp
Pinned revision: 3b556f815b813d7d43e156c4ffc2c07abb413ce0 (installed 58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf)
Signature: lemma comp [Field F] [Field E] [Field K] {f : F →+* E} {g : E →+* K} (hf : f.IsPurelyInseparable) (hg : g.IsPurelyInseparable) : (g.comp f).IsPurelyInseparable
Dropped hypotheses: hg : g.IsPurelyInseparable
Key definitions consulted: RingHom.IsPurelyInseparable (RingTheory/RingHom/PurelyInseparable.lean:30),
  IsPurelyInseparable (FieldTheory/PurelyInseparable/Basic.lean:105), isPurelyInseparable_iff (:126),
  IsPurelyInseparable.inseparable (:120), IsPurelyInseparable.trans (FieldTheory/PurelyInseparable/Tower.lean),
  IsSeparable (FieldTheory/Separable.lean:552), IsSeparable.of_isIntegral (FieldTheory/Separable.lean:706),
  irrational_sqrt_two (NumberTheory/Real/Irrational.lean:138)
Counterexample: F = E = Q, K = R, f = id, g = algebraMap Q R; sqrt 2 is separable over Q but not in range.
""",
    "9470b3d29f262a904a0d9c1d-2": """Source: Mathlib/MeasureTheory/Integral/SetToL1/SimpleFunc.lean:197 L1.SimpleFunc.setToL1S_nonneg
Pinned revision: 3b556f815b813d7d43e156c4ffc2c07abb413ce0 (installed 58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf)
Signature: theorem setToL1S_nonneg (h_zero : forall s, MeasurableSet s -> mu s = 0 -> T s = 0)
  (h_add : FinMeasAdditive mu T)
  (hT_nonneg : forall s, MeasurableSet s -> mu s < infinity -> forall x, 0 <= x -> 0 <= T s x)
  {f : alpha ->1s[mu] G''} (hf : 0 <= f) : 0 <= setToL1S T f
Dropped hypotheses: hT_nonneg
Key definitions consulted: setToL1S (:64), setToL1S_indicatorConst (:168), setToL1S_const (:180),
  FinMeasAdditive (MeasureTheory/Integral/FinMeasAdditive.lean:56), Lp.simpleFunc.coeFn_nonneg
  (MeasureTheory/Function/SimpleFuncDenseLp.lean:748), indicatorConstLp_coeFn
  (MeasureTheory/Function/LpSpace/Indicator.lean:127), Measure.dirac_apply_of_mem (Measure/Dirac/Def.lean:68)
Counterexample: alpha = Unit, mu = dirac (), G' = G'' = R, T s = -(indicator s) . id; f = 1 on univ.
""",
    "4c5d19e5cff2b0c1c59f3a9a-0": """Source: Mathlib/RingTheory/Ideal/Lattice.lean:45 Ideal.eq_top_of_unit_mem
Pinned revision: 3b556f815b813d7d43e156c4ffc2c07abb413ce0 (installed 58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf)
Signature: theorem eq_top_of_unit_mem (x y : alpha) (hx : x in I) (h : y * x = 1) : I = top
Dropped hypotheses: hx : x in I
Key definitions consulted: Ideal.eq_top_iff_one (RingTheory/Ideal/Lattice.lean), Ideal.ne_top_iff_one,
  Ideal.mul_mem_left, Ideal.zero_mem
Counterexample: I = bottom in ULift Z, x = y = 1; y*x = 1 but bottom != top.
""",
    "4582d7024460fea4c9569be9-1": """Source: Mathlib/Data/Multiset/Fintype.lean:298 Multiset.coe_consEquiv_of_eq_of_eq
Pinned revision: 3b556f815b813d7d43e156c4ffc2c07abb413ce0 (installed 58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf)
Signature: lemma coe_consEquiv_of_eq_of_eq {v : alpha} (x : v :: m) (hx : (x : alpha) = v)
  (hx2 : x.2 = m.count v) : consEquiv x = none
Dropped hypotheses: hx2 : x.2 = m.count v
Key definitions consulted: Multiset.ToType (Data/Multiset/Fintype.lean:48), Multiset.consEquiv (:252),
  Multiset.count_cons_self, Multiset.coe_consEquiv_of_eq_of_lt (:303)
Counterexample: m = {1}, v = 1, x = (1, 0) in 1 :: {1}; x.1 = v but index 0 != count 1 = 1.
""",
    "70625ac76fb156c72ec0b07b-0": """Source: Mathlib/Data/List/SignVariations.lean:79 List.signVariations_cons_cons_of_ne_zero
Pinned revision: 3b556f815b813d7d43e156c4ffc2c07abb413ce0 (installed 58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf)
Signature: lemma signVariations_cons_cons_of_ne_zero {a b : alpha} (as : List alpha) (ha : a != 0)
  (hb : b != 0) : signVariations (a :: b :: as) = signVariations (b :: as) + (if sign a = sign b then 0 else 1)
Dropped hypotheses: ha : a != 0
Key definitions consulted: List.signVariations (Data/List/SignVariations.lean:48), signVariations_zero_cons (:66),
  signVariations_cons_zero_cons (:78), SignType.sign (Basic/Sign/Defs.lean:267), sign_apply
Counterexample: a = 0, b = 1, as = []; signVariations [0,1] = 0 but signVariations [1] + 1 = 1.
""",
}


def main() -> None:
    for row in rows:
        rid = row["id"]
        target = row["lean"]["target"]
        code = (ATT / f"{rid}.lean").read_text()
        views = dict(VIEWS[rid])
        views["translation"] = "Lean 4 proposition:\n" + target
        rec = {
            "id": rid,
            "verdict": "BROKEN",
            "target": target,
            "code": code,
            "views": views,
        }
        (BASE / f"{rid}.json").write_text(json.dumps(rec, ensure_ascii=False) + "\n")
        (SRC / f"{rid}.txt").write_text(SOURCES[rid])
    print("wrote 5 records and 5 source notes")


if __name__ == "__main__":
    main()
