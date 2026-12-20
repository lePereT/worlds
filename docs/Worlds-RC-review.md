# Earlier Worlds release candidate review

This records the baseline before factored proof revision. See [the current review](Worlds-covers.md) for current measurements and scope.

**20 December 2026 · Finite relational core**

## Decision

I recommend this version as a candidate for the finite core. Keep the native publication format provisional. The most useful change is a theorem about what an exterior can distinguish. It replaces a special rule for uniform chains with a calculation that also covers non-uniform demands, branching and internal cycles.

The library comprises 1,220 lines of Lua, down from 1,350. Most of that difference comes from separating the sequential host and the expanded test model. The strongest result concerns the size of the mathematical object. Across 384 four-junction examples the two versions retained 1,424 and 608 junctions respectively, a reduction of 57.3%. This counts junctions in these examples. It makes no claim about general runtime or total wire size.

The previous equations preview is unchanged. The accompanying archive contains the new source, API, specification, clients, executable tests and logs. Paths below are relative to its root.

## 1. What remains primitive

A judgement is a subset of a declared type of assignments. Its open positions include every choice that can affect permitted future use. If a result determines a shape, the type can be a disjoint union over shapes. The shape and the associated values must travel together.

For local judgements \(A_i\) the common operation is

$$
\operatorname{cut}_B(A_1,\ldots,A_n)
=\{b\mid\exists h.\ \bigwedge_i A_i((b,h)|_{X_i})\}.
$$

The joint assignment ranges over the stated legal domain. Shared names agree, private names are freshened and the empty heading carries truth or falsity. Existential elimination can move past a factor precisely under a sufficient independence condition, for example when the eliminated name is absent from that factor. Cutting two copies of the same choice separately can turn a contradiction into a success.

Alongside this cut we need relative complement, monotone least recursion, typed substitution and the interpretation of atoms. Union follows by complement and intersection at a common domain. Greatest recursion follows by duality. The release keeps both as convenient syntax. A fixed geometry contributes a condition in the same calculus. Equality at an open heading is proved by excluding a witness to each directed difference. It establishes no coverage beyond that heading.

This is a sufficient basis. The least-information result in §7 of CONSTITUTION.md is about the coarsest adequate partition for the stated observations and selected-state operations. It gives no lower bound on Lua source length, circuit size or the number of junctions in a wire presentation.

## 2. The single native test

Incidence, existence, scarcity, occupancy and declaration closure are checked before any incidence is hidden. The remaining data are three finite relations, an arc \(E(u,v)\), a demand \(D(v,m)\) and a conditional offer \(O(u,v,m)\). Ground has a distinguished mark. A supporting Point and its ancestry are included wherever that support is demanded or supplied.

Compute mutual reachability in the actual assembled graph. Write \(c(v)\) for the class of \(v\). The literal definition uses the least fixed point of identity union extension by one arc. The sparse implementation computes the same partition by two iterative traversals. An internal offer is removed while **both endpoints** are still present.

$$
J=\{(c(v),m)\mid D(v,m)\}
\setminus\{(c(v),m)\mid O(u,v,m),\ c(u)\ne c(v)\}.
$$

Give the known antecedent a fresh class label \(\bot\) and put \(K^+=K\cup\{g\}\). Then the whole remaining judgement is

$$
m\ \text{is a key of}\quad J\cup(\{\bot\}\times K^+).
$$

An ungrounded class repeats the ground mark. A new introduction of an already known support repeats its antecedent entry. Independent introductions repeat each other. Several demands within one class contribute one set member. Successful successor knownness is the old set extended by public marks of \(J\).

For any finite relation \(R(k,x)\), write

$$
d_R(k)=\min(2,|\{x\mid R(k,x)\}|).
$$

The predicate \(d_R(k)=2\) says that two different extensions exist. This is a positive relational formula using two copies and disequality. A one-pass index avoids constructing all pairs. Adding the derived operation Q.repeated adds no logical primitive. R.multiplicity supplies its finite implementation. The same operation finds private demands that span several intrinsic classes and supplies the counts for the next theorem. The factor and equation checkers also share the first missing-row test, R.missing.

## 3. A reduction for one entrance and one exit

### Hypotheses and observer

Consider a publication after private Strand elimination. Require at least one entering and one leaving port arc. All entering arcs end at the same junction \(a\). All leaving arcs start at the same junction \(b\). Each junction lies on some internal **walk** from \(a\) to \(b\). The walk may revisit a vertex. Adding a temporary arc \(b\to a\) and checking for one strongly connected component tests exactly this property. A path from \(a\) to a vertex can discard everything through its last use of the added arc. A path from that vertex to \(b\) can stop at its first visit to \(b\).

An exterior may use only retained ports, readings and support names. It cannot inspect a private identity, count internal steps, demand an internal receipt or reuse the same hidden history. Every input name and its supporting dependencies are retained. Private marks are fresh. Boundary incidence, participation and declarations remain unchanged. This is a theorem about legal encounters and retained readings. Structural equality of two serialisations is a stronger requirement.

### Why there are two cases

A return is a walk leaving through an output and re-entering through an input. It can include an already shared boundary Strand. Internal cycles alone do not constitute a return.

* With a return, every junction belongs to one final class. Its interior demand is \(M=\bigcup_v D_v\). Internal offers disappear. The exterior may put some inputs inside that class and leave others outside. Preserve each actual input arc and its entire offer.
* Without a return, no interior class can meet an exterior vertex or merge through an exterior excursion. The intrinsic classes are final. Every input offer enters. What can be observed about each mark is its introduction count capped at two. Co-occurrence of two different marks in one private class has no additional test in this geometry.

In both cases every input reaches every output. Replacing the interior by a nonempty directed chain preserves reachability between exterior vertices. A walk can be translated by replacing each complete passage independently. This proves that the exterior classes, the return case and the set of internalised inputs agree on both sides.

### Construction

Let \(U\) be the union of offers at the entering ports. Solve the ordinary introduction query on the published graph with no further exterior. Let \(t_m=d_J(m)\) with class as the extension. When a shared port already forces a return, only the return case can ever be observed.

For every retained demand put

$$
r_m=t_m-\mathbf 1_{m\notin U},\qquad
s=1+\max(\{0\}\cup\{r_m:m\in M\}).
$$

The subtraction is safe. If a demand absent from \(U\) is inherited, follow the supplying edge backwards in the acyclic graph of classes. Every internal offer is demanded by its producer, including the ground mark. Finite descent must end at an introduction. The argument continues to hold for a replacement chain because its offers are subsets of the preceding demand. Thus \(0\le r_m\le2\) and \(1\le s\le3\).

Make \(s\) copies of the pooled demand. Connect every original input to the first and every original output from the last. On edge \(i\to i+1\) offer exactly those demanded marks with \(r_m<i\), for \(1\le i<s\).

Without a return the first copy contributes the subtracted indicator. Precisely the next \(r_m\) copies introduce the mark. The total is \(t_m\), sufficient even in the presence of arbitrary other introductions because saturation at two commutes with subsequent saturated addition. With a return all copies merge, their demand is \(M\), and their synthetic internal offers disappear. The same input offers enter as before. These two cases prove preservation under any admitted exterior and hence at a further cut.

Three copies are sometimes used because an input can already offer a mark for which two later classes independently require introduction. Two copies carrying the full pooled demand cannot reproduce that count with the first already supplied. This is a bound for the specified construction and count observer. A smaller presentation might suffice for an observer restricted to a final Boolean.

### Private marks

A hidden mark cannot occur at a reference-closed input or in the exterior known set. With a return it can introduce at most once. Without a return its sole possible failure is a repeated introduction. Discard every such mark with count at most one. If several require a return, one fresh witness of that common requirement suffices. The implementation retains one anonymous witness, then renumbers the remaining private binders.

In a general multi-entry region, even two private marks with the same current count can depend on different future mergers. The fallback removes only fresh marks demanded in a single intrinsic class. Adding arcs cannot split that class. A disconnected cycle, a second entrance or a second exit prevents the stronger reduction. The general presentation stays available.

## 4. A correction to recursive validation

An endomorphism \(F:\mathcal P(D)\to\mathcal P(D)\) must stay inside its domain for every input. Take \(D=\{a\}\), and let the body follow the edge \(a\to b\). The least iteration stops immediately at empty. Yet \(F(D)=\{b\}\). The preview accepted this body. It also accepted both nested counterexamples in tests/review.lua. I reproduced all three acceptances in the earlier code and all three rejections in the candidate.

For a positive variable, testing \(F(D)\subseteq D\) suffices by monotonicity. More generally a nested body can be decreasing in an enclosing parameter. Evaluate its maximum using the full domain for each parameter of matching polarity and the empty set for each of opposite polarity. Difference reverses polarity on its right. A bound name shadows the outer binding. Domain expressions and local definitions remain independent of the enclosing recursive variables.

Structural induction justifies this check. Join, projection, renaming, union and the repeated-key query preserve inclusion. The right operand of difference reverses it. For nested blocks, pointwise comparison of two monotone endomorphisms compares their least solutions and their greatest solutions in the same direction. Check each inner body at its own signed maximum before using its solution. The maximum is attained because the declared parameter domains vary independently. A correlated restriction must be encoded in the domain or the body.

This is a stronger input contract and costs an extra evaluation of the maximum at each binder. Actual iteration still starts at the appropriate extremum. The unary predicate front end now checks and lowers in one traversal. Alternating refusal computes the least fixed point of the square of the antitone operation using the same finite iteration as the relational evaluator. Its upper answer is the antitone image of the lower answer. The gap stays unresolved.

The specification also records why direct image through a possible-state quotient can lose greatest solutions on infinite fibres. All finite countdowns share the same negative answer to sustained service. Collapsing them into one continuing state before taking a greatest fixed point would create a spurious loop. The control client proves refusal by descent on the actual private count and proves renewal by closure with coverage. Arbitrarily many observed finite runs could establish neither assertion.

## 5. Evidence

Both receiving runtimes passed the full comparison. The Lua 5.4 run used a launcher for the installed shared library. The independent Relay publisher used texlua on both runs.

| Check per runtime | Lua 5.3 | Lua 5.4 |
|---|---:|---:|
| Counted assertions | 15,729 | 15,729 |
| Historical flow obligations | 2,706 | 2,706 |
| Regenerated original packages compared byte for byte | 8 | 8 |
| Original Relay control answers | 12 | 12 |
| Observed native returns | 428 | 428 |
| Of which in the combined service | 375 | 375 |

The assertion count is the sum of reported groups. Other rows are separate measures and should not be added to it. The expanded oracle in tests/scalar.lua now derives incidence, support, occupancy, participation and knownness independently for well-formed fully declared fixtures. It shares the sparse component routine. Small comparisons against literal reachability, dense reachability tests and the historical oracle provide additional checks. The historical oracle covers the scalar law. It does not verify all possible publications.

### New comparison

Three four-vertex layouts, a spine, a diamond and a diamond with an internal two-way connection, were crossed with 16 side-demand patterns, four internal offer patterns and two input scopes. Six exteriors tested ingress, prior knowledge, grounded and ungrounded feedback and a competing introducer. A further fork joined 1,024 parallel branches between two terminals.

| Retained junctions | Earlier preview, 384 small cases | Candidate, 384 small cases |
|---|---:|---:|
| One | 36 | 190 |
| Two | 2 | 164 |
| Three | 0 | 30 |
| Four | 346 | 0 |
| Total retained junctions | 1,424 | 608 |

The 1,026-vertex fork reduced to two in both versions. It is excluded from this table. With it included, all 2,310 exterior comparisons agreed with the expanded model, with 670 admitted and 1,640 excluded. The candidate also checked the unclosed saturated counts for the retained marks and equality after republication. The comparison with the earlier source used the same generated layouts and expanded test, adapting its old graph call to take empty feedback.

With 1,024 independent private marks the publication equalled the corresponding publication with none. With 512 shared obligations and 512 independent ones it equalled the corresponding publication with one shared obligation. Both the returning and non-returning exteriors were checked. A disconnected ungrounded cycle remained present and excluded the encounter.

### Limits of the reduction

| Family | Public ports | Junctions | Arcs | Total facts |
|---|---:|---:|---:|---:|
| Single wide Face | 2,048 | 1 | 2,048 | 4,098 |
| Butterfly of width 128 | 256 | 1,024 | 2,048 | 8,960 |
| Dense layers of width 64 | 128 | 128 | 4,224 | 12,928 |

These are measured representations. The dense case still retains quadratic incidence. For the eight coupled ports all 4,140 partitions were checked as a diagnostic. Of these, 884 were inconsistent with the paths, 3,255 failed the hidden support test and one remained open. The separate exterior test tried 418 actual matchings with and without grounding. No production path enumerates these partitions.

The general reduction calculates a finite introduction relation before it can shorten a qualifying graph. Hidden support checks also use a relational query. Sparse component discovery has linear graph work. The whole procedure still pays for validation, copying, indexing and joining. The output fact limit bounds the completed publication only. No claim of a speed-up or a peak memory bound follows from the junction counts.

## 6. Code and release boundary

Counts include comments and blank lines, using worlds.lua and worlds/*.lua as the library in each version.

| Scope | Preview | Candidate |
|---|---:|---:|
| Library | 1,350 | 1,220 |
| Library including the separately shipped host | 1,350 | 1,320 |
| The preceding scope with the expanded comparison model included | 1,350 | 1,384 |

The library shrank by 130 lines, 9.6%. The new host file has 100 lines. The broader comparison including the 64-line test oracle grew by 34 lines. These scopes exclude other clients and other test files. The change is principally a separation of responsibilities and a reduction in the number of independent rules.

* Removed the uniform-chain recogniser, the separate imperative grounding and introduction judgement, the second predicate traversal and the bespoke two-layer expansion for recursive refusal. The old feedback labelling convention now belongs to a historical test.
* Retained the sparse strongly connected component routine and indexed joins. The literal reachability equation remains an executable reference. Computing the full relation for a production graph would forfeit the main width benefit.
* Kept exact carrier validation and occupancy in the library. The sequential host, machine instruction interpretation, certificate-specific reasoning, rights issuance and observation of physical returns have their own contracts. Moving those assumptions into general relational syntax would still require an interpretation.

### Migration and outstanding decisions

Call require("clients.host")() in place of E.session(). Use the expanded test function in tests/scalar.lua in place of the retired flat option. The reference option continues to select literal reachability. Malformed recursive bodies previously missed by iteration are now rejected. The host also rejects a false withdrawal index and closes a tentative builder after an exception.

The native data shape remains version 3. Regenerate publications before exact structural comparison. Pre-existing claims about an older normal form may now be refused. The original Relay v8 packages are unchanged.

I would fix the finite semantic contract at this point. Before promising wire compatibility, decide whether recipients are permitted to see residual connectivity and whether receivers must accept differently presented equivalent publications. Current native establishment replays a trusted plan and checks the complete result. It can refuse an equivalent alternative. No decision procedure for all unbounded continuations is claimed.

The Relay trial covers the stated arithmetic, calling, capture, permission and return assumptions in clients/README.md. Its successful calculations rely on a trusted compiler and checker, authenticated state, an authorised renewal rule and a sequential host. External effects cannot be rolled back by restoring the Lua ledger. The candidate includes no Fibers port or general x86 verifier.

### Reproduction

Run the following commands from the extracted directory on Linux x86-64 with GCC and a compatible Lua interpreter. The second command additionally needs both original reference trees, the Relay publisher environment, Python and Z3.

~~~sh
LUA=texlua ./check.sh
ORACLE=/absolute/path/to/worlds-library RELAY=/absolute/path/to/relay LUA=lua5.4 ./check.sh
~~~

The included logs are results/core53.log, results/core54.log, results/relay53.log and results/relay54.log. The packaged run explicitly identifies omitted external comparisons. The earlier preview is only needed to repeat the before-and-after measurements.
