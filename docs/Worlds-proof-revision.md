# Worlds — Establishment and revision of factored covers

**Mathematical proposal · 20 December 2026**

## The result in brief

An exclusion says that every legal completion of a circumstance fails. Its proof may have a different reason for each completion. A revision asks exactly the same question with the new completions and the reasons that still hold.

I propose keeping **the cover that justifies a judgement, with the circumstances under which each part of the cover is valid**. The cover may itself be given by local equations. Its variables need not be enumerated.

Three results make this useful.

1. A proof over a membrane composes by pulling its obligations back to the detailed circumstance. One can change a private derivation without reopening a parent whose promised result still holds.
2. After an edit, the obligations requiring repair are precisely the new ones left uncovered and the surviving ones that have lost their last justification. For recursive proofs, loss itself has a least fixed point.
3. Once a collection of positive and negative conclusions has been certified in the new circumstance, an extremal recursive solution can be computed on the remaining positions alone. This remains true when the old solution is still a fixed point but has ceased to be the intended one.

The work bound is conditional. With precise notification and indexed, already checked evidence, maintenance can follow the dependencies of the selected proofs. Section 9.4 gives a separate quantitative bound for the case where small, overlapping factors can retain counts of all local alternatives. Discovering a replacement can require inspecting many alternatives. A lower bound in §10 shows why no general bound in terms of the shortest eventual proof is possible.

This paper develops the mathematics. The examples are derivations and work counts under stated assumptions. No implementation or benchmark is claimed.

## 1. What a proof has to remember

Suppose a service privately selects an index \(i\). A response at that index needs two live rights \(x_i\) and \(y_i\). We ask whether **any** selection can respond, under permission to make the selection now.

$$
\operatorname{Can}=\exists i\in I.\ x_i\land y_i,
\qquad
\operatorname{Refuse}=\forall i\in I.\ \neg x_i\lor\neg y_i.
$$

For a refusal it is sufficient to retain one established absence per index. If both rights at an index are absent, either is sufficient. If an additional index becomes legal, the old absences say nothing about it.

Three changes can now be distinguished.

* A fact not used by the selected proof changes. The same proof survives.
* A fact used by the proof changes, but another absence at that index suffices. The proof changes and the conclusion survives.
* The last absence at some index disappears. That index now supplies a positive witness.

There is a fourth possibility in an incomplete interpretation. We may lose the evidence for an absence without obtaining evidence of availability. The old refusal must then be withdrawn from use. A positive answer still needs its own evidence.

The finite case already contains the general problem. A proof depends both on what is true of particular alternatives and on which alternatives are required to have been considered.

## 2. The common construction

### 2.1 Circumstances, obligations and reasons

Let \(\omega\) range over admissible circumstances of establishment. It records the current interpretation, declarations, laws, correspondence, relevant standing readings and the agreed observer. It can be indexed by an edit history when that history matters. It is a mathematical parameter. There is no requirement to materialise a space of possible revisions.

A judgement \(v\) has a set \(D_v(\omega)\) of obligations. At an obligation \(a\) a permitted reason \(r\) has a local condition \(g_{v,a,r}(\omega)\) and a family of other judgements \(P_{v,a,r}(\omega)\) required together. Use the same full binding in the condition and every premise.

For a set \(Z\) of available judgements define

$$
S_{vr}(\omega,Z)=
\{a\in D_v(\omega)\mid
 r\text{ is permitted at }a,\quad
 g_{v,a,r}(\omega),\quad P_{v,a,r}(\omega)\subseteq Z\}.
$$

A reason may be a schema with bound parameters. Treat parameters shared by several obligations at their actual common scope. The following is the single step used throughout the paper.

$$
\boxed{
v\in K_\omega(Z)
\quad\Longleftrightarrow\quad
D_v(\omega)\subseteq\bigcup_r S_{vr}(\omega,Z).
}
\tag{1}
$$

Equivalently, every obligation has a permitted reason whose premises hold. A fact can be given one obligation and a reason with no premises. A conjunction can use one obligation with many premises. A disjunction can use several reasons. A statement with no obligations is vacuously true. Where a service promises a response, permission and nonempty challenge coverage must be separate obligations.

The local tests and the range of challenges are determined independently of the provisional \(Z\). Premise membership is positive, so \(K_\omega\) is monotone. Negative evidence is a separate signed judgement. Testing absence from the current approximation in a positive premise would violate this hypothesis.

Equation (1) uses only typed relations, binding, conjunction and their duals. Its interpretation in a recursive scope still requires the declared least or greatest solution.

### 2.2 A proof as an open judgement about change

For a fixed proof \(p\), let \(S^p_{vr}\) retain only its authorised reasons and instantiations. In an acyclic derivation substitute the validity conditions of its children. Its exact region of applicability at the root is

$$
G_p=\{\omega\mid
  D_v(\omega)\subseteq\bigcup_r S^p_{vr}(\omega)\}.
\tag{2}
$$

Here the child validity conditions have been incorporated in the supplied regions. Section 6 supplies the recursive version.

For any proposed range of revisions \(A\), the same proof scheme is sufficient throughout \(A\) precisely when

$$
\{(\omega,a)\mid\omega\in A,\ a\in D_v(\omega)\}
\ \subseteq\
\bigcup_r\{(\omega,a)\mid a\in S^p_{vr}(\omega)\}.
$$

Thus \(G_p\) is the largest set on which the specified checker can validate this scheme. Any conservative dependency list describes a sufficient subset if it genuinely entails these conditions. A list of names read during one run may be unsound, for instance if it omits the assumption that the list of alternatives was complete.

If a retained scheme permits a choice of reason per obligation, that choice may change on rechecking. Fixing particular reasons can narrow the validity condition. In general

$$
G_{\text{selected proof}}
\subseteq G_{\text{retained alternatives}}
\subseteq G_{\text{true judgement}}.
$$

Both inclusions can be strict. This distinguishes the dependencies of one proof, all proofs currently available and the underlying mathematical question.

### Minimal dependencies are minimal exclusions in the space of revisions

Choose a legal revision type \(\Omega\), an actual circumstance \(\omega_0\in G_p\), and agreed observations of the circumstance. A partial assignment \(a\) made from those observations is a sufficient guard for reusing \(p\) exactly when

$$
\omega_0\in[a]_\Omega
\quad\text{and}\quad [a]_\Omega\cap(\Omega\setminus G_p)=\varnothing .
$$

Consequently the least restrictive such guards are exactly the maximal regions containing \(\omega_0\) among the minimal exclusions of **proof failure**. The earlier exclusion construction applies a second time without a new notion of dependency.

For finite coordinates, fixing a set \(J\) of current readings is sufficient precisely when it meets every difference set

$$
\{i\mid \omega_i\ne(\omega_0)_i\},
\qquad \omega\in\Omega\setminus G_p .
$$

Otherwise a failing revision agrees on all the retained readings. Conversely, if every such revision differs on a retained reading, no agreeing revision can invalidate the proof. Compare guards by inclusion of legal regions when coordinates are correlated.

For example, if either of two missing rights proves a refusal, retaining the absence of either one is sufficient at a state where both are absent. Neither coordinate alone is indispensable there. Discarding both would allow a jointly invalidating edit. Single-coordinate sensitivity at one state therefore misses a genuine dependency. There need be no unique smallest list of watched facts.

The authorised range of revisions belongs to the proof. Widening that range can invalidate the guard even when the current values of the guarded coordinates have not changed.

### 2.3 The direction of choice matters

A reason selected by the checker for each challenge must be distinguished from a subject selected once for all challenges. The latter has the form

$$
\exists h.\ B(h)\land
  \forall a\in D(h).\ \exists r.\ W(h,a,r).
$$

A witness for \(h\) belongs at the outer judgement. The inner obligations are indexed by that very \(h\). Replacing this by a new choice of \(h\) inside each obligation would authorise a service that no single subject supplies.

For example, let the two possible subjects each answer only their own bit. Each bit can be answered by some subject. Neither subject can answer both. The distinction persists after a revision and after any number of membranes. An established response for a different live capture cannot repair a proof about the selected capture.

## 3. Composition across a membrane

Let \(q:X\to B\) read a detailed legal assignment at the public heading. For a public region \(C\subseteq B\) take \(D=q^{-1}C\). Local exclusion facts \(F_i\) have readings \(\rho_i:X\to T_i\). The covering judgement is

$$
\boxed{
q^{-1}C\subseteq\bigcup_i\rho_i^{-1}F_i .
}
\tag{3}
$$

All types and maps may depend on \(\omega\). The domain \(X\) includes the legal correlations of the underlying type. The particular laws being tested contribute the exclusions. A private contradiction must remain present even if no private coordinate appears in the result.

For \(F\subseteq X\) write

$$
\forall_q F=\{b\in B\mid q^{-1}\{b\}\subseteq F\}.
$$

Then \(C\subseteq\forall_qF\) if and only if \(q^{-1}C\subseteq F\). This is exactly the right adjoint to taking inverse images. It gives the public refusal operation, including refusal on an empty fibre of a declared question. Its dual \(\exists_q\) gives possible success.

For \(X\xrightarrow{q}B\xrightarrow{s}H\),

$$
\forall_{sq}=\forall_s\forall_q.
$$

**Proof.** For every \(A\subseteq H\), the test on the left is \((sq)^{-1}A\subseteq F\). Expand the inverse image, then apply the adjunction twice. ∎

The order of union and elimination is essential. In general

$$
\bigcup_i\forall_q F_i
\ \subsetneq\
\forall_q\left(\bigcup_i F_i\right)
$$

is possible. One hidden Boolean may fail for one reason at zero and another at one. Neither reason covers the fibre alone. Keep the common witness through the union before attempting to eliminate it.

### Substitution of local proofs

Suppose a parent uses an established child fact \(F_i\) on a region \(A_i\) of detailed assignments. Its actual requirement is \(\rho_i(A_i)\subseteq F_i\). If a child supplies local reasons covering this requested image, their inverse images cover \(A_i\). Substituting those reasons for the child premise therefore preserves the parent proof. Repeating this argument proves composition at any finite depth.

This gives a precise contract for separate establishment. The child must preserve the requested sign on the requested image, with its bindings and interpretation. It can replace every private step of the derivation. A parent which also promises exact enumeration or both signs has additional obligations. A one-sided proof cannot discharge them automatically.

A wider public relation may change elsewhere without affecting a particular parent. If a second parent depends on those other cases, its request must remain distinct.

## 4. Revision as a difference of covers

Compare two circumstances using a common typed space of obligation identities. A stable identity includes every binding to which the claim refers. Where types change, use a checked correspondence on their common part, tag unmatched new cases as new, and retire unmatched old cases. If no such correspondence is established, the affected part must be checked afresh.

Write \(D,D'\) for the required regions and \(U,U'\) for the unions of available, justified reasons. Use a common ambient universe for these comparisons. If an old reason was proved only within \(D\), no extension beyond that domain is implied. Put \(G=D\setminus U\) and \(G'=D'\setminus U'\).

**Exact revision theorem.** The new gap is the disjoint union

$$
\begin{aligned}
G'={}&((D'\setminus D)\setminus U')\\
&\mathbin{\dot\cup}((D'\cap G)\setminus U')\\
&\mathbin{\dot\cup}(D'\cap D\cap(U\setminus U')) .
\end{aligned}
\tag{4}
$$

**Proof.** Each newly required point is either new to the domain, previously required and uncovered, or previously required and covered. In each case keep exactly the points outside the new cover. ∎

For a completed proof the middle term vanishes. The other two terms are newly required cases with no evidence and continuing cases that have lost the last available reason.

Equation (4) describes a gap in the retained argument. If \(U'\) is only a sound subset of the true exclusion relation, the gap asks for further work. Admitting the underlying encounter still requires a witness.

### A local form of the theorem

Suppose we kept a choice of owner for each previously covered obligation. Let \(H_i\subseteq S_i\) be the part entrusted to reason \(i\), with \(\bigcup_i H_i=D\) for a completed proof. The pieces may overlap. A disjoint assignment is often convenient. Define

$$
A=(D'\setminus D)\ \cup\
   \bigcup_i\left((D'\cap H_i)\setminus S'_i\right).
\tag{5}
$$

Then

$$
\boxed{D'\setminus U'=A\setminus U'.}
\tag{6}
$$

Indeed every continuing point outside \(A\) retains at least one old reason. Every point of \(A\) is newly required or needs its previous justification reconsidered. Intersecting with the uncovered part removes all cases rescued by another reason.

The decisive feature is that terms for reasons proved unchanged on their owned regions are empty. Their full extensions need never be generated. For an overlapping cover, the choice of owner is private to the proof. A symbolic rule such as “use this test whenever the first coordinate is zero” may own an entire family.

There is a corresponding exact test for the reuse of a child premise with a changed reading. Check \(A_i'\subseteq(\rho_i')^{-1}F_i'\). If both the requested image and the child claim survive, the internal edit does not propagate to the parent.


## 5. Signs, established absence and the scope of revision

Let \(P,N\) be the disjoint sets of positively and negatively established answers. Their gap may be an intended result of the interpretation. Keep computational incompleteness separate. A search stopped before it has justified the status of a question has no authority to report that the question is mathematically unresolved.

For existential observation the pair transported to the surface is

$$
(\exists_q P,\ \forall_q N).
$$

For conjunction of settled local judgements on a common assignment, success requires all premises and a single established failure suffices for refusal. These are again instances of (1). Where the intended semantics has correlations between unsettled alternatives, retain the common alternatives and their constraints before using these rules. Separate partial truth values can lose information.

A negative claim about an open collection needs a statement of completeness. This can take the form of an exhaustive list, a checked bound, an invariant, or an established query saying no further member satisfies a condition. In every case the validity of that premise must follow the collection through revision.

For example, the statement “no live Strand with the selected owner offers this role” depends on future insertions into exactly that class, on changes of ownership or role that move a Strand into it, and on changes of liveness. Observing the old list of matching Strands, possibly empty, would miss such an insertion.

The strongest useful dependency is often a predicate of the current circumstance. How to detect changes to its truth is an additional computational question.

## 6. Which parts of a recursive proof survive?

### 6.1 Separate truth from the validity of a certificate

A bare cycle of mutually supporting claims is not an inductive proof. A coinductive invariant can legitimately contain such a cycle. The certificate must say which justification is being used.

First consider one monotone block \(F:\mathcal P(X)\to\mathcal P(X)\). For a least solution, positive membership is justified by well-founded descent. Negative membership is justified by a post-fixed invariant for the dual

$$
F^\partial(Y)=X\setminus F(X\setminus Y).
$$

For a greatest solution the two roles are exchanged. The identity \(X\setminus\mu F=\nu F^\partial\) follows by reversing the order.

On a finite block, ranks of first appearance in iteration suffice for every true inductive membership. For an invariant, the set of all true coinductive memberships is itself a sufficient invariant. These statements explain completeness in principle. A retained selection of proofs need not contain all those reasons.

### 6.2 A bank of checked reasons

Take a finite set \(V\) of previously established certificate nodes. Each node names a signed conclusion, its precise binding and the local role in the proof. Multiple nodes may prove the same conclusion. Include a standing obligation for validity of the node's own heading, scope, binding and interpretation. Removing a subject must not validate its old certificate by making the remaining challenge set empty.

For inductive nodes allow only responses whose inductive predecessors in the block have strictly smaller checked ranks. For coinductive nodes require a genuine local step into the proposed invariant, including any stipulated coverage or progress checks. A bare assertion that the node is true is never a legal reason unless it follows from the actual interpreted step.

For each new circumstance, let \(K'_{\rm cert}\) be (1) with these restrictions and the retained repertoire of reasons. The repertoire may include a conditional alternative that was unused previously. Its conditions must be checked when selected. Dependencies outside \(V\) must be established independently as leaves.

The greatest simultaneously supportable collection is

$$
\boxed{S=\nu Z\subseteq V.\ K'_{\rm cert}(Z).}
\tag{7}
$$

**Survival theorem.** Every node of \(S\) remains justified in the new circumstance. Every subset of the old nodes which can justify itself with those permitted reasons lies in \(S\).

**Proof.** The second assertion is greatestness. For the first, use the local covering conditions in the fixed set. Within an inductive block, induction on the checked rank proves each conclusion from already justified lower ranks. Within a coinductive block, the conclusions supported by the fixed set form a post-fixed set of the interpreted step. The two arguments apply to their respective duals for negative evidence. Here each local justification implements the indicated step on its own block, with other blocks supplied as established parameters. Arbitrary circular use of one block to justify the premises of another is excluded. Previously discharged external hypotheses must still hold. ∎

The greatest fixed point here concerns **the validity of retained evidence**. It does not change an inductive subject into a coinductive one. Its rank conditions are essential.

There is an equivalent and often more useful formulation. Let a reason be lost if its guard fails, it is no longer permitted, or it requires a node already lost. Then

$$
\boxed{
L=\mu Y\subseteq V.\ V\setminus K'_{\rm cert}(V\setminus Y),
\qquad S=V\setminus L.
}
\tag{8}
$$

A node first becomes lost when some required challenge has no remaining answer. A loss at the next stage has a finite explanation using earlier losses. On a finite bank, loss has an ordinary inductive proof even when some of the retained subject judgements are coinductive.

For a particular root, its failure to survive can itself be presented as a factored cover. A required challenge is exhibited and every permitted response to it is excluded. The same construction describes the original proof and the explanation of why it no longer suffices.

### 6.3 Nesting and refusal

For nested blocks interpret inner solutions with their open outer parameters. Prove the certificate rules inside out at the parameters for which they are invoked. A fact established only at an old outer approximation cannot automatically be used in a new inner calculation. One can retain a whole proved range of parameters if the certificate covers it.

For the alternating refusal convention, let \(G(Y)\) solve the positive questions with the supplied negative evidence \(Y\), monotonically in \(Y\). With typed complement \(C\), the simultaneous evidence block is

$$
(P,N)=\mu_{(X,Y)}\left(G(Y),\ C G(CX)\right).
$$

Both coordinates increase in the information order. Apply the preceding rules to that block, preserving the inner scopes of \(G\). A negative **evidence** coordinate is a membership of this simultaneous inductive block. It must not be confused with the complement of a positive coordinate.

To establish the unresolved answer for \(x\) one must establish non-membership in both evidence coordinates, or establish the whole extremal pair and inspect it. Losing both certificates of membership during a revision does not suffice.

## 7. Recompute only what is still open

The following result allows revision to stop at a proven boundary even when there is a cycle across it.

Let \(F'\) be the revised monotone operator on the current domain \(X\). Let \(M=\eta F'\), where \(\eta\) is either \(\mu\) or \(\nu\). Suppose checked evidence in the new circumstance gives

$$
A\subseteq M\subseteq B.
$$

Thus \(A\) is known in, \(X\setminus B\) is known out, and the remaining positions are \(W=B\setminus A\). Define on \(\mathcal P(W)\)

$$
H(Y)=F'(A\cup Y)\cap W.
$$

**Restriction theorem.**

$$
\boxed{M=A\cup\eta H.}
\tag{9}
$$

**Proof for a least block.** Since \(M\cap W\) is fixed by \(H\), the least solution \(Y=\mu H\) lies within \(M\cap W\). Set \(J=A\cup Y\). Then \(J\subseteq M\), so \(F'(J)\subseteq M\subseteq B\). Within \(W\), \(F'(J)\) is exactly \(Y\). All its other members are therefore in \(A\). Hence \(F'(J)\subseteq J\). Leastness gives \(M\subseteq J\), proving equality.

**Proof for a greatest block.** Now \(Y=\nu H\) contains \(M\cap W\), so \(J=A\cup Y\) contains \(M\). Monotonicity gives \(F'(J)\supseteq M\supseteq A\). Within \(W\) it contains \(Y\) by fixedness. Hence \(J\subseteq F'(J)\). Greatestness gives \(J\subseteq M\). ∎

The bounds need only be sound. They need not be exact, stable under the revised step separately, or supplied by the same proof. The theorem also applies to products of powersets by using tags.

There is an important qualification about work. Equation (9) restricts the **unknown positions**. Its evaluation cost is local only if the restricted step can itself be evaluated using the relevant clauses and boundary readings. An opaque operation that recomputes the entire world for every question defeats the computational advantage.

### A two-rule test

Consider the least block

$$
a=s_a\lor b,\qquad b=s_b\lor a.
$$

Initially \(s_a=1,s_b=0\). Retain a direct rank-zero proof of \(a\) and a rank-one proof of \(b\) through \(a\). Also retain the conditional direct rule for \(b\).

| Revised seeds | Valid old evidence | Remaining calculation | New least answer |
|---|---|---|---|
| \(1,0\) | Both proofs | None | Both true |
| \(0,0\) | Neither | Start both positions at false | Both false |
| \(0,1\) | \(b\) by its direct rule | Re-establish \(a\) through \(b\) | Both true |

In the second row the old all-true answer remains a fixed point. An equality check against one replay of the step accepts the wrong result. In the third row the old proof of \(a\) cannot use \(b\) at the old ranks, even though the conclusion remains true. The restricted problem supplies a new derivation.

For the greatest interpretation with both seeds absent, the two-node set is a genuine post-fixed invariant. The same equations and the same revisions require different evidence according to the declared scope.


## 8. When does an edit cross a membrane?

Suppose the subject presents possible readings. Use a common space \(B\times H\) of public answers and detailed witnesses. Incorporate the actual observation graph, types and revision tags in the old and new relations \(J,J'\). Let \(q\) project to the public answer. A changed observation thus changes a pair, even if the same underlying witness survives.

Write \(P=\exists_q J\) and \(P'=\exists_q J'\). Then

$$
\boxed{
\begin{aligned}
P\setminus P' &= \exists_q(J\setminus J')\setminus P',\\
P'\setminus P &= \exists_q(J'\setminus J)\setminus P.
\end{aligned}
}
\tag{10}
$$

**Proof.** An answer lost from the old image had a witness and has none now. Every old witness to it must have disappeared. Conversely, a lost witness whose answer has no new witness exhibits a lost answer. Exchange the two relations for the other direction. ∎

For refusal, apply the same calculation to the image of the **complement of the negative evidence**, relative to the legal detailed domain at each revision. Take the public complement at the end. If the public question domain also changes, compare the domain tags before the signs. A removed question differs from a question that is still legal and has no witnesses.

### An edit to one factor

Let \(M\) denote the conjunction of unchanged factors, including the observer and all shared bindings. Let a factor change from \(A\) to \(A'\), with both pulled back to the same detailed space. The lost detailed rows are exactly

$$
J\setminus J'=M\cap(A\setminus A').
$$

If the parent requests only \(C\subseteq B\), even the candidate loss is restricted to

$$
\exists_q\left(q^{-1}C\cap M\cap(A\setminus A')\right).
\tag{11}
$$

The final check for a surviving witness is needed only at these answers. The corresponding expression holds for gains. The unchanged factors in (11) can be queried at the overlap with the change. They need not be multiplied into a prior table of the entire joint relation.

If both sides of a shared correlation change, use the old and new joint relations or a mathematically valid telescoping decomposition with intermediate contexts. Testing each edit separately against the old state can miss their joint effect. For example either of two witnesses can be removed independently without losing an answer. Removing both loses it.

### Two legitimate stopping conditions

For a retained one-sided proof, (6) permits stopping when the parent's actual premises are again certified. For an exact surface, (10) permits stopping when the requested public loss and gain are both empty. A proof may be repaired privately even when all its old internal witnesses disappear. The parent must still be able to rely on the revised evidence.

Locality at one parent does not authorise global installation of a replacement at a wider heading. The latter requires the wider comparison.

## 9. What work can be bounded?

### 9.1 A conditional bound for the retained proof

Consider a finite instance of the proof bank in §6. All its nodes were valid before the edit. For each active obligation keep one selected valid reason. Keep a reverse index from each premise to the selected reasons using it. Also keep a means of detecting changes to selected local conditions and to the domain of required obligations. This includes negative observations such as absence of a matching tuple.

The following is a mathematical evaluation argument for (8).

1. Take the complete revised circumstance as one snapshot. Account for added and retired obligations and for changes in selected local tests. Initially regard every old certificate node as provisionally available.
2. For a disturbed obligation of a still available node, retain its selected reason if valid. Otherwise seek any permitted reason with true local conditions and all its premises still available. If none exists, remove the node.
3. When a node is removed, visit only obligations currently relying on that node, in addition to the local disturbances already identified. Each replacement reason is checked against the current surviving collection and its uses are recorded.
4. Continue until no disturbed obligation is left.

This describes exact survival only when the search for an alternative is complete within the stated bank. A resource limit may conservatively abandon a region, provided no surviving proof still depends on abandoned evidence. It cannot establish that the underlying subject has failed.

**Correctness.** Throughout, the provisional collection contains the greatest post-fixed set of the new certificate operator. A removal is justified because some obligation fails even in that larger collection. Monotonicity makes it fail in every smaller collection containing the node. At quiescence the remaining selected reasons exhibit a post-fixed set. It must equal the greatest one. With a finite bank and a fixed revised snapshot there are at most \(|V|\) removals. A replacement reason that later fails through a removed premise cannot become available again during that same descending calculation. ∎

A new revision starts a new calculation. Earlier lost nodes can acquire new proofs, including simultaneous coinductive proofs. A deletion pass over the survivors alone will not discover every such gain. New cases and requested missing signs enter the residual problem of §7 or a fresh derivation. If no evidence for a region was retained, no reuse claim is made for it.

Let the following quantities measure **actual work** for one revision.

| Quantity | Cost charged |
|---|---|
| \(I\) | Reading and authenticating edits, finding affected domain and condition observations, maintaining the relevant input indices |
| \(D\) | Creating, retiring or reconsidering obligation records directly reported by those observations |
| \(E\) | Selected premise uses visited when their supporting nodes are removed |
| \(S\) | Searching for and checking alternative reasons, including their local predicates and requested premises |
| \(M\) | Attaching and retiring dependency records, including any cleanup charged to this revision |

For directly addressed records and constant work per recorded event, the survival calculation takes

$$
O(1+I+D+E+S+M).
\tag{12}
$$

To see this, charge initial work to \(I,D\), each removal to its failed check, and each subsequent visit to the selected use that triggered it. Charge attempted alternatives and changes of ownership separately. No traversal of an unchanged subtree is required merely because an ancestor is being reconsidered.

For symbolic regions these quantities must include the actual cost of testing containment, finding affected intersections, splitting covers and rechecking predicates. A single symbolic region may be expensive. First construction, retained space, discovery in the residual problem, newly demanded output and delivery are separate costs.

A useful special case is a bounded number of constant-size alternatives per challenge, bounded premise lists, and constant-time precise notification per directly changed record. For this case the retained proof can be checked in work linear in the reported local disturbances and the selected uses actually reached, including the associated record changes. The bound can be independent of the total number of possibilities represented by the proof.

### 9.2 Why the notification premise is necessary

Consider an unchanged empty result to “is there a legal alternative with this owner and role?” If the only input is a fresh unordered collection of \(n\) records, an unchecked record may be the matching insertion. The exact refusal can require inspecting all \(n\) records even though the old answer contained no rows.

A trusted change set, a maintained index for the predicate, or a proof that a whole family is unchanged can discharge the same requirement more locally. The cost of maintaining that evidence belongs in the account. An assertion that nothing relevant changed is itself a judgement requiring a basis.

### 9.3 Work governed by requests

Start with the promised roots and their selected proofs. Regions not requested by any of these roots can remain unestablished, provided no promise of complete publication or immediate service covers them. Expanding a request later creates new obligations. A persistent implementation must either keep their dependencies current or validate them on first reuse.

The permission to stop at an unchanged conclusion is strongest when a parent records precisely which sign, region, parameter values and interpretation it uses. Passing an entire child version number to every parent is sound but can destroy this locality.

### 9.4 A constructive bound for factored domains

The preceding argument charges the actual cost of symbolic regions. Here is a setting in which that cost can itself be bounded. It also supplies a way of maintaining alternative witnesses without listing complete assignments.

Take a finite conjunction of factors, including the joint type constraints. For an exclusion, use the conjunction defining a **counterexample** to it. Arrange the factors on a rooted tree of coordinate sets \(B_t\) with the following properties.

* Each factor is assigned to a node containing all its coordinates.
* Nodes containing a particular coordinate form a connected subtree.
* The requested output coordinates occur at the root.

Write \(S_t\) for the intersection of \(B_t\) with its parent, or the requested heading at the root. The message \(M_t\) gives the assignments on \(S_t\) extendible to satisfy the subtree. With \(\pi\) denoting projection and \(F_t\) the local conjunction, it is

$$
M_t=\pi_{S_t}\left(F_t\ \bowtie\
                        \mathop{\bowtie}_{u\text{ child of }t}M_u\right).
$$

Each conjunction ranges over the declared assignments on \(B_t\), including unconstrained positions. A missing message row means that every local extension is excluded by some local factor or missing child row. Thus this is (1) applied to local extensions, with the message recording the complement of a complete refusal.

**Proof.** Restrict a satisfying witness to each child and to the current node. Conversely choose a current assignment and child extensions supporting the incoming rows. The connectedness condition ensures that a variable shared between children occurs at the current node. The extensions therefore agree, and their remaining variables are private. Combine them to obtain the subtree witness. Induct up the tree. ∎

For a quantitative bound, fix the tree, the coordinate universe and a finite ambient domain of at most \(d\) values per coordinate. Encode changes of legal membership by factors within this universe. At each node retain two counts.

1. For each assignment on \(B_t\), count its false local and incoming tests.
2. For each assignment on \(S_t\), count the extensions with zero false tests.

Only zero crossings of the second count need be reported to the parent. These counts must support exact decrement. A value capped at two, sufficient for a static uniqueness check, cannot distinguish a drop from three to two from a drop from two to one.

Let \(\delta_t\) be the changed rows of the local factors and child messages received by \(t\), each tagged by its source. Write \(H_e\) for the heading of such a row. A changed row affects at most \(d^{|B_t|-|H_e|}\) local assignments. Update the first counts on those assignments, the second on any consequent zero crossings, and report only the net changes of message membership after the batch. For fixed bounded coordinate width, indexed rows and unit-cost counter operations, the number of local assignment updates is bounded by

$$
\boxed{
\sum_{\text{reached }t}\ \sum_{e\in\delta_t}
     d^{\,|B_t|-|H_e|}.
}
$$

Add the cost of finding the changed rows, scheduling reached nodes in dependency order and maintaining indices. Storage includes the local assignments and the incoming tables. An ambient product table can cost order \(d^{|B_t|}\) per node. Changing the decomposition, introducing new coordinate values outside the ambient domain or changing the meanings of coordinates needs its own justification and cost.

This is a second realisation of the same cover rule. The selected-proof version stores fewer alternatives and may need new search. The counting version pays to retain local alternatives and stops at unchanged messages. Neither needs a global enumeration of minimal exclusions.

For example, realise a disjunction of \(n=2^k\) Boolean results by a balanced tree of two-input disjunctions. A gate uses three Boolean coordinates including its output. A changed child value removes one unary row and adds another. At most eight local table entries are visited per affected gate. For one changed leaf, at most \(8k\) such visits above the leaf suffice, and an unchanged output ends propagation earlier. At \(n=64\) this gives an analytic upper bound of 48 visits above the leaf in this particular representation.

## 10. Hostile examples and sharp limits

### 10.1 The exponential cover, revisited

For the pair family in §1 there are \(2^n\) maximal rejected partial assignments in the free Boolean product. Each chooses exactly one absent coordinate per pair. Every such choice is necessary for the complete canonical family. A concrete refusal needs only \(n\) local witnesses and the fact that the index range is complete.

At \(n=64\), there are \(18{,}446{,}744{,}073{,}709{,}551{,}616\) maximal exclusions. Under direct indexing, a retained refusal can react to a single right changing using the following cases.

| Edit | Required examination |
|---|---|
| The unselected right of pair \(j\) changes | The selected absence still suffices |
| The selected absence disappears and the other right is absent | Retain the other absence for \(j\) |
| Both rights at \(j\) are now live | Exhibit \(j\) as a positive witness |
| A new index is introduced | Establish its two-right condition or its refusal |
| The common meaning of availability changes | Re-establish the common premise or reconsider all affected uses |

For a valid complete refusal, the first four cases need at most a constant number of pair readings with the stated indexing and standing premises. Alternatively a balanced conjunction tree can propagate a changed summary through at most \(\lceil\log_2 n\rceil\) ancestors. Neither representation has to list the public maximal exclusions.

### 10.2 A smallest proof can still be costly to find

Let success mean that at least one of \(n\) independently readable bits is true. A selected success proof names a single bit. That bit becomes false. Suppose all other bits are unindexed and the retained proof supplies no information about them.

An adversary can answer false at every inspected position up to the last. Stopping earlier cannot distinguish universal failure from a sole uninspected success. With no promise, the worst case requires all \(n-1\) remaining inspections. Even with a promise of some remaining success, identifying a witness can require \(n-2\) inspections. Either way the worst-case search is linear while a successful proof names one position.

This proves the need to distinguish survival, discovery and the maintenance of alternatives. Retaining every available witness, or maintaining a suitable aggregate, changes the cost of future updates and occupies space. There is no general bound on discovery by the size of the successful proof alone.

### 10.3 Joint repair can change the witness

Suppose an obligation requires \(A(h)\land B(h)\) for one hidden Boolean. Originally both predicates admit only zero. A revision makes both admit only one. The public existence claim survives. The old joint proof is invalid and must be replaced on the new common witness.

If only \(A\) changes, each local predicate is still inhabited and the joint claim is false. Local projections to existence alone would accept the revision. Keeping \(h\) to the common cut lets (11) distinguish both situations.

If \(h\) represents a previously selected occurrence that must persist, even the simultaneous change is not a repair of that occurrence. The old binding belongs to the heading of that question.

### 10.4 Proof validity and minimality age differently

Let the only rejected Boolean assignments be \(00\) and \(01\). The region \(x=0\) is a maximal exclusion. If both other assignments become rejected, the old exclusion stays sound. It is no longer maximal, since the empty assignment now suffices.

A proof of exclusion uses a cover. A proof of maximality additionally needs, for each immediate strict enlargement in the finite semantic order of regions, evidence that the enlargement is not wholly rejected. On a settled type this can be a successful witness. If the type changes, the immediate enlargements can change too.

A request for canonical minimal publication therefore has dependencies beyond those of a request for one reusable refusal. These dependencies must be declared before claiming local revision of a minimum disclosure.


## 11. Native geometry without a dependency on every class label

There is a direct application to Worlds. Fix the assembled causal graph after the ordinary scarcity, declaration and occupancy checks. Write \(p(u,v)\) for reflexive reachability and

$$
e(u,v)=p(u,v)\land p(v,u).
$$

Let \(D_m\) be the demanding vertices of mark \(m\) and \(O_m\) the directed edges which offer it. Every offer follows a causal edge. Include an external live source as a source vertex with no incoming edge where necessary.

### 11.1 Two exact reachability certificates

A finite path proves \(p(u,v)\). Its proof remains sufficient while its vertices and edges retain their meanings and incidences.

A set \(S\) proves \(\neg p(u,v)\) if

$$
u\in S,\qquad v\notin S,\qquad
\forall(x,y)\in E.\quad x\in S\ \Rightarrow\ y\in S.
$$

Necessity follows by taking the set of all vertices reachable from \(u\). Sufficiency follows by induction on path length. On finite graphs both certificates are finite.

The path proof is sensitive to losses along that path. The negative proof is sensitive to newly permitted exits from its set. Inserting an edge inside the set, or entering it from outside, preserves this particular closure proof. An exit invalidates the selected proof but another closed set may still suffice. These statements assume stable endpoints and a validity check for the changed vertex type.

The two certificates are the inductive and invariant instances of the same reachability equation. A proof that a region has no outgoing edge needs an index or other evidence for the entire exit condition, including future insertions.

### 11.2 An introduction at an anchor

Choose a vertex \(a\) as an anchor. Unlike a computed class number it has a correspondence through the revision, wherever that correspondence was retained. Define

$$
\boxed{
J_m(a)=
\left(\exists x\in D_m.\ e(a,x)\right)
\land
\left(\forall (u,v)\in O_m.\
       \neg e(a,v)\ \lor\ p(a,u)\right).
}
\tag{13}
$$

**Anchor lemma.** \(J_m(a)\) holds exactly when the class of \(a\) introduces \(m\).

**Proof.** A demand occurs in the class precisely under the first conjunct. Consider an offer ending at \(v\) in that class. The edge \(u\to v\) and the return \(v\leadsto a\) already give \(u\leadsto a\). The offer is therefore internal exactly when \(a\leadsto u\). The second conjunct excludes every entering offer. ∎

For a known mark or ground, one anchor satisfying (13) witnesses a violation. For an unknown mark, two distinct introducing classes witness a violation.

$$
J_m(a)\land J_m(b)\land\neg e(a,b).
$$

The final non-equivalence requires a proof of just one missing direction. Conversely, certifying legality requires coverage of the possible violations, including newly introduced demands or offers. Local failure witnesses alone cannot justify a global success claim.

Equation (13) is valuable for revision because each offer has a choice of reasons. A proof that it ends elsewhere can survive an edit to its source. A proof that its source is reachable from the anchor can survive a change elsewhere in the partition. Re-numbering components has no intrinsic significance.

### 11.3 An edit with genuinely extensive effects

Take a directed chain of \(n\) junctions. Adding a return from the last to the first changes \(n(n-1)/2\) previously false ordered reachability facts to true. Every fixed forward path still exists. The closed-set proof separating the last vertex from the first loses its closure.

An observer asking for one forward path can retain that certificate. An observer requesting an explicit updated table of all reachability changes has a quadratic output obligation. A factored publication can instead describe the merged class. No property of the proof calculus can remove a requirement to deliver all changed pairs when that is the chosen output.

### 11.4 A local repair in the three-input example

Let \(z_i\) record returns to three inputs and \(h\) the presence of an independent live ingress. The two private requirements are \(z_1\) and \(z_2\lor z_3\). Grounding additionally requires \(h\lor\neg z_1\lor\neg z_2\lor\neg z_3\).

At \(z_2=z_3=1\) and \(h=0\), the two completions along \(z_1\) are covered by different reasons.

| Completion | Retained reason |
|---|---|
| \(z_1=0\) | The first private requirement fails |
| \(z_1=1\) | Every input returns and there is no ingress |

Change \(h\) to one while preserving the other premises. The first reason remains valid. Only the second completion has lost its cover. It now satisfies every requirement and is a witness to public possibility.

If instead the first requirement is removed while \(h=0\), the opposite completion becomes the witness. A single cached Boolean refusal would have forgotten this distinction. The two-part proof localises either edit.

## 12. A received Relay closure

Consider the conditional guarantee for a particular selected closure, capture tuple, argument domain and machine leaf. Keep the following questions at their proper scopes.

| Required claim | Possible retained evidence | A change that requires attention |
|---|---|---|
| The selected binding is the intended one | Definition, exact owner, role correspondence and shape | Rebinding or a changed capture role |
| The selected rights are currently live | Current readings for the token and every required right | Consumption or revocation through any alias |
| The admitted leaf computes the agreed value | A checked arithmetic invariant over the stated argument and capture parameters | A changed expression, load correspondence, instruction interpretation or domain |
| A return is available where promised | Completion proof under the calling and memory assumptions | A new path or missing continuation |
| Every genuine return obeys the receipt law | A cover excluding bad values, bad destinations and damage to preserved state | A change admitting a previously unexamined return |
| A fresh successor is authorised | The current renewal permission and encounter establishing its new rights | Withdrawal of the permit or an altered successor binding |

If the value proof quantifies over all admitted values of the capture slots, a new admissible value can use the same theorem. The actual load must still be related to the selected occurrence. Changing the captured expression or the meaning of a slot may invalidate the theorem itself.

A distinct machine encoding can replace a private proof while exporting the same established calling contract. The parent may stop there only if instruction identity, cost and other effects are outside its observer. An actual receipt still concerns the bytes and occurrence that were used.

A proof about a future possible response reserves no Strand. Sequential commitment must check the current authentic antecedent and spend the required rights together. A successful proof revision cannot restore a consumed invocation.

## 13. Factored proofs and minimum disclosure

There are three different objects.

1. The public answer relation, or its two evidence signs, over the authorised experiments.
2. The private factored proof that justifies those answers.
3. The conditions on revisions under which that proof continues to justify them.

The first object determines the semantic publication class. The second determines many of the costs of checking and repair. The third can reveal internal distinctions that no permitted experiment makes observable.

For instance, two private implementations may have the same refusal at every public assignment. One selected proof depends on an arithmetic inconsistency and the other on missing authority. An externally visible notification explaining exactly which private edit caused a proof to be rebuilt can distinguish the implementations.

There is no general right to infer privacy of proofs, update messages or running time from equality of public answers. If such channels are observable, include them in the contract or confine them to a trusted checker.

For finite public types, the maximal excluded regions still give a canonical description relative to the vocabulary. They can be recovered by closing a sound and complete factored cover under all covered regions and taking maximal elements. Nothing in compositional establishment requires this expansion to be stored. In particular the pair example can keep its bound index and its two local reasons per index.

## 14. What this settles

The construction needed no new geometrical role. Take the ordinary joint law and ask whether all the obligations of a judgement are covered by established reasons. Leave the circumstance open when asking about reuse. Make a reason's premises further judgements when asking about composition. Apply the appropriate extremal interpretation when the reasons recur.

| Question | Exact operation |
|---|---|
| Is the proposed cover sufficient? | Exclude an obligation with no justified reason, (1) |
| Under which revisions does this proof apply? | Keep the circumstance as a parameter of the same test, (2) |
| Can the proof cross a membrane? | Cover the inverse image of the public request, (3) |
| Which parts need attention? | Compare required and covered regions, (4)–(6) |
| Which recursive certificates survive? | Greatest valid collection or least explained loss, (7)–(8) |
| What needs a new extremal solution? | Restrict to the still open positions, (9) |
| Which changes cross the cut? | Check first and last witnesses on the requested image, (10)–(11) |
| What work can be local? | Maintenance with explicit notification and search charges, (12), or changed rows at small overlaps, §9.4 |
| Which geometric facts support an introduction? | Anchored demands, paths and closed sets, (13) |

I would retain the distinction between an established judgement and its current derivation in the mathematical contract. A reusable proof can depend on far less than the whole surrounding world. When those dependencies fail, the conclusion may have another proof. The proper unit of revision is the obligation left without justification, at its actual binding and scope.

### Conditions for a future implementation study

A convincing comparison should record the changed input observations, obligations reconsidered, selected uses reached, alternative reasons tried, residual recursive domain and delivered output. It should compare with independent fresh establishment after every edit. The following cases separate the claims.

* Change an unselected absence, replace a selected absence and add a new legal index to an exponential cover.
* Replace both operands of a shared hidden choice, then replace only one. Repeat with an already selected occurrence.
* Delete the sole inductive base, move the base across a cycle, and withdraw a premise supporting a coinductive invariant.
* Insert an edge inside a certified closed set, then an exit, then an alternative path. Compare one requested introduction with full publication.
* Keep a public law fixed while changing its private proof. Then change the requested observer and test the wider law.
* Admit a new return after proving that every earlier return was safe. The old universal argument must account for the new case.
* Start with a sound maximal exclusion, widen the true refusal region, and distinguish continuing validity from continuing maximality.

The results here establish conditional mathematical locality. They give no universal guarantee of cheap discovery, small representations, constant-time notification, minimum physical disclosure or automatic proof search over unbounded domains.

