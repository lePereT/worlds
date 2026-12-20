# Worlds | Factored proofs and revision

**Implementation review · 20 December 2026**

The finite construction works. A proof can be a collection of ordinary equations deriving which obligations are met. Its validity region is the relation left when every circumstance with an unmet obligation has been removed. The distinction matters when a private proof changes while its public answer survives.

I would include the cover equations in the finite release candidate. I would keep the revision scheduler optional, and retain the existing limits on native publication and the Relay client. The implementation demonstrates locality between named equations. The cost of repairing the internals of one large equation remains open.

## 1. What changed

The starting point was the supplied Worlds RC. The library now has 1,381 lines including comments and blank lines, counting worlds.lua and worlds/*.lua. The previous count was 1,220. The new files are worlds/cover.lua (67 lines) and worlds/track.lua (93 lines). The evaluator now looks up free inputs at their lexical occurrences. The entry module exports both facilities.

No new logical operation, geometrical role, persistent proof language or native wire version was introduced. The terms use the existing evaluator. An ordered list of named equations has the same meaning as nested local definitions with the chosen readings returned. The scheduling index is private Lua state. It is disposable and has no evidential standing.

The archive contains revision.lua as a runnable example, API.md for the calls, Worlds-proof-revision.md for the general proposal and CONSTITUTION.md for the original release criterion.

## 2. One construction

Let \(S(c)\) be the authorised circumstances, \(D(c,a)\) the required challenges and \(E(c,a,r)\) the established reasons. Write \(\pi\) for projection, implemented by a one-factor cut. Then

$$
G = D \setminus \pi_{c,a} E,\qquad
V = S \setminus \pi_c G.
$$

A row of \(G\) exhibits one uncovered challenge. A row of \(V\) establishes coverage of every challenge at that binding. The two expressions are W.cover.gap and W.cover.all. The empty heading gives a Boolean. A selected proof uses just its authorised reasons in \(E\). A larger bank can justify the same row by a different reason after an edit.

The order of elimination matters. For a refusal after hiding a private bit, the challenges are **all legal completions**. One reason can cover zero and another can cover one. Projecting each reason to a public refusal first would lose that proof. Conversely, where two clauses require a common choice, joining them after separately projecting away the choice admits incompatible witnesses. Keep shared parameters to the joint cut. A selected occurrence that must persist remains in the request.

All of this presupposes a complete challenge relation from the receiver. Empty domains satisfy universal claims. A response guarantee has a separate obligation to supply an actual response. Where evidence is partial, loss of one sign does not establish the other. The earlier alternating refusal calculation remains in use.

### Further judgements as premises

An enabled reason has a finite set of required nodes. Apply the same gap calculation first to its premises, then to the challenges for which the surviving reasons may speak. With context columns implicit, this gives

$$
v\in F(Z)\iff
\forall a\in D_v\ \exists r\in E_{va}\quad P_{var}\subseteq Z.
$$

The node domain, challenges, enabled reasons and required premises are four ordinary relations. Every comparison preserves the complete context. The provisional answer occurs positively, since adding premises to the set of proven nodes can only enable more reasons. W.cover.block binds the step with the existing least or greatest fixed point.

### Repair from an arbitrary suggestion

For one monotone block on the current finite domain \(U\), write \(M=\eta F\). Intersect a suggested answer with \(U\) to obtain \(P\). Use \(\bar\eta\) for the opposite extremum. Compute

$$
\begin{aligned}
A &= \eta_{X\subseteq P}\big(P\cap F(X)\big),\\
N &= \bar\eta_{X\subseteq U\setminus P}
       \big((U\setminus P)\setminus F(U\setminus X)\big),\\
W &= U\setminus(A\cup N),\\
M &= A\cup \eta_{Y\subseteq W}\big(W\cap F(A\cup Y)\big).
\end{aligned}
$$

Extending the restricted step by intersection makes it pointwise smaller than the full step. Both extrema preserve that order. Consequently \(A\subseteq M\). Apply the same argument to the complement dual to obtain \(N\subseteq U\setminus M\). Restricting a source never discards a premise just because its target lies outside the restricted set.

For the final equality, \(M\cap W\) is a fixed point of the residual step. For a least solution the reconstructed set \(J\) therefore lies inside \(M\). Monotonicity excludes any output of \(F(J)\) in \(N\), and the result on \(W\) is already in \(J\). Thus \(F(J)\subseteq J\), forcing equality. For a greatest solution \(J\) contains \(M\), so \(F(J)\) contains \(A\) and the solved part of \(W\). Hence \(J\subseteq F(J)\), again forcing equality.

The suggestion can be wrong. In a two-node cycle after removal of the only base, the old full set is still fixed. Least repair retracts both nodes. Greatest repair can keep both. This implementation re-establishes the proposed sides using current rules. It can discover a different derivation and does not claim survival of the original ranked proof. The report records proved inside, proved outside and the domain left open **before** the final solve. A small open domain alone gives no timing guarantee.

## 3. What is incremental

W.track takes immutable snapshots and records free uses during the first evaluation. This is complete because the current evaluator visits every operand, including dormant bodies. Lexically bound variables never subscribe. The host must report every relevant change. Input replacements form one batch. A priority queue visits affected definitions in dependency order, once each. A changed input or result schedules its users. An equal result stops propagation along that edge. Exceptions discard the batch.

Induction on the definition order gives the same result as fresh evaluation. Every changed predecessor has already been processed when its user is evaluated. Every skipped definition has identical operands. The argument includes changes to the extent of a domain when that domain is an input.

The retained request is one-sided inclusion in a current validity relation at an exact binding. A narrow request can survive the loss of another row. Each use checks inclusion again. Equality of a complete public law still requires both inclusions. An absent notification, a changed interpretation, a forged domain or a stale host reading falls outside this guarantee. Rebuild when the plan or input types change.

For \(k\) reached definitions and \(e\) outgoing uses inspected, queue and dependency work is \(O(e+k\log(k+1))\), assuming ordinary indexed access. Add input checks, copies, equality comparisons and complete solves for reached definitions. Initial construction visits the whole plan. This is locality at the chosen factor boundaries. A changed row in one large relation can still require a full join or recursive solve. The programme does not maintain per-row support counts, enumerate minimal exclusions, or find a cheapest proof.

| Independent pairs | Named definitions | Alternative reason remains | Last reason lost |
|---:|---:|---:|---:|
| 64 | 127 | 1 | 7 |
| 1,024 | 2,047 | 1 | 11 |
| 4,096 | 8,191 | 1 | 13 |

The last two columns count re-evaluated definitions. The test uses one gap per pair and a balanced union tree. It compares each revision with a fresh scan. For the full free Boolean family, each maximal refusal chooses one absent right per pair, giving \(2^n\) such choices. No list of them is built. In a separate experiment one changed premise affected all 256 users. All 256 were checked.

Further tests cover 80 batches on 112 definitions with shared dependencies, failed batch rollback, the disappearance of three witnesses in succession, changing a common hidden witness, widening the domain and losing maximality while retaining soundness. In the last case the exclusion \(x=0\) survives when the whole Boolean square becomes excluded. Its proof of maximality fails.

## 4. Geometry under revision

A path certificate requires its listed arcs. A closed-set certificate requires every arc from its set to end inside. Adding an internal arc preserves both. Adding an exit defeats closure while leaving the path. In tests/anchors.lua, forward and backward least reachability from an anchor determine its class. A supplied arc into that class enters from outside exactly when its source is unreachable from the anchor. The resulting introductions agreed with the existing component calculation at four anchors across 96 graphs. This is a comparison implementation. Production still uses the sparse component routine.

Two tests use actual Faces, Strands and private support, publish twice and compare with the expanded scalar encounter.

1. Three returns \(z_1,z_2,z_3\) require \(z_1\land(z_2\lor z_3)\) and grounding \(h\lor\neg z_1\lor\neg z_2\lor\neg z_3\). After hiding \(z_1\), refusal holds when both visible returns are absent or both are present without ingress. In the latter case adding ingress admits \(z_1=1\). Removing the first private obligation instead admits \(z_1=0\). The same public refusal had two different repairs.
2. Seven inputs reach the same output. For each of the 35 three-element subsets of inputs, a private demand requires at least one return in that subset. With independent ingress, exactly 29 of 128 return sets meet every demand. For each subset, returning just its complement fails the full family and succeeds after removing that demand. This distinguishes all 35 obligations despite identical input-to-output reachability. It is a lower bound on distinctions in this family, with no claim that 35 stored clauses are necessary in every representation.

The earlier eight-port case also ran with all 4,140 partitions and 418 exterior configurations. Wide tests retained the 2,048-port star, the width-128 butterfly and the width-64 dense interior. The dense publication still has 4,224 arcs. A general compression bound would be unwarranted.

## 5. Combined criterion

The independently received control rules supply zero and positive obligations at each control. A locally valid case requires every outgoing branch to land in the invariant. The publisher computes the greatest closed set. The receiver derives the obligations again, checks the entry and verifies that the submitted set is post-fixed. Three changes between finite, revised and renewing publications were repaired from previous invariants and matched fresh publications in the clean receiver.

**Why the control argument covers every positive width and finite count.** The rule depends only on the control and whether the count is zero. A valid tuple is transported at unchanged width. For rank, zero has no response and every positive case has a branch. Every branch takes the predecessor and returns to the invariant. Induction gives exactly \(n\) responses from \(n\). For renewal both cases have a response and every successor stays in the invariant, giving a post-fixed family of genuine responses. This is conditional on the promised cooperation, available resources and authorised successor formation. The greatest control invariant checks closure. The predecessor argument supplies termination.

The rival is permitted on established refutation of the requested service. Against a countdown this holds at every count for sustained response and only at zero for immediate response. Renewal excludes the rival. Mutual veto without a base stays unresolved. The suite also checks exact owner selection, a spent capture, replacement, a private rule change and a shared sort change. Executable control examples use widths 1, 3, 37 and 257. The combined machine trial uses widths 1, 2, 4 and 16.

The clean receiver additionally keeps an open cover of admitted encodings of a two-capture body. Admitting a second encoding suspends the claim until its checked proof is supplied. A candidate with damaged register preservation invalidates coverage. Invalid bytes are never run. Live calls still require the selected owner, actual capture, grant and reissue permit. Each observation is checked at return and the final vector is checked at the complete slot, bytes, result and preservation heading. Missing, duplicate and altered receipts fail. Failure of the fourth return leaves the selected handle available for retry. A successful retry spends it.

This is a restricted Relay v8 and System V x86-64 trial. The Relay compiler, host, authenticated initial readings, instruction interpretation and stated memory conditions are trusted. The host combines the Relay capture factory with a separately supplied controller and renewal policy. The arbitrary-width argument is for that service law. The experiment supplies neither a general Relay compiler proof nor a general machine verifier. No Fibers port or new wire protocol is included.

## 6. Reproduction and decision

| Check per runtime | Lua 5.3 | Lua 5.4 |
|---|---:|---:|
| Counted assertions | 18,016 | 18,016 |
| Historical flow obligations agreed | 2,706 | 2,706 |
| Original Relay packages regenerated byte for byte | 8 | 8 |
| Original Relay answers | 12 | 12 |
| Observed native returns | 428 | 428 |
| Of those, in the combined trial | 375 | 375 |

The first row counts reported assertions. The other rows are separate checks. The exhaustive small repair comparison covers all 36 monotone maps on two positions, both extrema and all four proposed answers, giving 288 repaired results against a direct truth-table calculation. The expanded scalar model shares the component routine. Independent bit tables, the anchor calculation and the historical scalar oracle cover different parts of the argument.

From the extracted directory, run the following on a Linux x86-64 System V host with GCC and texlua.

~~~sh
texlua revision.lua
LUA=texlua ./check.sh
~~~

For the full historical comparison supply the two original external source directories and Python with Z3. The included logs in results/ were produced with those comparisons enabled. The receiving runtimes were texlua and the system Lua 5.4 shared library via a local launcher. The original publisher used texlua with LPeg for both.

~~~sh
ORACLE=/absolute/path/to/worlds-library RELAY=/absolute/path/to/relay LUA=lua5.4 ./check.sh
~~~

The release claim I would make is that finite proof validity, compositional coverage and sound repair are expressible in the existing mathematics. I would leave the native format provisional and describe incremental performance only at the granularity measured. The next useful test would put the same large changing relation behind several different factorisations and count actual row inspections, joins and storage. That would distinguish a good decomposition from a general improvement to evaluation.
