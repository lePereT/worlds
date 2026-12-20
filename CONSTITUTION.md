# Worlds
## A mathematical constitution for the revised library

**Release candidate specification / 20 December 2026**

Worlds describes which occurrences can participate together, what they can produce and what may be concluded about a subsequent encounter. A membrane delimits a circumstance. Its surface states what an exterior may learn or use.

> A shared choice must remain the same choice for as long as a permitted use can distinguish it.

Consider a subject that chooses a private Boolean once. Its first answer can be either value. A second request must return the same value. Hiding the choice separately at each request would admit a contradiction.

This example determines the form of the mathematics. Bind the whole encounter together. Hide a witness only after its last relevant use. Where a selected subject must survive, retain the distinctions needed by its future questions.

The [implementation contract](docs/Worlds-implementation-contract.md) specifies signed contributions, the temporal cut, host authority and the distinction between open formation and establishment. A root concealed during publication cannot be supplied through the exterior because the public identities are reference-closed. Keep an unsatisfiable ground demand if a hidden root is required.

### What is primitive?

| Commitment | Role |
|---|---|
| Point, Strand, Face and Membrane | Identity, scarcity, incidence and enclosure |
| Finite reaction law | Admissible change in an exact circumstance |
| Typed readings and interpreted predicates | The mathematics contributed by the subject |
| Conjunction, existential binding, complement and least fixed point | Joint formation, observation and recursion |

The four logical forms are a sufficient basis given typed substitution and atoms. The minimality result in §7 concerns the information an observer needs. It makes no claim about the shortest syntax.

### Reading guide

Sections 1 to 5 define the geometry and its surfaces. Sections 6 to 8 establish recursive substitution, minimality and refusal. Sections 9 to 12 apply the construction to received subjects, continuing participation, revision and cost. Sections 13 and 14 give the implementation and acceptance criteria.

This revision supersedes the earlier discussion drafts where they differ. It specifies the mathematics. The [release review](REVIEW.md) records the finite implementation, verification and limits.

## 1. Occurrences and readings

### Exact geometry

A declaration extent *D* contains exact identities with four roles.

| Role | Intrinsic structure |
|---|---|
| Point | A situated identity that may provide support or be referred to. |
| Strand | A scarce occurrence with an ordered scope of references. |
| Face | An incidence with finite consuming and producing bags of Strands. |
| Membrane | A circumstance containing its immediate occupants and their situated descendants. |

Every occurrence has one immediate Membrane home except a root Membrane. Parentage forms a forest. Check every component, including any part unreachable from a nominated root. Other references may be cyclic.

A declaration includes all homes, intrinsic references, scope entries and incident Strands it requires. A supporting scope position names a Point. A passive position preserves a reference without supplying support. Order, repetition and role matter.

Write *anc* for Membrane ancestry, including a Membrane itself. The support of a Strand consists of its own ancestry and each supporting Point with its ancestry.

$$
S(s)=\mathrm{anc}(s)\cup\bigcup_{p\ \mathrm{supporting}\ s}(\{p\}\cup\mathrm{anc}(p)).
$$

### Correspondence

Existing identities are rigid. Rename fresh local binders consistently, avoiding capture. Once an identity escapes, preserve its correspondence throughout every observable use. Identified slots must agree on sort, home, references, scope and incidence. Check the forest and the reaction law after identification.

Count each Face once, even if described twice. Count distinct Faces separately and preserve bag multiplicity. An alternative identification gives an alternative circumstance requiring its own justification.

### Readings

Fix the laws and antecedent before judging a candidate. A conditional slot is declared exactly when its guard holds. Existing declarations persist through the encounter. Inactive template slots contribute no incidence.

A candidate supplies declarations, active Faces and contributed mathematical readings. Participation, successor occupancy and successor knownness follow from these data and the antecedent. They need no independent choice.

## 2. One finite reaction

### Scarcity and participation

For each Strand, total production and consumption over active Faces must each be zero or one. The antecedent occupancy is absent, vacant, live or spent. A new slot begins absent. An existing slot may have any of these readings subject to the remaining laws.

| Event or condition | Requirement |
|---|---|
| Production | New and absent, or existing and vacant. |
| Consumption | A joint producer exists or the antecedent is live. |
| Previously live or spent | Every support identity is already known. |
| Successor | Spent if consumed, otherwise live if produced, otherwise unchanged. |

Participation is the closure of active Faces, their incident Strands and successor-live Strands under homes and supporting scope. Require declaration of all participants, non-absent successor Strands and successor-known identities.

### One test for support and grounding

Draw arcs from producer to Strand and Strand to consumer. Call each strongly connected component a class. Let *K* be the set of known existing Points and Membranes, closed under ancestry. Use a logical mark *g* for grounding. Reserve the set *B₀* of all declared root Membranes in the conflict test. A demanded root must therefore be inherited by that class. Reservation alone does not give an inactive root known support.

$$
S^+(s)=S(s)\cup\{g\},\qquad K^+=K\cup B_0\cup\{g\}.
$$

For each class *C*, form its demands, inheritance and introductions. Here *f* ranges over active Faces.

$$
D_C=\bigcup_{f\in C}\left(\mathrm{anc}(f)\cup\{g\}\cup\bigcup_{s\in\mathrm{out}(f)} S^+(s)\right)
$$

$$
I_C=\bigcup_{s\to f,\ f\in C,\ s\notin C} S^+(s),\qquad J_C=D_C\setminus I_C .
$$

Require the family consisting of the reserved set and all introduction sets to be pairwise disjoint. The successor known set is

$$
K'=K\cup\bigcup_C J_C .
$$

Since *g* is known, every Face class needs an entering consumption. Following entering Strands backwards leads to a live antecedent or a strict predecessor class. Finiteness forces live ingress. Conversely a path from live ingress enters each Face class by consumption. Entry at a Strand inside that class would require a return through its unique producer outside, a contradiction.

The same descent for any inherited support ends at known ingress or its unique introduction. The mark adds no carrier. It occurs only in the support calculation.

Give the known antecedent a distinct label \(\bot\). The single relation

$$
B=\{(\bot,m):m\in K^+\}\cup\{(C,m):m\in J_C\}
$$

must have *m* as a key. Two different classes at the same mark witness a failure, including the case where one class is the antecedent. Multiple witnesses to the same pair describe a single row. The test is expressible by taking two copies, joining on the mark, excluding equal labels and projecting. A count capped at two implements the same test.

## 3. Joint formation

### Relative judgements

A context is a sequence of typed bindings. Later types may depend on earlier values. A judgement denotes a set of well-typed assignments. A reading is a typed map. Substitution takes inverse images along readings and avoids capture.

Take equality, native laws and explicitly interpreted predicates as atoms. Allow typed relation variables. Conjunction intersects predicates on the same assignment. Existential binding forgets a witness. Complement uses the complete stated type. Least fixed points bind monotone relation variables.

For a joint assignment *w*, local law *L*, child readings and retained reading *q*, formation has one form.

$$
S(b)\ \Longleftrightarrow\ \exists w.\ q(w)=b\land L(w)\land\bigwedge_i R_i(\rho_i w).
$$

A child result may determine the shape and number of later children. Include the result and its justifying premise in the same assignment. An indexed conjunction uses universal binding, obtained by complementing an existential counterexample. Disjunction follows by duality.

### Recursion

Use a fixed set of typed questions, including their proposed results and exact bindings. A tagged union accommodates mutual recursion and dependent shapes. With rule choices and premise positions fixed independently of the current approximation *X*, positive formation reads

$$
j\in F(X)\ \Longleftrightarrow\ \exists r.\ W(j,r)\land\forall i\in I(j,r).\ p(j,r,i)\in X.
$$

A rule with no premises is a base. The least solution of a monotone *F* is the intersection of all pre-fixed sets, those containing their own image. Monotonicity sends this intersection into itself and makes its image pre-fixed, proving equality.

For finite premise sets each witness over an increasing chain uses premises available together at one stage. Hence

$$
\mu F=\bigcup_{n<\omega} F^n(\varnothing).
$$

Each result has a finite justification. Depth and finite arity may be unbounded. General monotone iteration takes unions at limits and stabilises on a set, since every strict step adds an element. With *C* denoting typed complement, order reversal gives

$$
\nu F=C\big(\mu(C F C)\big).
$$

### Domain obligation

A recursive expression on a declared relation *D* must define an endomorphism of its powerset. Agreement on the values encountered during iteration can miss a defect. For a monotone body *F* the condition \(F(D)\subseteq D\) is necessary and sufficient. With independent domains and a fixed sign for each enclosing variable, take its full domain when the body is increasing in that parameter and the empty relation when it is decreasing. Check each nested binder in its own polarity. This checks the complete product of declared parameter domains. Correlations needed for a more restricted contract must be expressed in the types or the body.

## 4. What a surface forgets

Let *q* map detailed states *X* onto represented readings *B*. A larger promised type requires a separate coverage proof. Write *a* for direct image and *i* for inverse image. Adjacent operators act from right to left.

$$
aR=\{q(x)\mid x\in R\},\qquad iS=\{x\mid q(x)\in S\}.
$$

The composite *ai* is the identity on public predicates. The composite *c* below adds every state with the same reading as a state already present.

$$
c=ia,\qquad R\subseteq cR,\qquad ccR=cR .
$$

Call a predicate **saturated** if it contains whole fibres of *q*. Equivalently it is fixed by *c*.

### Two questions

**What is possible?** The answer is *aR*. Hiding a witness is sound once every remaining use factors through the retained reading. For a factor *T* independent of the hidden *h*,

$$
\exists h.\,[J(b,h)\land T(b,e)]\ \Longleftrightarrow\
(\exists h.\,J(b,h))\land T(b,e).
$$

Moving the cut earlier can change the answer. Two factors requiring opposite values of one Boolean are jointly impossible. Hiding it separately makes both factors succeed.

**What holds of the selected state?** The reading alone suffices precisely when the predicate is saturated. Write *C* for complement in the relevant type.

$$
R=iS\ \mathrm{for\ some}\ S\quad\Longleftrightarrow\quad cR=R
\quad\Longleftrightarrow\quad aR=C a(CR).
$$

Indeed *aR* records where some representative satisfies the question. The final expression on the right records where every representative does. Agreement gives the unique public predicate *S = aR*. Otherwise refine the reading, restrict the question or keep a binding to the actual member.

### Successive cuts

Direct images compose in the order of the readings. Inverse images compose in reverse order. Thus a hierarchy may retain its factors. At each cut the obligation concerns precisely the uses that remain outside it.

For example, a guard may choose a width and a subject of that width. If a caller receives both, project their joint relationship. Projecting the widths and subjects separately would permit a width from one choice to accompany a subject from another.

## 5. The membrane law

Put each guard, declaration, equation, binding, correspondence and observer where it is used. Include implementation-introduced equations. For a subtree *T*, let *U(T)* collect the coordinates it binds or uses. With required observations *O*, a sufficient ordinary interface is

$$
B_T=U(T)\cap\big(U(\overline{T})\cup O\big).
$$

Include promised future uses for a separately compiled package. Carry each shared coordinate across every intervening cut. Close exposed declarations under intrinsic dependencies. Preserve even a wholly private constraint, since it may exclude every result.

### Native crossings

Fix an admitted finite correspondence. Count each active occurrence once. Keep private names fresh and unavailable for exterior identification. Every causal crossing must meet an exposed Strand port. Apply §3 at each membrane, with its local laws and the following assembly conditions.

1. Share exact bindings, occupancy and knownness. Sum incidence contributions and combine participation contributions by union, completing the required closure.
2. Supply a representation of directed paths between ports through the actual interior. Bound junctions may represent many paths at once. Compute these independently of assumed exterior paths.
3. Take the final class equivalence on ports as a parameter. Supply demands and entering inheritance for touching classes under that equivalence. Count introductions in completed classes for shared support. Discharge wholly private support under the same parameter.

Keep all readings on one witness. Derive child equivalences from assembled paths and the parent equivalence. At the root use only actual paths.

### Finite substitution lemma

**Claim.** Under these conditions the assembled surface gives exactly the flat results on the retained coordinates.

**Proof.** Split a walk at ports. Each interior segment contributes a path and each contribution expands to a real walk. To recover complete classes inside a child, link equivalent ports in both directions. Every added link expands to a walk. Conversely mutual reachability stays within one final class, so every exterior excursion on either witnessing walk can use such a link.

Pool demands and inheritance once per final class. A consuming Strand supplies inheritance only if it remains outside that class. A return path can remove inheritance. Pooling old inheritance flags alone is unsound.

Every flat witness restricts to these contributions. Conversely assemble joint witnesses by their shared bindings, renaming private names apart. Path expansion validates the class parameters and §2 gives the flat law. Section 4 hides the remaining coordinates. A later identification of support identities can change the count. It needs a surface proved for that identification or fresh establishment.

### Representation by junctions

One bound vertex per active Face suffices initially. Record the arcs, the demands at each vertex and the conditional offers on consumption arcs. For a hidden consumed Strand with sole producer *u* and consumer *v*, replace the two arcs by one arc from *u* to *v* carrying the same offers. Walks contract and expand. A return from *v* to the Strand must pass through *u* and a return to *u* extends to that Strand. Hence an offer enters exactly the same final class after the replacement. Parallel offers combine by union after incidence has been checked.

The [release review](docs/Worlds-RC-review.md) proves a further sufficient reduction to at most three junctions when all inputs enter at one junction, all outputs leave at one junction and every junction is on a walk between them. It preserves observable results under every admitted exterior. Synthetic arcs encode obligations and have no physical incidence of their own.

## 6. One recursive surface theorem

Fix a surjective reading and the operators of §4. Let *F* be a monotone step on detailed predicates. If a public step is to agree on public inputs, its value is forced.

$$
T=aFi .
$$

The two promises of §4 differ in where saturation may be inserted.

| Promise | Exact condition on one step |
|---|---|
| Report possibilities from any detailed input | Saturating the input leaves the possible outputs unchanged. |
| Answer for a selected state on any public input | A saturated input produces a saturated output. |

$$
aF=aFc\ \Longleftrightarrow\ aF=Ta,\qquad
Fi=cFi\ \Longleftrightarrow\ Fi=iT .
$$

Each equivalence follows by substitution. Conversely either commuting equation forces the displayed formula for *T*, since *ai* is the identity.

### Transport through recursion

A commuting step carries the entire iteration across the cut whenever the map preserves the starting value and the relevant limits. In particular,

$$
aF=Ta\ \Longrightarrow\ a(\mu F)=\mu T,
$$

$$
Fi=iT\ \Longrightarrow\ \mu F=i(\mu T),\qquad \nu F=i(\nu T).
$$

**Proof.** At a successor stage apply the commuting equation. At a limit take the union from below or the intersection from above. Direct image preserves the empty set and unions. Inverse image also preserves the full set, intersections and complement. Continue to a common stabilisation stage.

Apply this proof at every allowed open parameter, from inner blocks outwards. A restricted range of approximations must contain the initial stages and be closed under the steps and required limits. These conditions establish stepwise substitution. Agreement on a final answer alone may require less.

A direct image also transports a greatest iteration when it preserves the descending limits involved and maps full to full. This includes a finite detailed domain with a surjective reading. The unrestricted infinite case fails. Give all natural numbers one reading and set \(F(S)=\{n+1\mid n\in S\}\). Direct image commutes with the public identity step. The detailed greatest fixed point is empty, while the public greatest fixed point is full. The lost witness is a common starting number for arbitrarily many decrements.

### Dependent surfaces

Index the states by circumstance and include the interface shape in the reading. Apply the theorem to the disjoint union of the fibres. Each rule must transport the same shape witness, legal requests and joint successor bindings. The proof uses no common width or depth. Finite dependent formation is the finite-height case.

## 7. The least information sufficient for reuse

Fix a set *X* of detailed states, a set of observable predicates and a set of permitted operations on predicates. Include legality of requests, all relevant parameter instances and both signs of partial answers where observed. Use tagged states for different types.

The contract here allows each operation to receive **any predicates expressible as unions of public classes**. This is the selected-state promise of §6.

### Minimality theorem

Let *B* be the smallest family of subsets of *X* containing the observations and closed under complement, arbitrary unions and all the permitted operations. It exists by intersection, since the full powerset qualifies. Define

$$
x\sim y\quad\Longleftrightarrow\quad
\forall R\in B.\ (x\in R\ \Longleftrightarrow\ y\in R).
$$

The map sending each state to its class is the coarsest reading that preserves the observations and satisfies the selected-state step condition.

**Proof.** Every member of the family is a union of classes. Conversely the class of *x* is the intersection of all family members containing *x*. Complement supplies either orientation of every distinguishing test. Arbitrary intersections follow by duality. Hence every class and every union of classes belongs to the family.

Closure under the operations now gives the second condition of §6. Any other adequate reading has a family of saturated predicates closed under the same operations, complements and unions. It therefore contains our least family. Any states it identifies agree on every member, so its reading determines this quotient uniquely on represented values.

Arbitrary unions here describe the information retained by a partition. The implementation need never enumerate them if it can establish the closure law symbolically.

### Finding it on a finite domain

Start with the partition by observations. Split classes whenever a permitted operation on unions of current classes separates two members. Every adequate partition refines the initial partition and still refines each split, by closure. At stability the partition itself is adequate. With *n* states and *k* initial classes, at most *n* minus *k* strict splits are possible.

Finding a split may be expensive. The theorem gives a minimum of observable distinctions for this contract. It promises neither a short representation nor a procedure for arbitrary infinite domains. A client asking only for a closed answer can require much less.

## 8. Refusal

Complement of a fully specified predicate is an ordinary test. A recursive call asking for evidence of refusal needs a declared interpretation. The following convention uses the same least fixed point as positive formation.

### One alternating calculation

On a complete typed set of questions, let *G(Y)* solve the positive rules when *Y* supplies admissible negative premises. Preserve the stated nesting of least and greatest blocks. Require monotonicity in *Y*, for example by using the supplied evidence positively. Write *C* for complement.

$$
A=GC,\qquad P=\mu(A^2),\qquad U=A(P),\qquad N=CU .
$$

The map *A* reverses inclusion, so its square is monotone. Establish members of *P*, refute members of *N* and leave the gap unresolved.

**Proof.** Since *P* is fixed by the square, *A(U) = P*. For any fixed point *Z* of the square, *A(Z)* is also fixed by the square. Leastness gives *P* contained in *A(Z)*. Applying *A* gives *Z* contained in *U*. Thus *U* is the greatest fixed point of the square and the two signs are disjoint.

Equivalently these are the least simultaneous evidence sets

$$
(P,N)=\mu_{(X,Y)}\big(G(Y),\ C G(CX)\big).
$$

Indeed the displayed pair is fixed. In any fixed pair the first coordinate is fixed by the square and the second is its image under the monotone map *CA*. Leastness follows. Section 6 transports both signs since inverse image preserves complement.

### Limits of refusal

Every total solution *M = A(M)* lies between *P* and *U* because it is fixed by the square. Coincidence gives a unique total solution. An unsupported self-veto leaves a gap with no total solution. Mutual veto can leave a gap with two. An inductive self-call without a base is refuted. Rewriting it as two vetoes changes its meaning.

For an existential question over settled evidence with no feedback to its alternatives, success needs one established witness. Refusal needs every alternative refuted.

$$
(P_{\exists},N_{\exists})=(aP,\ C a(CN)).
$$

Here take complements in the full declared types, including public cases with no alternatives. Such cases are refuted. An unsuccessful search alone supplies no refutation.

## 9. Applying a received subject

### What is bound?

A portable definition is a finite typed presentation of rules, formal bindings, an entry and recurrence scopes. Its constructors and atoms have agreed interpretations. A received definition cannot alter its own admission law.

A formed subject binds the selected definition to its environment and exact correspondence. Include shape and formation identity to the extent observable. These data may remain behind an opaque binding. The criterion is that all permitted uses recover the same selection.

In Relay a token may refer passively to a Root and support a Point shared with a capture Strand. The Root identifies the definition. The Point associates the formation. The exact capture and its current occupancy determine whether that occurrence can be used. Another live capture of the same definition cannot replace a spent one.

### Application is substitution

1. Open the selected binding in the standing circumstance. Require availability and the authorised correspondence.
2. Choose an entry rule. Instantiate its parameters, environment and exact ports together. Rename only bound private names.
3. Form the premises by §3. A received call uses this rule on its selected argument. A returned subject keeps its dependent binding.
4. Cut to the promised results, observations and successor. Preserve every binding needed by a later use.

For a returned subject *h* used in a subsequent encounter, let *Z(h)* be its input type. For an authorised caller selection *z*, composition gives

$$
\exists h,s'.\ \mathrm{Apply}(s,f,x,h,s')\land\mathrm{Apply}(s',h,z(h),y,s'').
$$

The choice *z(h)* lies in *Z(h)* and may depend only on what the caller can observe. A delay between calls requires preservation of the joint binding of *h* and the successor. Actions belonging to one encounter instead share one reaction.

### Unfolding law

Every application witness chooses precisely an entry and an instantiated tuple of its body. Conversely that tuple reconstructs the application with its original binding. This proves equality with the outstanding premises fixed. Section 6 carries the equality through recursion.

The argument requires access to the body or an established substitute covering the intended use. A missing definition leaves an obligation open.

## 10. Continuing participation

### Which choices are promised?

Fix a nonempty set of standing antecedents, permission *P*, authorised challenges *E* and the complete receipt relation *L*. Establish permission coverage for every required antecedent. For each required permitted pair establish

$$
\forall e\in E(a,u).\ \exists r.\ L(a,u,e,r).
$$

Justify the challenge domain and its nonemptiness where a response is promised. A guarantee about every receipt requires a separate universal check. Define completion independently of the guarantee. For a machine realisation check the value, preserved registers and other effects at every genuine return.

With only observation *o*, a controller must use one control for the whole nonempty set of possible antecedents consistent with that observation and the authorised history.

$$
\exists u.\ \forall a\in K_o.\ P(a,u)\land\mathrm{Required}(a,u).
$$

Update the possible states with all genuine successors consistent with the next observation. A controller cannot choose by an unobserved distinction.

### Genuine progress

Write *V(X)* for states admitting a permitted visible response into *X*, and *S(X)* for a silent step into *X*. Each step requires a finite grounded encounter. The states admitting infinitely many visible responses with finite intervening work are

$$
\nu X.\,\mu Y.\,[V(X)\cup S(Y)] .
$$

The inner solution supplies finite work ending in a response. The outer solution repeats the obligation on that response’s actual successor. Conversely the states on any such run form a post-fixed set for the outer operation. Successive witness selection uses dependent choice or an explicit strategy.

A silent loop alone fails. A subject able both to respond and to diverge silently may pass. Universal progress and fairness need their own conditions.

### Actual development

Assess preference on the complete coalition in the same pre-choice circumstance. A fallback cannot first spend a resource to justify its own priority. Commitment requires a current authentic antecedent, permission and exclusive use of scarce occurrences. A proof of possibility reserves nothing. Atomic effects across independent hosts require a separate account.

## 11. Establishment and revision

### What has been established?

To prove inclusion exclude a member of the first relation outside the second. For exact replacement prove both directions under the same assumptions. Compare both signs of partial answers. Inside recursion check the open parameters required by §6. Include a genuine witness wherever success is intended.

| Claim | Sufficient evidence |
|---|---|
| All inductive results lie in a proposed set | Show that the set is pre-fixed. |
| All its members are inductively obtainable | Give each member a rule whose premises in the set have strictly smaller well-founded rank. |
| Every member can continue | Give a genuine response into the set under the specified choices. |
| No other member can continue | Prove exclusion by the dual least solution. |

A certificate records the interpretation, hypotheses, signature, correspondence and precise conclusion. A sound checker must establish the claim before installation. Correctness and the cost of reuse are separate decisions.

### Eliminating private recursion

Divide a simultaneous least block into exterior equations *A* and private equations *B*. Both signs of §8 may occur in each tuple. For monotone equations the joint least solution is given by

$$
h_e=\mu h.\,B(e,h),\qquad e^*=\mu e.\,A(e,h_e),\qquad (e,h)=(e^*,h_{e^*}).
$$

**Proof.** The private solution is monotone in its parameter by leastness. The resulting pair is fixed. For any joint pre-fixed pair *(a,b)* the private solution at *a* lies inside *b*, so *a* is pre-fixed for the exterior equation. Leastness in the exterior and monotonicity in the interior give the claim. Reverse the order for a simultaneous greatest block. Preserve nesting across unlike blocks.

### Revision

Publish the private solution as a relationship over the exterior parameters it uses. A cached value at one parameter cannot stand for the family. Track the dependencies of the proof, including assumptions used in exclusions and the range of alternatives.

After deletion of the only base rule an old answer may remain fixed and cease to be least. Restore the required extremal solution for each affected block. Reuse an unchanged conclusion only within its established domain.

## 12. Two limits on compression

### A chain of arbitrary length

Connect *n* active Faces in a chain between distinct boundary Strands, with *n* positive. Each Face produces a private side Strand supporting the same fresh Point *k*. No connecting Strand carries *k*. Give the first Face an additional live ingress. All occurrences share a known home. Only the two endpoints connect to the exterior.

Without an exterior return path the Faces occupy separate demanding classes. With a return path all occupy one class. None inherits *k*. For endpoint equivalence *H*, the number of classes introducing *k*, saturated at two, is

$$
t=\min(n,2),\qquad Q(H,t)=1\ \mathrm{if}\ H,\quad Q(H,t)=t\ \mathrm{otherwise}.
$$

A single Face starts at one. Appending a Face sets *t* to two. Thus the same two cases suffice at every length, provided the side outputs remain private, allocation is available and the observer has no further length-dependent test.

A live boundary input without return distinguishes one Face from two. A returning Face consuming the output and producing the input makes every length possible, grounded by the additional ingress. Remove that ingress and the closed cycle fails. Closing the introduction test before learning the return path loses valid solutions.

### A family of independent rights

Give *n* selectable captures a common definition, distinct owners and one independently spendable right each. Every live subset can arise by spending its complement. Two different subsets disagree on the legality of a singleton request.

$$
\mathrm{distinguishable\ states}\ \geq 2^n,\qquad
\mathrm{fixed\ length\ bits}\ \geq n .
$$

With fixed bindings and values the live set attains the bound. External storage changes the location of the information. It cannot remove the distinctions.

### Why the two tests in §6 are independent

Give two states *x* and *y* one public reading. A constant operation returning only *x* reports the same possibility for every input. It fails the selected-state test because its output separates *x* from *y*.

Now return both states if the input contains *x*, and neither otherwise. Every output is saturated. Yet the singleton inputs have the same public image and yield different public outputs. Both operations are monotone.

Preserve a factored surface wherever its joint relation is exact. A path matrix is one possible representation. Measure the information retained, the cost of finding it and the cost of checking it separately.

## 13. The small implementation

### Reference semantics

Validate typed bindings, correspondence, declaration closure and recurrence scopes. Form one joint relation. Publish the permitted observations, open parameters and continuing bindings. Check any replacement before use and record its dependencies.

For a finite closed domain with effective steps, use sets of positions. Iterate least blocks from empty and greatest blocks from full. Recompute inner blocks at changed parameters. A least iteration on *m* Boolean positions has at most *m* strict increases. This bounds outer changes only.

For an infinite domain retain symbolic bindings and equations. Accept checked arguments such as §11 or return the remaining obligation. Distinguish malformed input, missing premises, incomplete search, proved indeterminacy, refutation and success. A depth limit bounds work only.

### Required comparisons

Compare every proposed optimisation with the flat law on the same domain. Check inhabited cases as well as intended exclusions.

| Challenge | Required observation |
|---|---|
| Add an empty child where local mathematics disables a Face | The Face still cannot produce. The live antecedent remains possible. |
| Observe a Point guarded by a private false condition | Absence is possible. Declaration is impossible. |
| Expose a referenced Point or name a carrier “observer” | Close all references. Keep observer and carrier distinct. Observation grants no merging right. |
| Supply a disconnected home cycle, undeclared reading or incompatible port | Reject before evaluation. Cyclic passive references remain admissible. |
| Change a required private slot to false, then a sibling scope role | Reused and fresh answers agree, including refusal. Reconsider every affected imported shape. |
| Install a proved replacement, then offer a false one | Verify the parent used the first and preserved the open relation. Reject the second. |
| Delete the sole base of an inductive cycle | Retract unsupported answers. Distinguish self-call, self-veto and a productive loop. |
| Move a rendezvous receiver across branches | Order cannot affect preference. Removing the receiver can affect refusal. |
| Return the right value with a damaged preserved register | Reject the guarantee. A pending restoration is incomplete. |
| Ask twice for a shared Boolean | Opposite answers require two independent choices. |

## 14. Combined release criterion

### One received service

An independently compiled factory returns a positive width *m* and a service accepting a tuple of exactly *m* arguments. The caller learns the width on receipt. Each successful application consumes the selected token and capture, produces a visible response and returns a fresh bound successor of the same width. Assume inherited support and sufficient fresh names.

One provider renews indefinitely. Another chooses a private natural number *n* once. For every valid input the visible steps, suppressing fresh names, are

$$
R_m\longrightarrow R_m,\qquad D_{m,n+1}\longrightarrow D_{m,n},\qquad D_{m,0}\ \mathrm{has\ no\ step}.
$$

The caller has no catalogue of bodies and cannot inspect the count.

### Required argument

The renewable states are post-fixed under a genuine response. At zero no countdown response exists. If a countdown of length *n* supplies exactly *n* responses, the state with initial count one greater supplies exactly one more. Induction excludes sustained service for every finite countdown.

At a given width one refusal therefore covers the countdown family for the closed question of sustained service. Repeated use distinguishes any two counts by requesting one more response than the smaller count. Merging all counts into one state admits a spurious loop. The binding required by §7 depends on the promised use.

### Acceptance

1. Permit a rival only on refutation of sustained service. Subject to its other obligations it is eligible against every countdown and ineligible against renewal. Change the question to immediate response and only zero permits fallback.
2. Introduce mutual veto without a base. Require the unresolved answer. Give two captures one Root and spend the selected capture. The other owner cannot discharge the call.
3. Install an independently established replacement. Revise a private rule and then a shared declaration. Compare with fresh formation after each change.

Require a proof for arbitrary width and countdown length. A finite catalogue of runs cannot establish this result.

The partial interpretation of refusal is a design choice. The arguments assume valid bindings, interpreted atoms and complete declared domains. They supply neither general proof discovery nor host commitment. The implementation evidence and its scope are recorded separately in the release review.
