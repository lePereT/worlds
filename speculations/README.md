# Worlds 0.7.0 speculations

These are seven small clients of the public native API. Each asks where an apparently reasonable simplification changes an answer, loses an ability or costs too much. Each fits in a single file. The production clients, compatibility layer and release tests remain separate.

## Run from the project root

~~~sh
./speculations/run.sh
LUA=lua5.4 ./speculations/run.sh
./speculations/run.sh --strict
~~~

The runner installs the native library in a temporary directory and starts a fresh Lua process for each case. The ordinary run requires every control to pass. It reports open observations even on success. The strict run additionally demands direct higher-order capture with exact binding. It **currently exits unsuccessfully** in capture.lua. This is deliberate. The candidate's release checks remain unchanged.

For an individual case, use for example `LUA_PATH='./src/?.lua' texlua speculations/feedback.lua`. The two recorded runs used texlua and the supplied Lua 5.4 launcher. They produced identical observations.

## What the examples establish

| File | Client question | Independent test and result |
|---|---|---|
| rendezvous.lua | Can two sends and two receives meet at a common instant? | Compare native joint consumption with both possible bijections for all 256 edge calendars. Forgetting time separately admits 64 spurious matchings. |
| feedback.lua | Can two independently published components introduce the same Point? | Compare expanded and twice-cut encounters with the one-class or two-class supply rule for 20 configurations. Giving the two arms private copies of a shared fresh Point falsely admits three of four feedback patterns. |
| choice.lua | Does a guaranteed future resolution supply an immediate choice? | Both total completions have a free lane. Neither lane works before disclosure. The signed reading of a proposition or its complement remains unresolved. Explicitly representing the alternatives establishes conditional coverage. |
| retry.lua | Can the environment indefinitely postpone the next response? | Compare nested greatest and least equations, incrementally revised and freshly solved, with a direct search for a dead end or silent cycle. Of 1,536 starting cases, 87 guarantee repeated response. In 948 failures every vertex still has an outgoing edge. |
| return.lua | Can a closure factory choose a single return implementation before it knows the caller's layout? | A small abstract machine checks captured values, destination, register preservation and completion. Of 64 catalogues, eight cover every call only with deferred selection. Removing the universal implementation makes its earlier proof stale. |
| elimination.lua | Does the spelling of a private coordinate alter the cost of publication? | Every answer is the singleton out=true. With twelve leaves the largest intermediate relation built has 4,097 rows or three rows, depending on the centre's name. Explicitly staged cuts leave factors of at most 4,097 or two rows. |
| capture.lua | Can a closure capture another live closure through a copied field? | The copied handle becomes foreign. Comparing shapes also accepts a different opaque handle in the same field. Keeping the exact forwarded handle in the trusted host preserves the selection, rejects substitution and spends only the chosen occurrence. |

The small return machine is an abstract semantic test. The separate physical x86 trial remains the evidence for actual machine execution. The retry graph deliberately assumes no fairness. Calendars are complete in the rendezvous test. Partial information is considered separately in choice.lua.

## How these findings should guide the API

### 1. Resolve the meaning of nested identity first

The public host can forward an exact occurrence. Its value and shape paths copy or compare ordinary Lua data. Two distinct handles can both look like empty tables on this path. No sibling right was spent in the experiment. The failed guarantee concerns the ability to carry and recognise the intended binding.

The first design decision is whether ordinary stored values may contain live references. A minimal safe contract could reject opaque handles at that boundary and keep exact bindings in a separately checked correspondence. If the public host is to support higher-order capture directly, it must preserve alias identity, reject a foreign host and observe revocation through every alias. Neither a copied serial number nor the shape of an empty table supplies authority.

Use the strict pressure to assess a direct solution. If explicit rejection is adopted instead, record that decision and make the replacement operation pass the same substitution, alias and single-use checks before changing the strict criterion.

### 2. Make forgetting sensitive to dependencies

The star has a private centre, twelve private leaves and a single public Boolean. Each leaf is enabled and requires the centre. Eliminating the centre first joins every spoke while the leaf choices remain visible. Eliminating the leaves first reduces each spoke to a constraint on the centre. Both derive the same public truth.

The automatic measurement uses the optional memo argument as a transparent observer. It always runs the library's own computation and counts result rows. This measures the largest single intermediate relation, not total work or peak heap. The staged cuts provide an independent way to exhibit the two orders. A small experiment with an elimination order based on remaining neighbours is justified before adding a public planning API. Retain examples with truly dense dependence as controls.

### 3. Keep the two claims about uncertainty distinct

A signed gap need not mean a hidden Boolean with a promised resolution. An additional promise of totality licences the two explicit cases in choice.lua. Even under that promise, coverage after disclosure cannot choose a lane before disclosure. A general rewrite of every unresolved proposition or its complement to true would erase this distinction.

## Admission to the permanent tests

Keep an example here while its intended contract is open. Give it a concrete client question, a direct oracle or contrasting construction, a small failing case and a stated scope. A control failure must stop the run. A reported limitation should be allowed to disappear. Once the intended semantics are settled, move the smallest decisive assertion into tests and keep the client example only if it still teaches a use of the API.
