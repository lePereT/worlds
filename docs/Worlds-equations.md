# Worlds · Open relational equations

> This is the historical preview assessment. Its implementation details and measurements refer to that preview. For this candidate read the [release review](Worlds-RC-review.md).

**20 December 2026 · Mathematical assessment and implementation record**

## Decision

I would use **a typed relation with scoped equations** as the common mathematical unit. An open surface retains the factors and bound variables needed to answer a subsequent question. Native causal junctions can be among those variables. They have no identity or rights in the development.

The implementation removes the enumeration of boundary partitions from the library. A single Face with 1,024 inputs and 1,024 outputs requires one bound junction and 2,048 causal arcs. Its induced input-to-output relationship contains 1,048,576 pairs. The library need never construct those pairs to answer the native question.

The generalisation is useful beyond the width result. A native encounter can now be a Boolean factor in a recursive relation. The checker can ask for a counterexample to a claimed solution of that very equation. The small example in the archive demonstrates this use.

I would retain the four geometrical roles and the existing scalar law. The work changes how a judgement is represented, composed and checked.

## 1. What is common

A heading \(X\) gives the typed positions of an assignment. Let \(D_X\) be its declared domain, including any dependencies between positions. A judgement is a subset of \(D_X\). For a family of shapes the domain can be the disjoint union of the admissible fibres, with the shape carried through the reading.

For compatible local judgements \(A_i\) on headings \(X_i\), write

$$
\operatorname{cut}_B(A_1,\ldots,A_n)
=\{b\in D_B\mid\exists z.\ \bigwedge_i (b,z)|_{X_i}\in A_i\}.
$$

The assignment \((b,z)\) ranges over the joint legal domain. A shared position denotes one value. Private binders are freshened between distinct instances. The empty heading admits precisely two relations, the empty set and the singleton containing the empty assignment. Thus an ordinary condition can admit or exclude a whole family of answers.

The remaining operations are relative complement at a declared domain and a scoped least fixed point of a monotone operator. Typed substitution and interpreted atoms supply the vocabulary. Within a common domain \(D\),

$$
A\cup B=D\setminus((D\setminus A)\cap(D\setminus B)),\qquad
\nu F=D\setminus\mu X.\left(D\setminus F(D\setminus X)\right).
$$

The implementation exposes union, greatest fixed points, renaming and local definitions for legibility and evaluation. They require no further logical principle. This is a sufficient basis. It does not prove a unique shortest syntax or a minimum number of lines of code.

| Existing concern | Interpretation in the construction |
|---|---|
| Ordinary factors | Relations on overlapping headings. A cut is natural join followed by projection. |
| Native geometry | Intrinsic validity, scarcity and occupancy specialise the fixed assignment. Three relations describe its remaining causal obligations. |
| Recursion | A variable ranges over relations at a declared heading. Positive recursion has an extremal solution. |
| Establishment | Inclusion means that a difference has no member. Equality requires both inclusions. A response guarantee additionally requires coverage. |

A proof at an open heading must keep every parameter needed by the claimed use. A witness for a selected occurrence is fixed across requests. Projecting it away and finding a new one for every request is generally unsound. The sequential host continues to hold this binding and to check its current rights.

### Why the representation composes

For disjoint local binders and one common binder \(z\),

$$
\exists z.\ \bigwedge_i\exists h_i.\,A_i(z,h_i)
=\exists z,h_1,\ldots,h_n.\ \bigwedge_i A_i(z,h_i).
$$

Restriction proves one direction. In the other, take the one agreed \(z\) and combine the independent local witnesses. In particular, a bound position can remain present in several local equations after it has disappeared from the public heading.

For a simultaneous least block split into \(e=A(e,h)\) and \(h=B(e,h)\), first form \(h_e=\mu h.B(e,h)\) and then \(e^*=\mu e.A(e,h_e)\). Any joint pre-fixed pair \((a,b)\) has \(h_a\le b\), so \(A(a,h_a)\le a\). Hence \(e^*\le a\) and \(h_{e^*}\le b\). The constructed pair is fixed and least. Dualise for a simultaneous greatest block. The nesting of different kinds of fixed point must be preserved.

This is the reason a private causal equation may be retained as an equation in the exterior paths. Evaluating it at the empty exterior and exporting only that answer would lose the relevant parameter.

## 2. Causal junctions

A version 3 publication carries its reference-closed public declarations, boundary production, consumption and participation, and three typed relations.

| Relation | Reading |
|---|---|
| \(E(u,v)\) | There is a directed causal arc. |
| \(D(v,m)\) | The junction demands support mark \(m\). |
| \(O(u,v,m)\) | The consumption on this arc can supply \(m\) if it enters the final class. |

Junctions and support marks have separate local scopes. Grounding has a distinguished logical mark. Public Strand ports have their given correspondence. The receiver freshness rule applies separately to each imported occurrence.

A junction initially stands for an active Face's contribution to the equations. It has no home declaration, occupancy, execution or authority of its own. A hidden terminal output leaves its demands at its producer. Each hidden consumed Strand has exactly one joint producer. For a path \(u\to s\to v\) through such a Strand we can retain \(u\to v\), moving the consumption offers to that arc.

**Elimination lemma.** The shortcut preserves reachability on remaining vertices by expansion and contraction of walks. Moreover \(s\) belongs to the class of \(v\) exactly when \(u\) does. A return from \(v\) to \(s\) must use the unique producing arc from \(u\). A return to \(u\) extends to \(s\). Thus the shortcut preserves the test for entering inheritance, including a self-loop. Parallel hidden Strands between the same endpoints can pool their marks. Their incidence multiplicities were already checked before elimination.

### The closed equation

Assemble the arcs of the children and the exterior under the agreed maps. On the resulting vertices define

$$
P=\mu X.\left(\mathrm{Id}\cup X\,;E\right),\qquad
u\equiv v\iff P(u,v)\land P(v,u).
$$

Here \(X\,;E\) denotes relational composition. By induction, each finite stage adds paths by one more arc. The least fixed point is exactly reflexive transitive reachability. A class label \(c(v)\) is any consistent representative of this equivalence. The reference implementation uses the least name in the class. These labels are temporary.

Pool the contributions only after the final classes are determined.

$$
D'(c,m)=\exists v.\,D(v,m)\land c(v)=c,
$$

$$
I'(c,m)=\exists u,v.\,O(u,v,m)\land c(v)=c\land c(u)\ne c(v),
\qquad J=D'\setminus I'.
$$

A mark must not occur in \(J\) in two different classes. An already known mark, including grounding, cannot occur in \(J\) at all. The newly known public marks are those projected from \(J\) onto the public support heading.

The order matters. Subtract internal offers while both endpoints remain available. Then pool by class and subtract inheritance. In particular, a return can turn a previously entering consumption into an internal one.

The reference term expresses these steps by cuts, difference and recursion. The normal evaluation uses an iterative strongly connected component algorithm for mutual reachability and an index for uniqueness. Both strategies retain the same actual exterior. Neither requires a list of possible exterior equivalences.

### What can still be discarded

A private fresh mark demanded within one intrinsic class is safe to remove. Adding exterior arcs can merge classes but cannot split one. Such a mark is absent from the known antecedent and cannot acquire a second demanding class elsewhere. This reasoning does not apply to a public mark or a private mark retained across a continuing use.

The implementation also contracts a restricted uniform acyclic interior with one entry junction, one exit junction, a common demand and identical internal offers. Every vertex is reached from the entry and can reach the exit. If the exit returns to the entry, the whole region belongs to one class. Otherwise all its junctions are separate. When the internal offers cover the demand, one junction suffices. When a demanded mark is absent from those offers and from all entry offers, every junction would independently introduce it without a return. Two junctions preserve that failure at any greater length. The optimiser declines the contraction when its sufficient conditions fail.

The contraction acts on the equations. It explains why two physical instruction sequences can have identical open geometry while their arithmetic, actual bytes and machine-return obligations still require independent checking.

## 3. A single executable judgement

The example in tests/equations.lua is intended to distinguish actual unification from a common vocabulary. Two independently published wide Faces form a possible cycle. The second has an optional extra Strand. The other factors relate a private request value to a public mode and two control positions \(a,b\).

Write \(B\) for the closed native condition, a relation on the empty heading. The forward edge \(a\to b\) is always available. The return edge \(b\to a\) requires mode true, the same request witness, and \(B\). The requested observation is

$$
S=\nu X.\{(q,s)\mid\exists t.\ E_B(q,s,t)\land X(q,t)\}.
$$

A live entering Strand gives the two true-mode positions. Removing it or supplying it already spent gives the empty relation. The false-mode request cannot borrow the true-mode witness. The same calculation ran at widths 4, 64 and 256. The small example also ran with reachability written literally as a nested least fixed point inside the test of the return edge.

For an advertised result \(A\) the checker seeks a row of \(S\setminus A\) and a row of \(A\setminus S\). It records the direction and an actual row on failure. A successful conclusion is retained at the receiver's exact context. Changing the observer or the ingress prevents reuse of the old conclusion. In particular, a correct certificate of a closed answer supplies no general law for a new open parameter.

This is a question about continuing availability under a fresh encounter premise at each step. A judgement of that kind does not replenish one spent Strand. The continuing Relay trial separately consumes the selected rights and issues actual fresh successors under its explicit permit.

## 4. Wide components

All measurements below are from the included generators. The width \(n\) is the number of inputs and also the number of outputs. Fact counts are the total numbers of rows in the three relations. Wire bytes measure the complete publication under the included Relay canonical data encoding, including declarations and relation keys. Each of the 15 measured publications was decoded, checked for structural equality and encoded again with byte-for-byte agreement on both runtimes.

| Interior | Width | Ports | Junctions | Arcs | Facts | Wire bytes |
|---|---:|---:|---:|---:|---:|---:|
| Single Face | 4 | 8 | 1 | 8 | 18 | 1,724 |
| Single Face | 128 | 256 | 1 | 256 | 514 | 45,430 |
| Single Face | 1,024 | 2,048 | 1 | 2,048 | 4,098 | 374,822 |
| Butterfly | 4 | 8 | 12 | 24 | 100 | 5,636 |
| Butterfly | 64 | 128 | 448 | 896 | 3,904 | 217,448 |
| Butterfly | 128 | 256 | 1,024 | 2,048 | 8,960 | 501,506 |
| Dense two-layer | 4 | 8 | 8 | 24 | 88 | 5,087 |
| Dense two-layer | 32 | 64 | 64 | 1,088 | 3,392 | 187,917 |
| Dense two-layer | 64 | 128 | 128 | 4,224 | 12,928 | 727,126 |

### A single wide Face

In the previous implementation the eight-port example required a table over 4,140 partitions and exceeded the default budget. Here one junction consumes \(n\) inputs and produces \(n\) outputs. It has \(2n\) arcs, two demand facts and \(2n\) offers. The resulting \(4n+2\) facts are independent of the number of potential return configurations.

No return and partial return were both lawful with the remaining inputs live. A complete ungrounded return failed. A complete return with a separate live ingress succeeded. These checks ran at all seven measured widths.

### Many mutually dependent junctions

The butterfly contains \(n\) sites in each of \(1+\log_2 n\) layers. An interlayer step either preserves a position or changes one particular bit. Hence every input reaches every output. The interior retains \(2n\log_2 n\) connections and the boundary contributes \(2n\) more. The dense example instead uses a distinct internal Strand for every pair between two layers.

All sites demand one shared hidden Point that none of their inputs supplies. A successful encounter requires every site to be in one class. No return fails this test. Returning all but one lane with ingress still fails. Full return without ingress fails grounding. Full return with ingress succeeds. This distinguishes causal cooperation from the simple existence of a path to each output.

For each network the layers were also published independently. They retained the shared Point until their common cut. Composition then produced the same structure as direct publication. All four exterior results were compared on the full retained readings with the direct expanded reaction. Smaller cases also used the literal relational reachability calculation.

### What the measurements establish

The star stores linearly many arcs, the butterfly stores order \(n\log n\), and the dense example retains order \(n^2\). These are costs of this representation on these families. A dense graph with further regularity may admit a shorter description. There is no lower bound here requiring every dense example to remain quadratic.

The sparse class calculation takes linear graph work in the number of vertices and arcs. The whole implementation also pays for declarations, support memberships, copying, sorting, joins and encoding. The literal reference term deliberately forms a square domain. General finite joins, recursive iteration and comparisons of arbitrary candidate surfaces can remain costly. The tests establish neither a uniform runtime bound for complete formation nor a peak memory bound.

There are costs on small cases too. The structural key for the uniform chain at lengths 2 to 4,096 rose from 611 to 1,046 bytes. For 128 channels sharing one private support it rose from 36,882 to 52,844 bytes. These are comparison-key sizes, distinct from the wire measurements. The previous compact representations remain plausible optional optimisations under the same observer.

## 5. Verification and release boundary

| Comparison per runtime | Lua 5.3 | Lua 5.4 |
|---|---:|---:|
| Counted assertions | 12,208 | 12,208 |
| Independent historical flow obligations | 2,706 | 2,706 |
| Original Relay control answers | 12 | 12 |
| Actual native machine returns | 428 | 428 |

The assertion total includes the earlier coupled-channel partition test, 418 exterior matchings, 768 generated encounters and a new group of 384 directed examples with cycles, self-loops, parallel offers and hidden scopes. In the latter group 143 succeeded and 241 were excluded. The finite reference term was checked on a subset of these examples. The older four-channel test still visits all 4,140 partitions as a diagnostic. The library does no such enumeration.

The historical oracle checks the fixed scalar law independently. The direct expanded implementation and the new equations share validation and initial incidence checks. Differential agreement is evidence about the changed calculation. It is not a formal verification of the Lua implementation.

The Relay receiver now checks the proposed junction relations against its locally derived contracts. Its wire format for native publications is version 3. Relay v8 packages are unchanged. The trial remains limited to the admitted arithmetic, control, calling and authority assumptions. Commitment remains a sequential host operation.

**Release judgement.** I would take the equation language and the elimination lemma forward. The implementation has one finite relational evaluator for the common questions, with an explicit sparse specialisation and a direct comparison model. It still has separate code for interpreting carrier declarations, checking multiplicity and occupancy, maintaining selected rights and observing real effects. Those are the premises and interpretation of the calculus.

The core is 1,350 lines across eleven Lua files including comments and blank lines, up from 1,236 lines. The additional generality reduced the number of different mathematical mechanisms, while increasing the amount of reference and checking code. Before fixing the wire format I would decide how much private topology may be disclosed. Junctions erase private carrier names, but their connectivity can reveal internal structure. Structural replay of a native publication is a sufficient check and can reject a different equivalent presentation. The calculus supports exact finite comparison at a specified heading. It does not decide equivalence under every unbounded continuation.
