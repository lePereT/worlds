# Worlds 0.7.0 speculations

These are twelve small clients of the public native API. Each asks where an apparently reasonable simplification changes an answer, loses an ability or costs too much. The continuing example has a separate small oracle. The production clients, compatibility layer and release tests remain separate.

## Run from the project root

~~~sh
./speculations/run.sh
LUA=lua5.4 ./speculations/run.sh
./speculations/run.sh --strict
~~~

The runner installs the native library in a temporary directory and starts a fresh Lua process for each case. Exact nested capture and substitution checks are mandatory. The runner accepts --strict for an explicit regression run. Both recorded strict runs passed. The BOUND line describes the intentional distinction between an open judgement and a promised total completion.

For an individual case, use for example `LUA_PATH='./src/?.lua' texlua speculations/feedback.lua`. The two recorded runs used texlua and the supplied Lua 5.4 launcher. They produced identical observations.

## What the examples establish

| File | Client question | Independent test and result |
|---|---|---|
| rendezvous.lua | Can two sends and two receives meet at a common instant? | Compare native joint consumption with both possible bijections for all 256 edge calendars. Forgetting time separately admits 64 spurious matchings. |
| feedback.lua | Can two independently published components introduce the same Point? | Compare expanded and twice-cut encounters with the one-class or two-class supply rule for 20 configurations. Giving the two arms private copies of a shared fresh Point falsely admits three of four feedback patterns. |
| choice.lua | Does a guaranteed future resolution supply an immediate choice? | Both total completions have a free lane. Neither lane works before disclosure. The signed reading of a proposition or its complement remains unresolved. Explicitly representing the alternatives establishes conditional coverage. |
| retry.lua | Can the environment indefinitely postpone the next response? | Compare nested greatest and least equations, incrementally revised and freshly solved, with a direct search for a dead end or silent cycle. Of 1,536 starting cases, 87 guarantee repeated response. In 948 failures every vertex still has an outgoing edge. |
| return.lua | Can a closure factory choose a single return implementation before it knows the caller's layout? | A small abstract machine checks captured values, destination, register preservation and completion. Of 64 catalogues, eight cover every call only with deferred selection. Removing the universal implementation makes its earlier proof stale. |
| elimination.lua | Does changing a private name make the star expand? | Peak intermediate size was three rows for both names with 4, 8 and 12 leaves. Forcing the centre first still produces 4,097 rows with 12 leaves. Forcing the leaves first leaves two. |
| capture.lua | Can a wrapper carry an exact live occurrence? | Direct capture and trusted external correspondence both preserve the alias. A shape rejects its identical sibling. |
| discovery.lua | Can local requirements force a distant exclusion? | Check every four-site design. The two ends cannot both be omitted. Minimum cost is five. An odd cycle has no solution. Check an edit that invalidates just the intermediate field choice, eight-port parity and two families with exponentially many alternatives. |
| wrapper.lua | What must survive a call and an optional edit? | Test all eight field sets for each target under each undertaking. Run 80 live calls, checking the lane, both consumed tokens and the surviving sibling. Three distinctions suffice with an ordinary call or toggle. Reset requires five. |
| progress.lua | Can the cheapest common action postpone the response forever? | Require a decreasing rank on every silent edge. Vary the available actions, testing a fixed witness, a retained field choice and its minimum price separately. |
| continuing.lua | Does memory have to be a partition of current states? | Compare reachable pairs, forced mergers and a separate greatest fixed point in viability.lua. The observed level examples need two slots. Hiding direction can make every size impossible. The maximal-only example needs three slots where two suffice. |
| ring.lua | Can the final piece be the first one which permits a reaction? | Check six orders and both groupings at size three. At size 64 compare flat, left, reverse and balanced assembly, missing seed, missing ingress, and erasure to one public Strand. |

The return machine here is abstract. The separate machine trial runs actual x86 code. The retry graph assumes no fairness. Calendars are complete in the rendezvous test. Partial evidence is treated separately in choice.lua.

The elimination measurement counts rows of the largest single relation observed through the memo argument. It does not measure heap or total work. The two forced cuts deliberately keep different coordinates public. The dense control keeps the full parity factor.

The viability oracle enumerates all non-empty subsets of a small state space. It supplies independent evidence for the hidden-direction case. The controller in controller.lua only decides a specified finite bound.

## Admission to the permanent tests

Keep an example here while its intended contract is open. Give it a concrete client question, a direct oracle or contrasting construction, a small failing case and a stated scope. A control failure must stop the run. A reported limitation should be allowed to disappear. Once the intended semantics are settled, move the smallest decisive assertion into tests and keep the client example only if it still teaches a use of the API.
