# Elenchus research collection • 19 December 2026

Use catalog.sqlite for exploration. Every research record is quarantined from training and blind evaluation. The original Mathlib mutation inventory remains separate in ../data. Neither source labels nor a successful import of a module imply a proof has passed local verification.

## Where to start

- breakthroughs contains five longer paper summaries and four shorter affirmative results. Years refer to preprints. Follow-up directions and suggested comparisons are research notes. Confirm each detail against the cited version before training. A subsequent proof of Kahn–Kalai is linked separately.
- history includes historical disproofs and the failed induction for a connected domination bound. Euler.lean checks two fourth-power witnesses and one fifth-power witness. Refute.lean uses the first witness of each type to refute the corresponding universal exclusion. The larger fourth-power tuple comes from [Rowland's account of Elkies](https://ericrowland.github.io/papers/Elliptic_curves_and_integral_solutions_to_A%5E4%2BB%5E4%2BC%5E4%3DD%5E4.pdf). The other tuples are in the pinned EulerSumOfPowers module. Eight review rows follow angles 1, 2, 3 and 5. Angle 3 discusses positivity. No genuine error-repair pair arose. Keep both exponents together.
- frontier pairs four open-tagged questions with partial results and explains the logical gap. Join module stems to FormalConjectures/Wikipedia/<stem>.lean. Recheck time-sensitive claims before use.
- proofs contains the original compressed Riemann project snapshot with bundled rights notices. Its manifest documents the source. No local verification of this large project was attempted.
- index contains the compressed full text of 2,324 Lean source modules, a lexical index of 6,117 tagged declarations, Erdős metadata, citations and bibliographic records. The archive includes unfinished proofs and auxiliary declarations. A tag can apply to a negation, variant or special case. The tag count is neither exhaustive nor a count of distinct research problems.
- families is a navigation aid grouping by module. The 649 mixed-status modules may discuss unrelated variants. The 288 modules containing a solved tag and a recent citation require manual attribution. A paper's posting date and metadata edit dates cannot establish resolution dates. Module-level grouping is insufficient for leakage control. Periodic tiling appears in two collections and must be grouped across both.

## Queries

Use SQLite with catalog.sqlite. For example, to inspect problem 1 and its related declarations run

```sql
SELECT number,status,name,category,claim.url,proof_links
FROM problem JOIN claim ON problem.module=claim.path WHERE number='1';
SELECT path, lean_source FROM module WHERE path LIKE '%EulerSumOfPowers.lean';
SELECT DISTINCT title,posted,paper.url FROM paper JOIN citation USING(id)
JOIN claim USING(path) WHERE category='solved' AND posted>='2020' ORDER BY posted DESC;
```

## Reproduce from the repository root

Python 3 with PyYAML is needed for the first import. The two upstream repositories use Apache 2.0. See index/LICENSE.*, index/AUTHORS and the per-module headers. Metadata is transformed and linked. Paper metadata comes from the arXiv API. Article full texts are linked rather than redistributed.

```bash
tmp=$(mktemp -d)
curl -fsSL https://codeload.github.com/google-deepmind/formal-conjectures/tar.gz/c22ff4f30473e4e396a5c7acafea00fee4ae8fac | tar xz -C "$tmp"
curl -fsSL https://codeload.github.com/teorth/erdosproblems/tar.gz/791faabe620c9ef294e31eca0102e7dc3cbbac15 | tar xz -C "$tmp"
python3 scripts/research.py "$tmp"
# Optional network refresh. arXiv revisions may have changed.
python3 scripts/papers.py
# Offline from the included snapshot
python3 scripts/link_research.py
python3 scripts/cube.py
python3 scripts/history_views.py
python3 scripts/check_research.py
python3 scripts/catalog.py
(cd research/history && lean +v4.37.1 -o "$tmp/Euler.olean" Euler.lean && LEAN_PATH="$tmp" lean +v4.37.1 Refute.lean)
```

The upstream Formal Conjectures project pins Lean 4.34.1. Only the independent historical examples above use 4.37.1. Before production, resolve imports and aliases, verify the exact proposition and proof closure in the right environment, check rights, cluster across sources, assign a single split per family and independently review explanations. Never feed source comments, proofs or solved tags to a blind solver.

The corrections directory contains five historical proof failures. Group the Lamé and Wiles studies under fermat_last_theorem in any future split. These historical narratives are separate from Lean compiler recovery examples.
Research archives and source inventory are in research/sources_v1. See its README before use.
