#!/usr/bin/env python3
"""Build the four remaining records for s25part8 (2 unsolved, 3/4/5 solved)."""
import json
from pathlib import Path

work = Path(__file__).resolve().parent
shard = work.parents[1]
rows = {json.loads(l)['id']: json.loads(l) for l in (shard / 'manifest.jsonl').read_text().splitlines()}

UNSOLVED_2 = {
    "id": "3edbbe101baa5e6b1604fff6-1",
    "verdict": "UNSOLVED",
    "target": rows["3edbbe101baa5e6b1604fff6-1"]["lean"]["target"],
    "reason": "Budget expired after a genuine attempt. The deletion appears false: for R = \u2124, A = \u2124[X] and s = {X}, adjoin \u2124 {X} = \u2124[X] is not finitely generated as a \u2124-module, since a finite generating set would give a degree bound contradicted by X^N. A partial Lean development proved that the powers are linearly independent in the ULift model, but the universe-generic counterexample at independent Type u_1 / Type u_2 and the final degree argument did not compile within the per-item budget.",
}

views_6ead = {
    "reasoning": "The dropped hypothesis says that the \u03c3 columns of the Jacobian matrix are linearly independent. The retained hypothesis says that they span $S^\\sigma$. Since $P.jacobiMatrix$ is a square $\\sigma \\times \\sigma$ matrix, spanning already makes the associated endomorphism of $S^\\sigma$ surjective, and a surjective endomorphism of a finitely generated module over a commutative ring is injective: $S$ is commutative, $\\sigma$ is finite, and commutative rings satisfy the Orzech property. Hence the endomorphism is bijective, which is equivalent to $P.jacobian$ being a unit. Linear independence is therefore redundant once the span is everything.",
    "method": "Rewrite $\\mathrm{IsUnit}\\,P.jacobian$ as bijectivity of the differential endomorphism $P.aevalDifferential$ of $S^\\sigma$ using Mathlib's `isUnit_jacobian_iff_aevalDifferential_bijective`. Its matrix is the image under $\\mathrm{aeval}\\,P.val$ of $P.jacobiMatrix$, so the span hypothesis says exactly that the range of $P.aevalDifferential$ is everything. Then apply the Orzech property of the commutative ring $S$ to upgrade surjectivity of this endomorphism of the finite module $S^\\sigma$ to bijectivity.",
    "hypothesis": "In the original proof $hli$ is used to show that the family of columns is a basis, giving bijectivity directly from linear independence plus spanning. With $hli$ deleted, the spanning hypothesis alone still makes the endomorphism surjective; the extra input needed for injectivity is supplied instead by the Orzech property for commutative rings, which applies because $S$ is commutative and $\\sigma$ is finite. Thus the deleted hypothesis is not needed for the conclusion.",
    "intuition": "A square matrix over a commutative ring whose columns span the whole module cannot lose information. Surjectivity of an endomorphism of a finitely generated module over a commutative ring already forces injectivity by the Orzech property, so spanning plus finiteness is enough to be invertible and separate linear independence is redundant.",
    "textbook": "The statement is true. Let $A$ be the matrix of the $S$-linear endomorphism $\\varphi = P.aevalDifferential$ of $S^\\sigma$; its entries are $\\mathrm{aeval}\\,P.val(\\partial P.relation_j/\\partial P.var_i)$. The hypothesis says the columns of $A$ span $S^\\sigma$, that is, $\\varphi$ is surjective. Since $\\sigma$ is finite, $S^\\sigma$ is a finitely generated $S$-module, and $S$ is commutative, so by Orzech's theorem every surjective endomorphism of a finitely generated $S$-module is injective. Thus $\\varphi$ is bijective, and a bijective endomorphism has unit determinant, which is exactly $\\mathrm{IsUnit}\\,P.jacobian$.",
    "conjecture": "Formulate a precise conjecture for investigation.\nLet $P$ be a pre-submersive presentation of a commutative $S$-algebra over a commutative ring $R$, with finite variable set $\\sigma$. If the differentials $\\partial P.relation_j/\\partial P.var_i$ span $S^\\sigma$ as an $S$-module, must the Jacobian determinant of $P$ be a unit of $S$?",
    "extension": "Restoring $hli$ gives the original Mathlib lemma. The argument shows the sharper statement that spanning alone suffices, and the same Orzech-property upgrade applies to any square matrix over a commutative ring whose columns span the whole module.",
}

views_271e = {
    "_explicit_target": rows["271e7191567345cf87048cb9-1"]["lean"]["target"].replace(
        "(Polynomial.aeval QuadraticAlgebra.omega)",
        "(Polynomial.aeval (QuadraticAlgebra.omega : QuadraticAlgebra R a b))"),
    "reasoning": "The element $\\omega$ of $QuadraticAlgebra\\,R\\,a\\,b$ satisfies $\\omega^2 = a + b\\omega$. Hence $q = X^2 - bX - a$ is a nonzero polynomial of degree $2$ with $\\mathrm{aeval}\\,\\omega\\,q = 0$. The deleted hypothesis $q.natDegree \\le 1$ is exactly what rules out this quadratic relation, so without it the evaluation map has a nontrivial kernel.",
    "method": "Choose $R = \\mathrm{ULift}\\,\\mathbb{Z}$, $a = b = 1$ and $q = X^2 - X - 1$. Then $q$ has degree $2$ and leading coefficient $1$, so it is nonzero, while $\\omega^2 = 1 + \\omega$ gives $\\mathrm{aeval}\\,\\omega\\,q = 0$.",
    "hypothesis": "The hypothesis $q.natDegree \\le 1$ is used in the original proof to write $q = rX + s$ and compare the two coordinates, concluding $r = s = 0$. Without it, the minimal polynomial $X^2 - bX - a$ of degree $2$ is a nonzero element of the kernel of evaluation at $\\omega$.",
    "intuition": "$\\omega$ is a root of the quadratic $X^2 - bX - a$ by construction of the quadratic algebra. A vanishing evaluation can only force $q = 0$ when $q$ is too small to be a multiple of that minimal polynomial, that is, when its degree is at most one.",
    "textbook": "The statement is false. In $QuadraticAlgebra\\,R\\,a\\,b$ the distinguished element $\\omega$ satisfies $\\omega^2 = a + b\\omega$. Thus $q = X^2 - bX - a$ is nonzero (its $X^2$ coefficient is $1$) and has degree $2$, but $\\mathrm{aeval}\\,\\omega\\,q = \\omega^2 - b\\omega - a = 0$. For instance over $R = \\mathbb{Z}$ with $a = b = 1$ the polynomial $X^2 - X - 1$ is a nonzero quadratic in the kernel of evaluation at $\\omega$, so the conclusion $q = 0$ fails. The bound $q.natDegree \\le 1$ is therefore essential.",
    "conjecture": "Formulate a precise conjecture for investigation.\nFor every commutative ring $R$, elements $a, b \\in R$ and every polynomial $q \\in R[X]$, does $\\mathrm{aeval}\\,\\omega\\,q = 0$ in the quadratic algebra $QuadraticAlgebra\\,R\\,a\\,b$ force $q = 0$?",
    "extension": "Restoring $q.natDegree \\le 1$ gives the Mathlib theorem `eq_zero_of_aeval_omega_eq_zero`. The bound is sharp: $X^2 - bX - a$ is monic, so by division every class has a representative of degree at most one, and the counterexample shows the kernel is exactly the principal ideal it generates.",
}

views_4641 = {
    "reasoning": "With $n = 1$ the product over $Finset.range\\,1$ has the single factor $m - 0 = m$. Taking $m = -1$ gives the negative value $-1$, while $-1 \\notin Ico\\,0\\,1$. So both the claimed positivity and the dropped hypothesis $Even\\,1$ fail. The parity assumption is what makes the product nonnegative: the Mathlib proof pairs the factors of an even-length product and multiplies the resulting nonnegative pairs.",
    "method": "Instantiate $n = 1$ and $m = -1$. The interval $Ico\\,0\\,1$ is $\\{x : 0 \\le x \\wedge x < 1\\}$, which does not contain $-1$, and the product is $\\prod_{k \\in \\{0\\}} (-1 - k) = -1 < 0$.",
    "hypothesis": "The hypothesis $Even\\,n$ is used to show $0 \\le \\prod_{k<n}(m-k)$: the factors can be paired so that each pair is a product of two numbers on the same side of $0$ relative to $m$. For odd $n$ one factor is left unpaired, namely $m - (n-1)/2$, and it is negative exactly when $m < (n-1)/2$. With $n = 1$ and $m = -1$ that unpaired factor is $m$ itself.",
    "intuition": "An odd number of consecutive integers multiplied together can be negative, and the interval condition only says that $m$ lies outside $[0, n)$, which is satisfied by every negative $m$. For $n = 1$ the product is just $m$, so any negative $m$ below the interval breaks the inequality. Even length is what allows the factors to cancel in sign pairs.",
    "textbook": "The statement is false without the parity hypothesis. Take $n = 1$ and $m = -1$. Since $Ico\\,0\\,1 = \\{x \\in \\mathbb{Z} : 0 \\le x < 1\\} = \\{0\\}$, we have $-1 \\notin Ico\\,0\\,1$. But $\\prod_{k \\in Finset.range\\,1}(-1-k) = -1 - 0 = -1$, which is not positive. The original theorem requires $Even\\,n$: for even $n$ the product is a product of $n/2$ paired factors and is nonnegative, and the strict inequality follows once no factor vanishes, which is exactly what $m \\notin Ico\\,0\\,n$ excludes.",
    "conjecture": "Formulate a precise conjecture for investigation.\nFor every integer $m$ and every natural number $n$ with $m \\notin Ico\\,0\\,n$, is the product $\\prod_{k<n}(m-k)$ positive?",
    "extension": "Restoring $Even\\,n$ gives the original Mathlib theorem `int_prod_range_pos`, whose proof reduces to nonnegativity from `int_prod_range_nonneg`. The example shows the parity assumption cannot be dropped: the unpaired middle factor of an odd-length product carries the sign of $m - (n-1)/2$.",
}

records = [UNSOLVED_2]
for iid, code_name, views in [
    ("6ead11ebbcb5efadbd9ced16-0", "6ead.lean", views_6ead),
    ("271e7191567345cf87048cb9-1", "271e.lean", views_271e),
    ("4641c7f43f9d74da3229b75e-0", "4641.lean", views_4641),
]:
    row = rows[iid]
    views = dict(views)
    views["translation"] = "Lean 4 proposition: " + (
        views.get("_explicit_target") or row["lean"]["target"])
    rec = {"id": iid, "verdict": "PROVEN" if iid.startswith("6ead") else "BROKEN",
           "target": row["lean"]["target"]}
    if "_explicit_target" in views:
        rec["explicit_target"] = views.pop("_explicit_target")
    rec["code"] = (work / code_name).read_text()
    rec["views"] = views
    records.append(rec)

for rec in records:
    out = work / (rec["id"] + ".record.json")
    out.write_text(json.dumps(rec, ensure_ascii=False) + "\n")
    print(out)
