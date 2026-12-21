import json, sys
from pathlib import Path
root = Path('/home/naren/.t3/projects/elenchus')
shard = root/'research/savant_bulk01/s21part4'
rows = {json.loads(l)['id']: json.loads(l) for l in (shard/'manifest.jsonl').open()}
ex = json.load(open('/tmp/opencode/explicit_targets.json'))

def code(name):
    return (shard/'solver/tmp'/name).read_text()

def translation(t):
    return 'Lean 4 proposition: ' + t

CONJ = 'Formulate a precise conjecture for investigation.\n'

views = {}

views['3efe258f943263a5f73ac4fc-0'] = {
'reasoning': r"""The deleted hypothesis is `ha₁ : a₁.coeff 0 ≠ 0`. By `solution_spec`, the value $solution p a₁ a₂$ is a root of $x^{p-1} = a₂.coeff 0 / a₁.coeff 0$. Taking $a₁ = 0$ makes the right-hand side $0$, so the chosen root satisfies $x^{p-1} = 0$. Since $p$ is prime, $p-1 > 0$, and $k$ is a field, this forces $x = 0$. The retained hypothesis is satisfied by $a₂ = 1$ because $(1 : 𝕎 k).coeff 0 = 1$. Hence the conclusion $solution p 0 1 ≠ 0$ fails while the deleted premise $0.coeff 0 ≠ 0$ also fails.""",
'method': r"""Use `solution_spec` at $p = 2$, $a₁ = 0$, $a₂ = 1$ over an algebraically closed field. The specification gives $solution^1 = 1/0 = 0$, so the solution is $0$. The same computation supplies the joint witness: the retained hypothesis $a₂.coeff 0 ≠ 0$, the false conclusion $solution = 0$, and the false deleted premise $a₁.coeff 0 = 0$.""",
'hypothesis': r"""`ha₁` is exactly the nonvanishing of the denominator in the defining equation of `solution`. Without it the equation degenerates to $x^{p-1} = 0$, whose only root in a field is $0$ when $p-1 > 0$. The retained hypothesis on $a₂$ controls the numerator only, so it cannot restore a nonzero root.""",
'intuition': r"""The solution is a chosen root of $x^{p-1} = a₂.coeff 0 / a₁.coeff 0$. If the denominator is zero, the equation is $x^{p-1} = 0$, and a positive power of $x$ can vanish only when $x = 0$ in a field. The numerator being nonzero is irrelevant.""",
'textbook': r"""Work over an algebraically closed field $k$ and let $p$ be prime. The Witt vector $a₂ = 1$ has $a₂.coeff 0 = 1$. Put $a₁ = 0$. Then $a₁.coeff 0 = 0$, so the deleted hypothesis fails. The defining relation of the recursion base solution reads
$$x^{p-1} = \frac{a₂.coeff 0}{a₁.coeff 0} = \frac{1}{0} = 0.$$
Because $p$ is prime, $p-1 \ge 1$. In the field $k$, $x^{p-1} = 0$ implies $x = 0$. Therefore $solution p a₁ a₂ = 0$, contradicting the conclusion $solution p a₁ a₂ \ne 0$. This disproves the statement obtained by deleting $ha₁$.""",
'translation': translation(ex['3efe258f943263a5f73ac4fc-0']),
'conjecture': CONJ + r"""For a prime $p$, an algebraically closed field $k$, and Witt vectors $a₁, a₂$ over $k$, must $a₂.coeff 0 \ne 0$ alone force the chosen root $solution p a₁ a₂$ to be nonzero?""",
'extension': r"""Restoring `ha₁` recovers Mathlib's `solution_ne_zero`. The companion identity `solution_spec'` also assumes `ha₁`; in the degenerate case its conclusion reads $x^p \cdot 0 = x \cdot a₂.coeff 0$, which is consistent with $x = 0$ for every $a₂$. This shows the two theorems share the same denominator obstruction.""",
}

views['5176e86c3ffa5ef3186d4263-1'] = {
'reasoning': r"""The deleted hypothesis `hf` is used in the original proof only to show that the sets $\{x \mid 0 \le f x\}$ and $\{x \mid f x \le 0\}$ are measurable. Integrability of $f$ on $s$ already yields an a.e. strongly measurable representative $\tilde f = \operatorname{mk} f$. Passing to the restricted measure $\mu.restrict s$, every integral over a subset of $s$ is unchanged when $f$ is replaced by $\tilde f$. The equality hypothesis applied to $t \cap s$ transfers to $\tilde f$ because $hs$ makes $t \cap s$ $m$-measurable. The original theorem then applies to $\tilde f$, and the final eNorm lintegrals are transferred back by a.e. equality.""",
'method': r"""Work with $\mu' = \mu.restrict s$. Use `hfi.aestronglyMeasurable` to get $\tilde f = \operatorname{mk} f$, `Integrable.congr` for integrability of $\tilde f$, `Measure.restrict_restrict` to rewrite integrals over $t$ as integrals over $t \cap s$, and `integral_congr_ae` for the equality hypothesis. Apply `lintegral_eNorm_le_of_forall_fin_meas_integral_eq` with $\tilde f$ and finish with `lintegral_congr_ae`.""",
'hypothesis': r"""Strong measurability of $f$ is stronger than necessary. Only a.e. strong measurability is consumed, and that follows from `IntegrableOn f s μ`. The retained hypotheses carry the real content: `hg` and `hgi` for the comparison function, `hgf` for equality of integrals, `hs` to make $t \cap s$ measurable, and `hμs` to keep every relevant measure finite.""",
'intuition': r"""Integrals cannot see a null set, so a nonmeasurable representative may be replaced by its measurable version. The inequality only sees $f$ through integrals over subsets of $s$, which is precisely the information supplied by integrability and `hgf`.""",
'textbook': r"""Let $\mu' = \mu.restrict s$ and let $\tilde f$ be a strongly measurable representative of $f$ modulo $\mu'$. Such a representative exists because $f$ is integrable on $s$. For every $m$-measurable $t$, the identity
$$\int_t g \, d\mu' = \int_{t \cap s} g \, d\mu = \int_{t \cap s} f \, d\mu = \int_{t \cap s} \tilde f \, d\mu = \int_t \tilde f \, d\mu'$$
uses `hgf` on the $m$-measurable set $t \cap s$ and the a.e. equality $f = \tilde f$ on $s$. The original eNorm inequality applies to $\tilde f$ and $g$ under $\mu'$. Finally $\int^-_s \|\tilde f\|_e \, d\mu' = \int^-_s \|f\|_e \, d\mu'$ and similarly for the ambient $\mu$, so the desired inequality follows.""",
'translation': translation(ex['5176e86c3ffa5ef3186d4263-1']),
'conjecture': CONJ + r"""For a measure space $(\alpha,m_0,\mu)$, a sub-$\sigma$-algebra $m \le m_0$, an $m$-measurable set $s$ of finite measure, and functions $f,g : \alpha \to \mathbb{R}$ integrable on $s$, suppose $g$ is $m$-strongly measurable and $\int_t g = \int_t f$ for every finite-measure $m$-measurable $t$. Must $\int^-_s \|g\|_e \le \int^-_s \|f\|_e$ hold without separately assuming $f$ strongly measurable?""",
'extension': r"""Restoring `hf` gives the original Mathlib theorem. More generally the same argument replaces `StronglyMeasurable f` by `AEStronglyMeasurable f μ` whenever $s$ is measurable, so the strong-measurability hypothesis is not the essential one.""",
}

views['055d978eeabf6a8d26784661-0'] = {
'reasoning': r"""The deleted hypothesis says every $f_n$ is a.e. measurable. The lintegral of an arbitrary nonnegative function is the supremum of the lintegrals of its measurable minorants, so each $f_n$ can be replaced from below by a measurable $g_n$ with the same lintegral. Taking a monotone measurable envelope $g'_n$ preserves the lintegrals and is still below $f_n$ a.e. The measurable auxiliary statement applied to $g'_n$ gives $g'_n \to F$ a.e. Since $f_n$ is squeezed between $g'_n$ and $F$, it converges to $F$ as well. This is exactly the proof of the existing lemma `tendsto_of_lintegral_tendsto_of_monotone`.""",
'method': r"""Apply `tendsto_of_lintegral_tendsto_of_monotone`. It chooses measurable minorants via `exists_measurable_le_lintegral_eq`, builds the monotone envelope $g'_n$, and invokes the auxiliary version with measurability of $g'_n$ and `hF_meas`.""",
'hypothesis': r"""A.e. measurability of each $f_n$ is redundant because the lintegral is an inner integral and ignores nonmeasurable parts. Measurability of $F$ is retained and is needed to identify the limit. Monotonicity and the bound $f_n \le F$ are used to sandwich $f_n$ between the measurable envelope and $F$.""",
'intuition': r"""Replace each $f_n$ from below by a measurable function of the same area; monotonicity lets these minorants be chosen increasing. The measurable envelope already converges to $F$, and $f_n$ lies between the envelope and $F$.""",
'textbook': r"""For each $n$ choose a measurable $g_n \le f_n$ with $\int^- g_n = \int^- f_n$ and define $g'_n = \max(g_0,\dots,g_n)$. Then $g'_n$ is measurable, increasing, and $g'_n \le f_n$ a.e. by monotonicity of $f_n$. The lintegrals agree: $\int^- g'_n = \int^- f_n$. Hence $\int^- g'_n \to \int^- F$, and the measurable case gives $g'_n \to F$ a.e. Finally $g'_n \le f_n \le F$ a.e., so the squeeze theorem gives $f_n \to F$ a.e. No measurability of $f_n$ is used.""",
'translation': translation(ex['055d978eeabf6a8d26784661-0']),
'conjecture': CONJ + r"""For a measure space $(\alpha,\mu)$ and nonnegative functions $f_i,F$, if $\int^- f_i \to \int^- F$, $f_i$ is a.e. monotone, $f_i \le F$ a.e., $F$ is a.e. measurable and $\int^- F < \infty$, must $f_i \to F$ a.e. even when the $f_i$ are not assumed a.e. measurable?""",
'extension': r"""The auxiliary lemma `tendsto_of_lintegral_tendsto_of_monotone_aux` carries the extra measurability hypothesis. The stronger public lemma `tendsto_of_lintegral_tendsto_of_monotone` already proves the target, so this deletion does not change truth.""",
}

views['cbaa6ff6a501b6ff0ce3f240-1'] = {
'reasoning': r"""The deleted hypothesis is a uniform constant bound $\|F_n\| \le C$ eventually, which supplies uniform integrability. On a finite measure space pointwise convergence alone does not prevent mass from escaping to a moving set. Take $\alpha = \mathbb{N}$ with the probability measure $\mu = \sum_n 2^{-(n+1)}\delta_n$. Let $F_n$ be concentrated on $\{n\}$ with value $2^{n+1}$, and let $f = 0$. Each $F_n$ is strongly measurable, and for fixed $k$ one has $F_n(k) = 0$ for every $n \ne k$, so $F_n \to 0$ pointwise. But $\int F_n \, d\mu = 2^{-(n+1)}2^{n+1} = 1$ for all $n$, while $\int f = 0$. Thus the integrals do not converge to the integral of the limit. The same witness has no constant bound, since $\|F_n(n)\| = 2^{n+1}$ on an atom of positive measure. The formal record is at universe $0$ with $G = \mathbb{R}$.""",
'method': r"""Use an infinite weighted sum of Dirac masses and a sequence concentrated on successive atoms. Integrals are computed with `integral_sum_dirac`; pointwise convergence follows from eventual vanishing at each fixed atom; failure of a constant bound follows because an a.e. bound at atom $n$ forces $C \ge 2^{n+1}$ for every sufficiently large $n$. Formalized with $\alpha = \mathbb{N}$ and $G = \mathbb{R}$.""",
'hypothesis': r"""The deleted bound is what makes the theorem true: a single constant majorant gives uniform integrability. Finiteness of $\mu$ only bounds the total mass; a set of tiny measure can still carry a huge value. The counterexample exploits exactly that escape, while the retained measurability and pointwise-convergence hypotheses hold.""",
'intuition': r"""A unit of mass can run to the $n$-th atom while the value at any fixed atom eventually becomes zero. The integrals stay at one, but the pointwise limit is zero.""",
'textbook': r"""Let $\mu = \sum_{n \ge 0} 2^{-(n+1)}\delta_n$ on $\mathbb{N}$, a probability measure. Define $F_n(k) = 2^{n+1}$ if $k = n$ and $0$ otherwise, and $f = 0$. For fixed $k$, $F_n(k) = 0$ for all $n \ne k$, hence $F_n(k) \to 0$. Also
$$\int F_n \, d\mu = 2^{-(n+1)} \cdot 2^{n+1} = 1, \qquad \int f \, d\mu = 0,$$
so the integrals do not converge to the integral of $f$. There is no constant $C$ with $\|F_n\| \le C$ eventually a.e., because on the atom $\{n\}$, which has positive measure, $\|F_n(n)\| = 2^{n+1}$.""",
'translation': translation(ex['cbaa6ff6a501b6ff0ce3f240-1']),
'conjecture': CONJ + r"""On a finite measure space, if $F_n \to f$ a.e. and every $F_n$ is a.e. strongly measurable, must $\int F_n \to \int f$ hold without assuming a uniform constant bound on $\|F_n\|$?""",
'extension': r"""Restoring the constant bound gives Mathlib's `tendsto_integral_filter_of_norm_le_const`. Without it, uniform integrability has to be assumed separately, for instance through a dominating integrable function.""",
}

views['54c527deaaf05f69c06c2969-6'] = {
'reasoning': r"""The deleted hypothesis `h₁` is the only link between the product measure $\mu\nu$ and the factor measures $\mu,\nu$. Without it the generation and finite-spanning hypotheses constrain only the $\sigma$-algebras. Take $\alpha = \beta = \operatorname{ULift}\operatorname{Unit}$ with the discrete $\sigma$-algebra, $\mu = \nu = \delta_{()}$, $\mu\nu = 0$, and $C = D$ the set of all measurable sets. Then $\operatorname{generateFrom} C$ and $\operatorname{generateFrom} D$ are the ambient $\sigma$-algebras, $C$ and $D$ are $\pi$-systems, and the spanning-set conditions hold. But $\mu \times \nu = \delta_{((),())} \ne 0 = \mu\nu$, and $h₁$ fails on $\operatorname{univ} \times \operatorname{univ}$ because $0 \ne 1 \cdot 1$.""",
'method': r"""Instantiate the mutated statement with discrete copies of `ULift Unit`, Dirac measures for $\mu$ and $\nu$, the zero measure for $\mu\nu$, and all measurable sets for $C$ and $D$. Use `MeasurableSpace.generateFrom_measurableSet`, `MeasurableSpace.isPiSystem_measurableSet`, `Measure.toFiniteSpanningSetsIn`, and `Measure.dirac_prod_dirac`.""",
'hypothesis': r"""`h₁` forces $\mu\nu$ to agree with $\mu \times \nu$ on a generating $\pi$-system of rectangles, which is exactly what extends the equality to the product $\sigma$-algebra. After deleting it, $\mu\nu$ occurs only in the conclusion; none of the other hypotheses mention it.""",
'intuition': r"""The conclusion identifies two measures, but after the deletion $\mu\nu$ is not assumed to agree with anything. A generating family cannot determine a measure that was never tied to it.""",
'textbook': r"""Let $\alpha$ and $\beta$ be one-point measurable spaces and let $\mu = \nu$ be the Dirac mass at the only point. Let $\mu\nu$ be the zero measure. With $C = D = \{\text{all measurable sets}\}$, the hypotheses on generation, $\pi$-systems and finite spanning sets are automatic. The conclusion would say $\delta_{((),())} = 0$, which is false. Moreover $h₁$ fails: on the unique rectangle one has $\mu\nu(\operatorname{univ} \times \operatorname{univ}) = 0$ while $\mu(\operatorname{univ})\nu(\operatorname{univ}) = 1$.""",
'translation': translation(ex['54c527deaaf05f69c06c2969-6']),
'conjecture': CONJ + r"""Let $C$ and $D$ generate the $\sigma$-algebras of $\alpha$ and $\beta$, be $\pi$-systems, and admit finite spanning sets for $\mu$ and $\nu$. If a measure $\mu\nu$ on $\alpha \times \beta$ is not assumed to satisfy $\mu\nu(s \times t) = \mu s \cdot \nu t$ on $C \times D$, must $\mu\nu$ equal the product measure $\mu \times \nu$?""",
'extension': r"""Restoring `h₁` gives `prod_eq_generateFrom`; the derived theorem `prod_eq` applies it to all measurable rectangles. The counterexample shows the rectangle identity is indispensable, not merely convenient.""",
}

codes = {
 '3efe258f943263a5f73ac4fc-0':'final_3efe.lean',
 '5176e86c3ffa5ef3186d4263-1':'final_5176.lean',
 '055d978eeabf6a8d26784661-0':'final_055d.lean',
 'cbaa6ff6a501b6ff0ce3f240-1':'final_cbaa.lean',
 '54c527deaaf05f69c06c2969-6':'final_54c5.lean',
}
verdicts = {
 '3efe258f943263a5f73ac4fc-0':'BROKEN',
 '5176e86c3ffa5ef3186d4263-1':'PROVEN',
 '055d978eeabf6a8d26784661-0':'PROVEN',
 'cbaa6ff6a501b6ff0ce3f240-1':'BROKEN',
 '54c527deaaf05f69c06c2969-6':'BROKEN',
}
for i,row in rows.items():
    rec = {'id':i, 'verdict':verdicts[i], 'target':row['lean']['target'],
           'explicit_target':ex[i], 'code':code(codes[i]), 'views':views[i]}
    (shard/'solver/drafts'/f'{i}.json').write_text(json.dumps(rec,ensure_ascii=False,indent=1))
print('written', len(rows))
