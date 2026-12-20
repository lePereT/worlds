# What the service could forget

**Controlled experiment · 20 December 2026**

The experiment succeeded for two specified undertakings. Two isolated contributors and a local checker produced a continuing service. The receiver ran after their processes had exited and their temporary directories had been deleted. It required neither private input nor private evidence. A stricter undertaking defeated the first publication. Retaining the unresolved alternatives repaired it using the same receiver.

## 1. What was promised

A service starts at a signed private integer \(n\). Even values require route L, odd values route R. Each route has two physical choices, slot 0 and slot 1. A private inductive policy determines which commands are permitted. A separate supplied mask restricts the available grants. Neither a permitted but unavailable slot nor an available but prohibited slot is acceptable.

A one-shot service can commit once. A renewing one advances to \(n+1\) after each successful call. A request includes the commands presently offered by a cooperating participant and whether its catalogue is complete. A live owner needs an exact token and route grant. Renewal additionally needs a permit. The two undertakings differ only in the time of selection.

| Undertaking | Decision |
|---|---|
| Early | Settle one eligible slot per required route at formation. A partner must accept that slot. |
| Deferred | Settle a slot only after the current offer is known. Use any eligible offered slot. |

Where a choice remains, this implementation selects 0 first. With no overlap, complete offers justify refusal. Incomplete offers leave the question unresolved. Missing or consumed rights prevent use. This service promises correct conditional behaviour, including refusal. An arbitrary peer can prevent progress.

The output command is consequential. A peer can distinguish the routes and the slots. The reported minimality applies to that observer, including whether another call is possible.

## 2. What the contributors establish

**Arithmetic.** A Python investigator supplies a signed decimal quotient \(k\) and remainder \(r\). The Lua admission rule checks \(n=2k+r\), \(r\in\{0,1\}\), using signed digit arithmetic. It checks the original number without converting it to a machine integer. Cases include negative inputs and numbers of 1,001 digits. The mathematical rule has no machine word bound. The test tools have finite limits.

**Protocol.** A separate Lua investigator works on a finite graph of acknowledgements, denials, conjunctions and alternatives, with cycles. The first four positions denote L0, L1, R0 and R1. The graph defines the least set of positions with finite justification. A queue propagates acknowledgement backwards. The proof is a rank for each position. Zero is a proposed exclusion.

The local checker verifies that every positive position follows using strictly lower positive ranks, or is a base. Induction gives sound inclusion. Every excluded position must fail the step applied to the entire proposed positive set. This proves closure, hence the opposite inclusion by leastness. A cycle with no basis cannot support itself. The private graph describes permission. Its proof paths impose no further run-time handshake.

**Joint formation.** The two programmes never import one another. Their local admission rules translate to shared route and slot coordinates. Let \(T\) contain the current route for a one-shot service and both routes for renewal. Let \(P\) be the proved permissions and \(G\) the supplied eligibility mask. Ordinary Worlds cut and cover equations compute

\[
 J=T\bowtie P\bowtie G,\qquad \mathrm{gap}=T\setminus\pi_{\rm route}J.
\]

Any gap defeats formation. Keeping the whole slot coordinate through the join is necessary. Two inhabited sets can be disjoint. For each route, publish either the selected member of its fibre or the fibre itself. This is the exact point at which the early and deferred undertakings differ.

The translating rules are part of the experiment's trusted admission basis. A new proof discipline needs an accepted interpretation or translation. No user callback is embedded in a publication. The experiment does not establish trust in previously unknown proof systems.

## 3. The surviving object

A publication has two or three ASCII characters. Its first character is L or R. The next encodes either slot 0, slot 1 or both (*). A third, if present, encodes the opposite route and requires renewal. The order is current route first.

For example, L*0 allows L0 or L1 now and R0 next. Installation binds the command roles to native Strands and uses the token's passive reference for the current route. The current role encodes parity. There is no separate parity cell. The same definition can be installed twice with independent owners. Each installation requires a trusted host issue from a live ingress. A word is neither a grant nor proof of the identity of its sender.

The receiver retains current exact bindings, active grant status, a supply of fresh names, the original token identifier for stale-alias tests, and an attempt counter. A call provisionally consumes its token, route grant and any renewal permit. Three Faces model send, cooperation and completion. Only a matching observation of owner, command, success and current attempt publishes the candidate. Failure discards the staged consequence. The peer and its observations are supplied by the harness. No external machine, network or rollback of outside effects is claimed.

After commitment, keep the reference closure of current ports, their occupations, exact intrinsic bindings and earlier support on this closure. Only the host's remaining named ports can participate later. Retired internal identities cannot be supplied again. Passive role names are fixed, never supporting. This restriction is essential to the cut. A host permitting re-entry of other retired names could need more history.

## 4. Why the successor suffices

In the detailed reference after \(j\) successes the required route is \((n+j)\bmod 2\). The retained token refers to that route. The retained slot sets equal the authorised policy at the time choices must be made. Current owner, liveness, grant withdrawals and permit state agree.

These conditions hold after installation. Given them, the same visible partner offer gives the same eligible decision, refusal or unresolved answer. Failures do not change the selection. A withdrawal removes the same possibility on both sides. A successful one-shot call exhausts the token. Renewal toggles the route, replaces the spent rights with authorised fresh ones and leaves the other grant in its actual condition. This re-establishes the conditions at \(j+1\).

Induction covers every finite sequential trace under the stated assumptions. The proof uses the original integer and graph. The receiver does not. The argument assumes sufficient fresh identifiers and resources. The implementation checks counter bounds. It provides no scheduler fairness or unconditional progress guarantee.

## 5. Separation and controls

The coordinator copies each producer into its own otherwise empty working directory, sends only the relevant problem and removes that stage. A third isolated process checks the evidence and forms the publications. Its directory is removed before deployment. The coordinator keeps only the resulting sequence of publication words from that run. It regenerates private instances for an independent reference outside the receiver.

A fresh process runs the receiver with a fixed allow-list of nine Lua modules including the two receiver modules. An explicitly supplied Lua environment gives the handler a closed import function and no file, environment, debug, subprocess, dynamic loading or stream API. A trusted launcher delivers one input line at a time and records every loaded module. The coordinator compares the file inventory and import log against the allow-list. It compares outputs against the full reference, which recomputes the policy by synchronous least iteration.

This tests removal of dependencies in the deployed programme. The original project, reproducible fixtures and comparator remain available to the experimenter. The launcher and interpreter are trusted. We did not test an adversarial operating-system sandbox or a secrecy property. The receiver uses a fixed service interpreter, the existing Worlds geometry and current host authority. The mathematical inputs are private to formation. Neither registration nor a retained lookup service is required.

## 6. Results

The runs on Lua 5.3 and 5.4 agreed. Counts below are per runtime. The same 1,452 inputs are reused for both undertakings.

| Measure | Early | Deferred |
|---|---:|---:|
| Accepted formations | 445 | 445 |
| Formations with a coverage gap | 1,007 | 1,007 |
| Corrupt submissions rejected | 11 | 11 |
| Distinct successful words | 12 | 24 |
| Receiver events matched to the detailed reference | 10,438 | 13,884 |
| Successful commitments within those events | 2,444 | 3,316 |
| Failed observation trials | 72 | 144 |
| Pairs distinguished on first call | 54 | 240 |
| Additional pairs distinguished on second call | 12 | 36 |

The formation matrix includes all 16 policy masks crossed with all 16 eligibility masks, two parities and two lifetimes. The additional cases include 384 generated cyclic or acyclic policy graphs and 44 arithmetic boundary cases. The live tests cross every successful word with all 16 peer offers, open and closed. They also vary losses of route grants and the permit, swap owners, retry after failed replies, replay an alias and vary the partner.

Each uninterrupted 1,024-call renewal trace retained ten native rows after every commitment. Each tested completed one-shot service retained zero native rows. These counts exclude host bookkeeping, names, the interpreter and temporary work. A separate comparison replayed 282 reactions with all historical rows and literal reachability. At its largest comparison point, 113 historical rows corresponded to ten continuing rows. Suppressing the fact of prior support on a passively referred Point changed a rejected reintroduction to an admitted one.

## 7. How much information is necessary?

The tests force each early word with only a single permitted command per required route and all initial grants available. Replacing either member of any pair with the other gives a wrong required command or wrong lifetime within two calls. The 66 pairs exhaust the distinct early readings. In the deferred case unit slot offers can distinguish any two different fibres. A full first response exposes the other route where necessary. All 276 pairs were separated.

With two starting routes, two possible singleton decisions per route and one or two calls' worth of route information, the early count is \(2(2+2^2)=12\). With three nonempty slot sets the deferred count is \(2(3+3^2)=24\). These are exact initial behavioural distinctions for the specified services with equal live conditions. They imply four and five bits respectively in a fixed-length coding without side information. The ASCII representation is for readability. These bounds do not count authentic rights or imply a uniquely smallest implementation.

### The failed generalisation

Two private policies with all grants available both produced L00 under early selection. One allowed only L0 on the left. The other also allowed L1. When the partner supplied only L1 both early services refused. Under deferred selection the second had to succeed. Its publication became L*0. The same receiver now sent L1 while the first still refused.

Thus the first erasure was sufficient at its declared undertaking and unsound for the wider one. A subsequent change of contract cannot recover a discarded distinction. Keeping the conditional alternatives before erasure fixes the problem. This is the principal design result.
