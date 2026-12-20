"""Apply reviewed exclusions to a copy, keeping the review inputs frozen."""
import json, hashlib
from pathlib import Path
src=Path('dataset/release4')
out=Path('dataset/release4_checked')
out.mkdir(exist_ok=True)
assert hashlib.sha256((src/'train.jsonl').read_bytes()).hexdigest()=='0bd14b40c80f285e5912730ff875faa418e83a18c0e95978a8f4ddadfc93b7c7'
def read(p):return map(json.loads,p.open())
def write(f,xs):(out/f).write_text(''.join(json.dumps(x,ensure_ascii=False)+'\n' for x in xs))
drops={('lattices086',8),('orders045',8),('poly_mul_add_missing_factor_nat',8)}
fixes={('lattices038',10):r'Among bounded lattices, neither complementedness nor distributivity implies the other. In the diamond $M_3$, distinct atoms complement each other, but distributing meet over the join of the other two atoms gives zero instead of the first atom. Conversely, min and max distribute over each other on the chain $0<a<1$. A complement of $a$ would have to be both $0$ to give meet $0$ and $1$ to give join $1$.'}
fixes[('lattices065',8)]=r'Use the lattice order, where $m$ gives greatest lower bounds and $j$ gives least upper bounds. Put $A=m(x,y)$ and $B=m(x,j(y,z))$. Since $A\le x$ and $A\le y\le j(y,z)$, the element $A$ is a lower bound of $x$ and $j(y,z)$. Their greatest lower bound is $B$, so $A\le B$. Thus $B$ itself is the least upper bound of $A$ and $B$, giving $j(A,B)=B$.'
fixes['lattices009',8]=r'If the identity held universally in a lattice, taking $z=y$ would give $j(x,y)=x$ by idempotence of meet. Interchanging $x$ and $y$ would give $j(y,x)=y$. Commutativity would force $x=y$ for every pair, contradicting the existence of a lattice with two distinct elements.'
fixes['sequences_p016',10]=r'For positive periods $p,q$, their greatest common divisor is a period, though it need not be the least one. If $p>q$, then $f(n+p-q)=f(n+p)=f(n)$ by the two period laws. Repeatedly subtract the smaller period from the larger until they agree. This preserves the greatest common divisor, so the final common period is $\gcd(p,q)$. For example, $f(n)=n\bmod 3$ has periods $6$ and $12$, yet $3$ is a smaller period than their gcd.'
prompts={
 'lattices096':r'Equip the product of two lattices with coordinatewise meet and join. Formulate total comparability of arbitrary pairs $p,q$ using only their coordinates and the two meet operations.',
 'sequences_b015':r'For $f:\mathbb N\to\mathbb N$ satisfying $f(n+2)=f(n)$ at every index, formulate a conjecture that compares consecutive terms in nondecreasing order.',
 'graphs_068':r'Given a finite graph admitting a proper coloring with a palette of size $k+1$, formulate a conjecture about reducing the palette to $k$ colors.',
 'lattices025':r'In a distributive lattice, consider $(x\vee y)\wedge(y\vee z)$. Propose an equivalent expression using a single join with $y$.',
 'lattices083':r'Consider the four-element poset with bottom $0$, top $3$, and incomparable middle elements $1,2$. Formulate a joint conjecture about its lattice axioms, distributivity and existence of complements.'}
fixes.update({(k,9):'Formulate a precise conjecture for investigation.\n'+v for k,v in prompts.items()})
fixes['lattices100',10]=r'Distributivity passes from a lattice to each sublattice because the operations agree on every triple in the sublattice. Thus a failure in a sublattice witnesses failure in the ambient lattice. The converse fails since a nondistributive lattice contains a distributive one-element sublattice.'
rows=[];meta=[];removed=[];edits=[]
for m,r in zip(read(src/'train.manifest.jsonl'),read(src/'train.jsonl'),strict=True):
 if (m['id'],m['angle']) in drops:
  removed.append(m)
  continue
 key=m['id'],m['angle']
 if key in fixes:
  pos=1 if key[1]==9 else 2
  edits.append(dict(id=key[0],angle=key[1],role=r['messages'][pos]['role'],old=r['messages'][pos]['content'],new=fixes[key]))
  r['messages'][pos]['content']=fixes[key]
  m=dict(m,post_recheck_edit='coordinator')
 rows.append(r)
 meta.append(dict(m,row=len(rows)))
assert len(edits)==len(fixes)
write('edits.jsonl',edits)
assert len(removed)==len(drops)
write('train.jsonl',rows)
write('train.manifest.jsonl',meta)
write('excluded.jsonl',removed)
print(len(rows),len(removed))
