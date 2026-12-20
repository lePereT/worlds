# Worlds
## A mathematical account of the four carriers and their surfaces

**Worlds 0.7.0 / 20 December 2026**

Worlds describes which occurrences can participate together, what they can produce and what may be concluded about a subsequent encounter. A membrane delimits a circumstance. Its surface states what an exterior may learn or use.

> A shared choice must remain the same choice for as long as a permitted use can distinguish it.

Consider a subject that chooses a private Boolean once. Its first answer can be either value. A second request must return the same value. Hiding the choice separately at each request would admit a contradiction.

This example determines the form of the mathematics. Bind the whole encounter together. Hide a witness only after its last relevant use. Where a selected subject must survive, retain the distinctions needed by its future questions.

The [public contract](API.md) specifies signed contributions, the temporal cut, host authority and the distinction between open formation and establishment. A root concealed during publication cannot be supplied through the exterior because the public identities are reference-closed. Keep an unsatisfiable ground demand if a hidden root is required.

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

This revision supersedes the earlier discussion drafts where they differ. It specifies the mathematics. Part II derives the laws of open composition. The [verification record](VERIFICATION.md) states the finite limits of this implementation.

## Part I. Geometry, equations and succession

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

The implementation also uses a reduction to at most three junctions when all inputs enter at one junction, all outputs leave at one junction and every junction is on a walk between them. It preserves observable results under every admitted exterior. Synthetic arcs encode obligations and have no physical incidence of their own.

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

## Part II. Open composition and outstanding obligations

> Keep the judgement of the whole relative to the contribution still to come.

An open subject can be assembled from pieces none of which can participate alone. The same subject may admit an encounter today, lose it when a further Face is made active, and admit a different encounter after a later contribution. A Boolean attached to the subject cannot describe this behaviour.

The proposed construction is **the inverse image of a judgement under insertion of a subject**. It uses the same substitution already required for a relative surface. What changes is which argument we leave free. An exterior contribution can itself be a mathematical parameter.

These are semantic laws. The release checks the stated finite examples in tests/open.lua and speculations. The general argument allows contributions beyond the decidable fragment of the library.

## 1. A Strand, two integers and the whole difficulty

Take a newly declared Strand with a fixed identity. Its support, grounding and all other conditions are adequately supplied for the choices considered. Faces are distinct, fixed and active. Let $p,c$ count local producers and consumers, and $u,v$ count those still supplied by the exterior. Write $P=p+u$ and $C=c+v$.

The complete admissible counts are

$$
V=\{(0,0),(1,0),(1,1)\}.
$$

Scarcity bounds each count by one. Consumption of a new Strand requires joint production. Unconsumed output may survive. The outstanding condition is

$$
O_{p,c}=\{(u,v)\in\mathbb N^2\mid (p+u,c+v)\in V\}.
$$

| Already present | Permitted remaining counts | Close now |
|---|---|---|
| Nothing | $(0,0),(1,0),(1,1)$ | Yes |
| Consumer | $(1,0)$ | No |
| Producer | $(0,0),(0,1)$ | Yes |
| Both | $(0,0)$ | Yes |
| Two consumers | None | No |

The consumer's outstanding obligation includes both **supply one producer** and **supply no further consumer**. The completed pair has no outstanding demand for production, yet still imposes a restriction on every future use of this Strand.

There are three different objects here. An empty set of permitted contributions expresses impossibility. A singleton containing the empty contribution permits exactly that remaining incidence. The full exterior domain imposes no restriction. Replacing any two of these by the same representation loses an observable distinction.

Intersecting the consumer's and the producer's outstanding conditions gives the empty set. Their actual composition succeeds. Each condition was written relative to *everything outside its own piece*. The other piece changes that argument. After inserting the producer in the consumer's remainder, the condition on the *new* exterior is $(1+u,v)=(1,0)$. This has the single solution $(0,0)$, just as the combined row requires.

## 2. One construction

Fix the interpretation, antecedent, actual rigid bindings, permitted additions, question and observation. Collect these assumptions in $\Gamma$. Keep a distinction between a permitted **attempt** and a successful one. For example, trying to consume twice is a well-typed attempt with a negative judgement. Excluding failing attempts when defining the question would make refusal circular.

Let $A\oplus B$ assemble descriptions at an agreed correspondence. Assume the empty description $0$ and associative assembly up to consistent renaming of private binders. Where order carries no meaning, assume exchange as well. These assumptions concern assembly. The operation need not produce a successful encounter.

A description may contain unresolved references with typed requirements. It must retain all the information needed to check those requirements later. Use common names for intended identifications, separate names for independent occurrences and explicit binders for private ones. A repeated reference to one Face denotes one occurrence. Two fresh applications of the same template may contribute two. Repetition in an input bag counts.

Let $J$ be the judgement of a completed description. It may itself be a relation on an observation $b$, an implementation decision $d$ or a dependent family of both. For an exterior $E$ define

$$
\boxed{\quad (\partial_A J)(E,b,d)=J(A\oplus E,b,d).\quad} \tag{1}
$$

Suppress any unused arguments. The symbol $\partial_A$ denotes substitution of the existing part. In a typed setting, use the map which inserts $A$ into an admitted context, transporting its readings and correspondence. The formula is just inverse image along that map.

This leaves the **whole remaining exterior** free. It can include geometry, evidence, requests, later bindings, observations and changes that the undertaking explicitly permits. It need not be presented as a list of missing objects. In particular, it can describe relationships among future choices.

### The composition theorem

For a final exterior $E$,

$$
\begin{aligned}
(\partial_B(\partial_A J))(E)
&=(\partial_A J)(B\oplus E)\\
&=J(A\oplus(B\oplus E))\\
&=J((A\oplus B)\oplus E).
\end{aligned}
$$

Thus

$$
\partial_0 J=J,\qquad
\partial_{A\oplus B}J=\partial_B(\partial_A J). \tag{2}
$$

Every grouping of the same assembly yields the same answer. Independent reorderings do too under exchange. In a dependent assembly each grouping must describe the same legal substitutions, with earlier indices still available where later types use them. An ordered protocol retains its order in the description. Exchange of declarations does not exchange the physical events they describe.

No step in this proof invokes $J(A)$ or $J(B)$. A fold over a thousand pieces need never close any prefix. The empty assembly contributes no conditions of its own. Its residual is the original question, which need not be true on the empty encounter.

### Why this construction is forced

Suppose a representation $r(A)$ supports an update $u(r(A),B)=r(A\oplus B)$ and a closing observation $c(r(A))=J(A)$, with the same placement conventions. Then

$$
(\partial_A J)(E)=c(u(r(A),E)).
$$

So every adequate representation already determines (1). Conversely the residual itself supports update by substitution and closure by evaluation at $0$. For an explicit seal, $J(A)$ here means the specified sealed judgement of $A$. The same proof applies componentwise to many promised questions. This gives a minimality argument independent of any particular storage format.

### The exact obligation

For an ordinary settled proposition write $O_A=\{E\mid J(A\oplus E)\}$. Suppose another party promises that its contribution will belong to $P$. Then

$$
\big(\forall E\in P\;\; J(A\oplus E)\big)
\quad\Longleftrightarrow\quad P\subseteq O_A. \tag{3}
$$

Consequently $O_A$ is the **weakest sufficient assumption on the exterior**, in the sense of admitting the largest set of exteriors. It is also necessary for every successful completion. The result follows in both directions by reading (1). In this statement the permitted range is fixed and each assessment is relative to it. A narrower offer can be easier to establish. An empty promise authorises no actual call.

This gives a precise role to a user-supplied theorem. It can establish an inclusion in (3) without exhibiting every member of either side. The receiver must still accept its interpretation, scope and grounds.

## 3. Closing, possibility and impossibility

Let $D_A$ be the declared set of exterior attempts for the question. Let $E_0$ denote a specified closing contribution, often $0$. It may include an explicit decision to seal an offer set or to make a final occupancy observation. Asking the following questions changes the quantifier over one relation.

| Question | Settled test |
|---|---|
| Does this closing work? | $E_0\in O_A$ |
| Can an admitted exterior work? | $D_A\cap O_A\ne\varnothing$ |
| Is this closing unsuccessful but repairable by addition? | $E_0\notin O_A$ and $D_A\cap O_A\ne\varnothing$ |
| Is success impossible throughout this scope? | $D_A\cap O_A=\varnothing$ |
| Is success guaranteed throughout this scope? | $D_A\subseteq O_A$ |
| Can a later addition spoil success? | $E_0\in O_A$ and $D_A\setminus O_A\ne\varnothing$ |

An empty $D_A$ yields no possible success and makes universal statements vacuous. Report that there is no admitted exterior if relevant. Do not turn this into either a live witness or evidence of a contradiction in the geometry.

**Outstanding** is best reserved for the remaining condition itself. A current success may still impose an outstanding prohibition. A current failure may admit alternatives that share no single missing object. A solver which has yet to settle the condition is in a different situation again.

### Persistence of established impossibility

A permitted extension $B$ must satisfy the following condition if an earlier exclusion is to survive automatically.

$$
\{B\oplus E\mid E\in D_{A\oplus B}\}\subseteq D_A. \tag{4}
$$

Under (4), impossibility for $A$ implies impossibility for $A\oplus B$. Otherwise a successful $E$ at the latter boundary would give a successful $B\oplus E$ at the former by (2). A universal guarantee persists for precisely the same reason. For arbitrary tests the inclusion is also necessary for this general transfer rule. A newly available exterior outside the former domain can be singled out as the sole success by a sufficiently expressive test.

The fact that validity *now* is non-monotone is compatible with persistence of these scoped theorems. Closure now tests a different point after every addition. The universal statements quantify over the entire previously admitted range.

A claim established for a sealed catalogue cannot automatically exclude a new supplier. Changing an interpretation, withdrawing an assumption, replacing a fixed Face or admitting a new authority may change the range or the judgement itself. Such changes require transport or re-establishment. They are ordinary additions only when their effects were already parameters of the old undertaking.

## 4. Evidence is a separate axis

For the same question take $J^+$ and $J^-$ to be the positive and negative regions justified under the chosen interpretation. Apply (1) to each. Write $P_A$ and $N_A$ for their residual regions, restricted to $D_A$. In consistent evidence they are disjoint. A gap is allowed.

For an exterior existence question, the inherited evidence rule is

$$
\text{positive if }P_A\ne\varnothing,\qquad
\text{negative if }D_A\subseteq N_A. \tag{5}
$$

For a universal guarantee, require all of $D_A$ positive, or one refuted member for a negative answer. A checked general argument can establish coverage without a finite search. These are the direct rules for lifting the signs. A stronger joint argument can also establish a quantified statement when the separate local bounds lose correlations.

The following cases differ.

- One closing is refuted and a different exterior is established. Repair by addition is demonstrated.
- One closing is refuted and no other exterior has been examined. Only the closing has been refuted.
- Every admitted exterior is refuted by a joint argument. Impossibility is established.
- There is no admitted derivation of either sign, as can happen with mutual veto. Preserve the gap.
- A search was interrupted. Its resource limit identifies a computational boundary.
- The same premise is established and refuted on an overlapping binding. Report conflict in the affected scope. No arbitrary claim follows from it.

For example, failure to find any positive reply under an unknown permission is insufficient for fallback. A closed set of replies and a refutation covering each reply can justify fallback. A complete proof that the response law is unsatisfiable can do so even with an open catalogue if it quantifies over every allowed future supplier.

The distinction matters twice. There may be uncertainty about which exterior will arrive, and uncertainty in our evidence about a fully specified exterior. An unresolved proposition alone carries no promise that any later party will resolve it.

## 5. How open pieces meet using ordinary relations

Equation (1) gives a semantics. It would be uneconomical to tabulate all exteriors. There are two useful ways to present the same calculation.

### A common completed assignment

Let $w$ describe a whole attempted assembly. Record the occurrences, their placements, all incidence, any unused exterior positions and the relevant mathematical readings. Include exact provenance where it distinguishes sharing from independent use. A fragment contributes a predicate $H_i(w)$ requiring its share of this *same* assembly. Include the chosen embeddings in $w$ and require their joint consistency. No unaccounted producer, permission, decision or proof may appear at closure.

For an existential observation $b$ the answer can be written

$$
\exists w.\;
T_\Gamma(w,E,b)
\land L_\Gamma(w,b)
\land \bigwedge_i H_i(w). \tag{6}
$$

$T_\Gamma$ accounts for the complete domain and correspondence, including the exact exterior $E$. $L_\Gamma$ states the completed law. Other orders of choice or evidence use their prescribed quantifiers. The existential form only describes the possibility question.

Now conjunction is sound. The predicates concern a common completed assignment. The earlier error intersected two predicates on **different remainders**. This explains why ordinary relational factors are adequate even though pointwise intersection of outstanding conditions fails.

Take several parties supplying possible replies. Each contributes a relation of offers with its provenance. For a sealed assembly, form the union of all those offers. Other parties constrain the same reply by conjunction. A coverage question is

$$
\forall x\in X\;\exists a.\quad
\left(\bigvee_i \mathrm{Offer}_i(x,a)\right)
\land\bigwedge_j \mathrm{Law}_j(x,a).
$$

An open catalogue retains an exterior offer relation in the disjunction. Sealing it to empty is an observation at a declared boundary. A requirement that two requests share a decision adds a common decision coordinate. Neither the order of arrival nor the common spelling of a Lua field can determine these operations.

### A factored account of contribution

Often $w$ need contain only a summary for each part. Suppose part $A$ contributes a relation $F_A(x,a)$ on shared readings $x$ and a contribution $a$. If the summary operation $\diamond$ accounts exactly for joint contributions, form

$$
F_{A\oplus B}(x,t)
\iff
\exists a,b.\;
F_A(x,a)\land F_B(x,b)\land(t=a\diamond b). \tag{7}
$$

Then apply the common final law to $t$ and the exterior summary. The operation is associative when $\diamond$ is associative on the admitted bindings, including its definedness, and private choices are fresh apart. Both bracketings expand to the same joint assignment. Retain every correlated choice in $x$ until its last use.

Counts add for distinct active incidences, sets of offers unite, and identities are reconciled by exact correspondence. Use counts saturated at two where the only relevant distinction is zero, one or excess. A complete labelled fragment with explicit bindings always provides the uncompressed description in this model. Any reduction requires a substitution argument. No universal compact summary follows just from (1).

### Finite exclusion and discovery

Let $p$ fix some of the exterior's coordinates. Write $[p]$ for the exteriors agreeing with those readings. One exclusion is the proof

$$
D_A\cap[p]\cap O_A=\varnothing. \tag{8}
$$

A failure involving every compatible implementation choice discharges this obligation. One failed implementation generally does not. With finitely many fixed literals and an exact decision procedure, remove a literal while the failure persists. Once its removal admits a witness, that witness survives all subsequent weakening. The result is inclusion-minimal. A signed proof requires negative coverage of the restricted region.

In particular (8) with the empty partial assignment is established impossibility of the whole design space. This is the same calculation used for discovering retained bindings. An optimal completion additionally needs a witness and exclusion of all cheaper completions under the same cost law.

## 6. What a membrane may forget

### The exact criterion

At a common typed interface let $\mathcal T$ contain all future experiments the undertaking permits. Include completion, questions at both signs, observations of dependent results and any later re-entry that the promise allows. Include definedness of the placement if it is observable. Define

$$
A\equiv B\quad\Longleftrightarrow\quad
\forall T\in\mathcal T,\quad T[A]=T[B].
\tag{9}
$$

For simple exterior tests this is equality of residuals for every promised question. For services a test can include a strategy, a sequence of uses, inspection of a surviving alias or an observable physical effect. Use the same rigid exterior in both trials, allowing renaming only of genuinely private identities.

**Substitution and minimality.** Suppose the tests are closed under prefixing each permitted assembly operation. If $A\equiv B$, then $A\oplus C\equiv B\oplus C$ since each test of the latter is a permitted prefixed test of the former. The same argument applies in any allowed position. Composition on equivalence classes is therefore well-defined. If only some positions are permitted, require this closure precisely there.

Every sufficient deterministic publication assigns different readings to distinguishable subjects. Otherwise an exterior distinguishing them would need two answers from the same reading. Consequently any such publication determines the class (9) on represented values. Publishing the class itself is semantically sufficient because all permitted observations agree there.

This is the least distinction required by the specified tests. It does not yield a computable classification in general, a smallest byte encoding or a minimum-state controller with history. For an interface with a disclosure restriction the full residual might itself reveal too much. Restrict the undertaking, provide an authorised means of acting or decline the cut.

### The one-Strand quotient

In §1 allow all additional non-negative counts, observing only final validity. The four non-empty residuals in the table differ, and every already excessive count has the same empty residual. There are exactly **five** distinguishable classes. Each pair of different sets has a separating exterior. This proves the lower bound and supplies a representation attaining it.

The three presently successful rows alone need three distinct meanings. The two presently unsuccessful rows also differ. No labelling by *valid*, *pending* and *impossible* can support even this very small composition on its own.

### A usable local rule

For a relation $F(x,h)$ and an outside condition $G(x,e)$,

$$
\exists h.\big(F(x,h)\land G(x,e)\big)
\iff
(\exists h.F(x,h))\land G(x,e).
$$

This justifies local elimination once $h$ is outside every remaining use and the quantifier order permits it. A private contradiction still eliminates the corresponding boundary row. If a later observer can use $h$ through an alias, history, cost, strategy or proof check, it is still a dependency. If both the shape and the value depend on it, project their joint relation.

There is an important consequence for open formation. **Last use cannot be inferred solely from the prefix.** Either a scope has already ruled out future reference, or a sufficient representation has to preserve what that reference could distinguish. An unqualified promise to accept arbitrary later references to old private names prevents general erasure.

## 7. Retained decisions and continuing use

Suppose an exterior $e$ is to be encountered after a decision. At that point the party sees only $q(e)$. Let $A(e,d)$ stand for the completed success relation, including interpretation of exact retained references. The permitted decisions on reading $v$ are

$$
K(v,d)\iff \forall e\in D,\quad q(e)=v\Longrightarrow A(e,d).
\tag{10}
$$

An implementable choice from each required fibre gives a service. Conversely, any deterministic service using those readings must make a choice in that intersection. With distributed decisions, constrain each component to depend only on its own observation and test all components together.

For a caller's bit $t$ and a required lane $d=t$, both complete caller cases are satisfiable. An early single lane is impossible. A retained rule with access to $t$ on invocation works. Thus the same open subject can be universally covered, impossible to serve by an early selection, and implementable by a deferred selection. The promise decides which question to ask.

For a continuing service include a relation between detailed circumstances and retained bindings, along with admissible actions and updates, in the same joint assignment. Require each allowed outcome to preserve that relation. If rounds may contain silent steps, include the relevant progress condition. A finite strictly descending rank on every possible silent step and absence of reachable dead ends suffice for repeated response without fairness in the finite adversarial graph model. A bare cycle is insufficient.

The tests in (9) must then preserve continuing behaviour. A representation using overlapping sets of possible circumstances can exploit history. Distinct deterministic residuals for a state alone do not supply a lower bound for that more permissive representation unless a unique label for each current detailed state is required.

### Recursion and negative dependence

Insertion may occur inside an equation. Keep the recursive parameters open until the declared binder is interpreted. For positive least fixed points one may establish a result by a well-founded derivation. For greatest fixed points exhibit a post-fixed relation with the promised genuine steps. A least self-dependency without a base gives no positive result. A new base can change that result if the rule set remained open.

For the admitted mutual-veto interpretation of Worlds, two negative dependencies without further grounds can remain unresolved. Closing the syntax does not make their signs complete. Residuation applies to each resulting sign. It supplies no rule for changing the recursion discipline.

For replacement within recursive bodies, require equivalence for the relevant valuations of the free recursion variables, with domains and polarity preserved. Pointwise equality of the resulting operators on the same domain gives equality of their fixed points. A match at the final solution of one surrounding equation is weaker.

## 8. Hostile examples

### A. A ring which needs its last piece

Let $n\ge2$. Declare a root Membrane $m$, a fresh Point $p$, a live seed Strand and new Strands $x_1,\ldots,x_n$ with home $m$. The seed carries the root support and does not support $p$. The seed is the only initially live Strand. Each $F_i$ consumes $x_{i-1}$ and produces $x_i$, with $x_0=x_n$. Face $F_1$ also consumes the seed. Faces $F_1,F_2$ each produce a separate private Strand supporting the same $p$. All other relevant scopes are empty. The root is known. No other producers, prior link occupancies or sources of support are allowed.

Any non-empty proper subset of active Faces has an active Face with inactive predecessor. Its incoming link is new and has no joint producer. The encounter fails. With all Faces present, every link has exactly one producer and one consumer. The circuit forms one mutual reaction class. The seed enters from outside it, supplying grounding and root support. The class introduces $p$ once. The completed reaction succeeds and consumes the seed.

For a more demanding variation remove the seed incidence itself, leaving the root known. Scarcity and joint production on the ring still hold. The class now has no entering Strand to supply grounding. The reaction fails. Knownness alone cannot supply this obligation. This is stronger than leaving a mandatory seed input unfilled.

### B. Exactly how much must an open ring remember?

Fix the preceding geometry and live seed. Let each contribution activate a set of *named, already declared* Faces. Activation of the same occurrence is idempotent in this experiment. Assembly is union. Require success **and consumption of the seed**, ruling out an idle empty encounter. For $I=\{1,\ldots,n\}$,

$$
O_S=\{T\subseteq I\mid S\cup T=I\}.
$$

There are exactly $2^n$ distinct residuals. Given $i\in S\setminus S'$, choose $T=I\setminus S$. This completes $S$ and leaves $i$ missing from $S'$. Exchange the sets if necessary. An $n$-bit mask attains the information bound for fixed-length binary representations. In particular a count of the missing Faces loses necessary information even though it gives the right answer about closure now.

Adding a set $B$ removes exactly those names from the missing set. Storing a list of all successful exteriors could require exponentially many rows for a single prefix. The mask and the substitution law give the whole behaviour without that list.

This is a precise example of why the number of distinct meanings, the size of one representation and the effort of discovery are different quantities. The lower bound uses arbitrary named future activations. An interface promising only a restricted continuation may admit a smaller representation.

### C. The last piece can repair support without supplying the Point

Consider two arms, each with a separately live feed and an input Strand. Each arm requires the same Point on a new supporting output. The Point is already known. One feed carries its support and the other does not. Neither ordinary input carries it. Both feeds carry the root.

With no return links and live ordinary inputs, the two arm classes are separate. One cannot inherit the required Point and cannot introduce an already known Point. Use two cross returns to connect each arm's output to the other's input, now supplied jointly in place of the live ordinary inputs. Both arms are in one class and the supporting feed enters that class. Both demands are met. No new source of the Point was added.

These are two exteriors with the indicated input conditions. Changing an authenticated live input to a newly produced one by simple addition would violate scarcity. A valid open description keeps the relevant occupancy and routing choices correlated until the exterior is fixed.

An obligation list saying “obtain a second supporting feed” would be too strong. The actual condition permits a change in which demands have to be met together.

### D. Adding one fragment can rule out every further completion

Return to the ring. Add a distinct, unconditionally active Face consuming the same seed as $F_1$, with both consumers fixed. Any extension preserving those incidences has at least two consumers. The empty residual follows from a local inequality, with no inspection of possible future paths.

If a guard can still deactivate one of the consumers, the same inequality excludes only the region in which both guards hold. If the promised question changes to a different possible use, transfer of the earlier impossibility requires a new argument.

### E. Two individually affordable promises may have no joint implementation

Four sites in a path agree on adjacent answers when a private bit is zero and disagree when it is one. Write $d_i$ for whether the answer of site $i$ changes between the two circumstances. Then

$$
d_A=d_C,\qquad d_B=d_D,\qquad d_A\ne d_D.
$$

Forgetting at a site forces its $d_i$ to zero. Either endpoint can forget alone. Having both forget is impossible. A direct negative proof needs no enumeration of the remaining choices. With unit costs at the middle and cost four at each end, the cheapest sufficient choices cost five. The two possible orientations attain the bound.

Crucially a remaining contribution can still add a **permitted observation** only if the original vocabulary allowed it. Adding private communication to the game changes the earlier impossibility theorem.

### F. Repeated use after erasure

A factory returns a width and a selected service. With a private finite countdown $k$, immediate service is possible exactly when $k>0$, while indefinite service is impossible for every finite $k$. Induct on $k$ using the mandated decrease after each response. A renewable service has a post-fixed relation supplying another genuine response for every permitted request, under the stated authority assumptions.

If the only remaining question is refusal of indefinite service, all finite countdowns can share the negative answer. If repeated requests are allowed, two different counts are distinguished by one more call than the smaller count. A promise of new refuelling would change the exterior domain. A sibling owner with the same definition is outside the admitted correspondence for the selected capture.

Thus the same construction accounts for the earlier combined criterion. A published proof of impossibility can be much smaller than a usable successor. Neither creates a live right.

## 9. Establishment, revision and the release boundary

An established answer should identify the scoped question, its binding, the admitted exterior family, the quantifiers, the promised conclusion and the premises actually used. These logical requirements can be shared by reference. There is no need to retain the entire original term when a smaller checked remainder suffices.

Three important forms of reuse follow.

1. **A chosen witness** survives where that very witness still satisfies the common law.
2. **Existence** survives where some witness is available. A new witness may be required.
3. **Exclusion** survives under (4) with the same interpretation, or under a separate proof covering the revised circumstances. A former optimum additionally requires the cheaper region still to be excluded.

An edit of the actual authority or evidence must be reported even if no surface syntax changes. A successful earlier encounter does not license replay. An inconclusive physical result needs host reconciliation.

### What I would require of the release

- **Formation** accumulates an immutable typed description. Forward references can carry outstanding sort requirements. Invalid arity and malformed syntax are construction errors. A well-formed contradictory branch has a mathematical answer and may be guarded away.
- **Publication** preserves all the tests promised at its boundary. If the proposed compact form is inadequate, retain sufficient detail where permitted or decline that cut. An internally open description and a separately usable erased publication have different burdens of proof.
- **Establishment** states how the exterior is closed or quantified. It may use any accepted proof of the residual condition. Existence, coverage, uniform selection and continuing service have different quantifiers.
- **Continuation** checks the expected bound question and the continued validity of its evidence. Commitment additionally checks current actual authority.

For finite validation, compare all exterior answers on small models, including both signs, all groupings, shared aliases and different placements of cuts. Check the five Strand classes and the named-ring lower bound. Retain the concealed-direction service, distributed obstruction, dense parity, stale proof, silent retry and physical return pressures. Measure the cost of assembling a long open prefix separately from the cost of answering a question. The implementation evidence is recorded separately.

## Conclusion

The new argument needs no fifth carrier, primitive obligation object or special truth value for an unfinished assembly. The indispensable change is to leave the **exterior of a judgement** available for substitution.

- Further composition substitutes part of that exterior.
- A particular closing supplies the rest.
- A proof of impossibility excludes every admitted remainder.
- A sufficient publication preserves the relevant residuals.
- Economical forgetting identifies exactly the distinctions no permitted future experiment can recover, subject to the promised mode of use.

The generality of the result is semantic. It gives neither a decision procedure for arbitrary contributed mathematics nor a bound on how compactly every residual can be represented. The finite relational implementation can exploit the law wherever it has a justified account of the boundary.
