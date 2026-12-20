# Worlds 0.7.0 API

A standalone reference implementation of the December 2026 mathematical constitution. Copy the contents of src, keeping `worlds.lua` and the `worlds/` directory together. The library uses standard Lua 5.3 or 5.4. There are no runtime dependencies.

From the unpacked directory run

```sh
LUA_PATH='./src/?.lua;./?.lua;;' lua example.lua
./run.sh
```

Set `LUA=lua5.4` or `LUA=texlua` to select another interpreter for the test script. The script uses a shell and creates a disposable subdirectory. To include the independent historical oracle, supply the path to an extracted membranes-01 library containing `oracle/flow.lua`, `ladder/fixtures.lua` and `solve.py`. Only this optional check needs Python 3 and the Z3 shared library.

```sh
LUA=lua5.4 ./run.sh /path/to/membranes-01/worlds-library
```

Read the [release assessment](REVIEW.md) for the verification limits, the [constitution](CONSTITUTION.md) for the mathematics and the [structural API](docs/Structural-API.md) for inherited operations. The native profile can be installed separately using tools/native.sh.

## How to use the library

Start with `local W=require 'worlds'`. The API accepts ordinary acyclic Lua data without metatables and with scalar keys only. Treat constructed relations, plans, syntax and returned states as immutable. Sets map string names to true. Omit nonmembers. Arrays are dense and one-based. Lua code, input validation at the host boundary, memo objects and the authenticated initial state are trusted. The low-level native operations expect established data. The Relay client shows how to check proposals before use.

### Signed judgements

The receiver owns a fixed interpretation, binding and set of premise names. Use the smallest public relation that describes the undertaking. The [example](judgement.lua) and [hostile tests](tests/implementation.lua) show the calls. W denotes the library, R its relation module and Q its equation module.

1. W.receiver(context,initial) returns an opaque receiver and a private writer function. Keep the writer with the trusted recipient. A new receiver always has a fresh scope, including when context data are equal. Changing the interpretation or the actual binding requires a new receiver.
2. Each named import is an exact relation, or a table with domain and optional evidence. The domain is the complete legal finite relation. Each named evidence entry may contain yes and no subrelations. A missing sign contributes no evidence. Different sources within one import refine the same proposition. Use different imports for independent constraints. A verifier or host must justify every import, including any assertion of completeness. Unknown meanings can use an empty evidence table. Introduce an explicit coordinate for any alternative that is still live.
3. W.form(receiver,term) snapshots a finite equation. It denotes a conditional subject under the receiver's current premises. A free variable names a premise. A relation literal in the term is a mathematical constant. Only apply a proof to the actual question the recipient meant to ask. The receiver owns the term and any translation. Forming a constant true term can prove only that term.
4. W.establish(subject) requests an exact relation. With a second argument 'bounds' it asks for the lower and upper relations. With 'include', 'exclude' or 'equal', supply a third argument containing the target relation. These ask respectively whether the target is included in the answer, disjoint from it, or equal to it. Proving inclusion of an empty target says nothing about availability. To ask about existence, project to the empty heading and request inclusion of the singleton empty tuple.
5. Success returns a private proof token. Otherwise the result is nil with 'refuted' and a counterexample, 'unresolved', or 'conflict' and the affected premise name. Conflict quarantines the whole consulted import. Invalid encodings, undeclared variables and inadmissible recursion raise errors. Bounds are conservative when occurrences share an unknown fact. Recursive domains must be exact. Difference reverses the required sign, including across local definitions.
6. W.continue(proof,receiver) returns a copy of the promised result and its question kind. For a target question the copy is the target, including for exclusion. Respect the sign. A forged or foreign proof yields nil and 'binding'. A changed dependency yields nil, 'stale' and the name. A token retains no private term, premises or receiver. The recipient must still own the receiver. For independent service, derive a sufficient residual and separately authorise its use.
7. Call the writer on a batch of replacement imports with unchanged headings. The whole batch validates before publication. Replacing any consulted import invalidates the token even when the new facts would justify an identical answer. Re-establish at the same subject. For finer reuse of exact relational derivations see W.track.

These capabilities protect identity within a trusted Lua process. They do not sandbox Lua, authenticate arbitrary bytes or prove the soundness of a new discipline. The arithmetic and permission checkers in succession/establish and interval checker in tests/window.lua are separate recipient decisions. The shared evaluator takes data throughout.

### Geometry

`W.geometry` provides `M(parent)`, `P(home)`, `S(home,scope)` and `F(home,inputs,outputs)`. Rows are indexed by exact identity. Use M() for a root. A scope entry such as {'s','p'} supports Point p. {'r','p'} is passive. Any row can carry an additional list of passive names in refs. Face lists are bags, so repetition counts.

- `G.interface(rows,names)` closes declarations under references. `G.bind(rows,at,rigid)` renames a complete template using a total map. Explicitly shared names must agree on the entire renamed declaration. To prevent any identification of existing identities, include all of them in rigid. Mark established names rigid. The host supplies fresh names avoiding the exterior.
- G.identify(rows,equations,rigid) closes an array of two-name equations under ordered incidence and returns the renamed rows and total class map. Different rigid anchors, incompatible declarations and invalid ancestry are rejected. Instantiate private names apart first. Apply the map to the active set and reconcile readings before the reaction. Distinct Faces count separately until explicitly identified.
- Each demanded root needs inheritance in its own reaction class. A child of an inherited root may be introduced. Merely declaring another root or knowing it elsewhere does not supply that root.
- G.boundary(rows,after,keep) returns the retained rows, next antecedent and row count. Pass the authenticated reaction and every name which may be used again. The function closes over references and retains prior knownness and occupancy. Discarding an addressable retired name would be unsound. An open encounter with possible feedback requires N.publish.
- W.describe(g) in the full distribution gives a native world and a local map from exact structural identities to names. Owned Points support, imported Points are passive. The map lasts only for this description. The constructed antecedent is hypothetical. It assumes live ingress. Check real authority separately.
- `G.react(rows,before,active,declared,options)` checks one encounter. The default declares all rows. The before.old map gives existing Strand occupancies as 0 absent, 1 vacant, 2 live or 3 spent. An omitted Strand is new. before.known contains known support. Supply before.declared for a complete previous extent. When starting from partial readings, old and known identify mandatory declarations.
- Success returns the next state and path statistics. The next state can be used directly as before. Its old field now contains the successor occupancies. It also carries known, declared, part, introduced and an intrinsic binding snapshot. Keep previous rows when extending the world. Impossibility returns nil and a reason. Invalid presentations raise an error.
- The old flat option is retired. For tests on fully declared expanded fixtures use the function returned by require("tests.scalar"). Use {reference=true} for literal relational reachability on small inputs. W.form accepts {memo=cache} for exact reuse. Obtain cache and counters with `local cache,stats=W.memo()`. Limit its lifetime at the host.

### Joint formation and publication

`W.relation.new(types,rows)` builds a finite set of assignments. Types are boolean, string and integer. A shared coordinate name is an equality, including false and zero. Supply exact legal tuples for dependent finite domains. `R.cut(plan,names,memo)` joins the list of factors and drops witnesses after last use. `R.publish(plan,names,memo)` returns a list of smaller factors by eliminating private coordinates where used. This retains independence on wide surfaces. `R.install(plan,i,candidate)` checks exact equality of the open heading and rows before returning the updated plan.

`W.form(world,observe,options)` returns an observed relation and intrinsic reference closure. A world has rows and before, and optionally these fields.

| Field | Meaning |
|---|---|
| factors | Joint finite constraints, including closed equation terms |
| guard | Identity to Boolean or Boolean coordinate, default true |
| active | Face to Boolean or Boolean coordinate, default false |
| children | Array of {surface=b,guard=v} entries with an optional Boolean or Boolean coordinate guard, default true |
| read | Coordinate to {field,identity} in the resulting state |

Allowed read fields are declared, part, old, known and introduced. For an undeclared Strand the occupancy reading is zero. A read coordinate already present in a factor constrains the result. Include every reading needed by later uses before cutting. An unobserved contradiction still removes a witness. Use `R.edges(relation,from,to)` to turn two string coordinates into edges for the recursive calculus. Tests use this to admit only grounded returns.

### Relational equations

Use local names Q for W.equation, G for W.geometry and R for W.relation. All operands are finite relations or expressions yielding one. A Boolean has an empty heading. R.new({},{{}}) is true and R.new({},{}) is false.

| Expression | Meaning |
|---|---|
| Q.var(name) | A free input or a lexically bound relation |
| Q.rename(term,map) | Injective simultaneous change of column names, with other columns fixed |
| Q.cut(terms,columns) | Natural join with exact last-use projection |
| Q.minus(a,b), Q.union(a,b) | Difference and union at identical headings |
| Q.repeated(term,key) | Project the values of one column with at least two distinct full rows |
| Q.let(name,definition,body) | Local abbreviation independent of the enclosing iteration variables |
| Q.mu(name,domain,body), Q.nu(name,domain,body) | Least and greatest solution within an explicit finite relation |

Q.solve(term,inputs) evaluates an expression. Supply a map from names to relations for free inputs. Iteration starts at the empty relation or the supplied domain. A recursion variable must be positive relative to its binder. The right side of difference reverses polarity. A domain cannot depend on an enclosing iteration variable. Normal lexical shadowing applies to equations. A body must stay in its domain at every legal assignment to its enclosing recursive variables. The checker evaluates its maximum using the polarity of each parameter. A dormant domain escape raises an error even when iteration would never visit it.

R.multiplicity(r,key) gives a Lua map of values of one column to counts saturated at two. Missing entries have count zero. R.missing(a,b) returns one row in a outside b or no result, at equal headings. The equation and factor checkers share this test.

The older W.logic syntax has stricter spelling rules and lowers to these equations.

G.condition(rows,before,active,declared,options) produces a closed equation for the existence of this fixed encounter. Use options.children for bound native publications. The default specialises mutual reachability to a sparse class calculation. On small inputs options.reference=true emits the literal least fixed point as part of the term. Rebuild the condition on any change to the encounter. Use G.react to obtain actual successor readings.

Q.establish(context,claim) compares Q.solve(context.term,context.inputs) with the given complete relation in both directions. Success returns a function of the same context. For a missing or spurious row it returns nil, 'loss' or 'gain', and a witness. Include the observation and any further premises needed for reuse in the context. Reconstruct the context from trusted local inputs. A proof over a closed instance has no force at another instance merely because the results happen to agree.

The short program surface.lua is a complete usage example. Tests cover wider mixed judgements, binder scope, changed assumptions and the empty heading in tests/equations.lua.

### Factored proofs and revision

Use `local C=W.cover`. All constructors below yield ordinary Q terms except `repair`, which solves several terms. Read [revision.lua](revision.lua) for a complete example.

- `C.gap(need,offer,key)` returns the unmet obligations. The key lists **all** columns of need and is inferred for a concrete relation. The offer has at least these columns. Extra columns identify possible justifications and are projected away.
- `C.all(scope,need,offer,keep,key)` returns the part of scope with no gap. The list keep gives the full heading of scope and is inferred for a concrete scope. All these columns must be in need. Supply explicit lists for symbolic operands whose headings cannot be inferred, including the empty list at the Boolean heading.
- `C.reasons(b,z)` gives the available reasons. `C.step(b,z)` gives the supported nodes. Here z is a relation or term with the node heading. `C.block(kind,b)` binds the provisional answer and returns the recursive term. The kind is `'mu'` or `'nu'`.
- `C.repair(kind,b,hint)` accepts an arbitrary prior relation with the node heading. It returns the exact new solution and a table of relations `inside`, `outside` and `open`. The first two were proved true and false before the final solve. The third received that solve. Inputs outside the new domain confer no rights. Revalidation itself can require a full traversal.

Supply b as four concrete typed relations. Any extra columns in nodes are a common context and must occur unchanged in all four headings.

| Field | Columns in addition to the common context | Meaning |
|---|---|---|
| nodes | v | Current domain of judgements |
| need | v, a | Required challenges |
| offer | v, a, r | Permitted reasons passing the local guard |
| use | v, a, r, p | All premises required for a reason, with p of the same type as v |

Premises within a reason are conjunctive. Different reasons are alternatives. A missing target cannot discharge a premise in a closed block. An empty challenge set succeeds. Add a separate existence obligation for a service which must respond. Derive the complete challenge and premise relations locally. Dropping required rows can make an invalid claim appear to hold. Bind parameters shared across challenges before projecting them.

`local t=W.track(inputs,plan)` snapshots a map from names to relations and an ordered array of pairs `{name,term}`. Names are distinct strings. Terms may use inputs and earlier names freely. Lexical binders are local. Use Q.mu or Q.nu for recursion within a term.

- `t.read(name)` returns a copy of the current relation.
- `t.revise(patch)` replaces the named input relations together, at unchanged headings. It returns `checked` (definitions solved), `links` (outgoing uses inspected) and `changed` (a set of changed inputs and results). An error leaves the previous state intact. Each reached definition is solved in full. Changing headings, constants or the plan requires a new tracker.
- `local use=t.retain(name,context,claim)` establishes inclusion of the requested rows. Missing rows give `nil,'unproved',row`. Each `use(context)` checks the exact context and inclusion again, returning a copy of the requested relation, the same failure form, or `nil,'context'`. Recovery is possible after further changes. Empty claims are vacuous. Use Q.establish for exact equality against a specified instance.

The host supplies the authoritative context and reports every relevant change before use. A tracker cannot detect an omitted edit or deactivate a different tracker. Use separate inputs for positive and negative evidence when absence is inconclusive. Carry selected identities, shared witnesses and authorised observations at the required headings. No proof here spends or restores a live right.

### Native publication

Use `local N=W.native`. `N.publish(rows,active,expose,children,limit)` takes a complete declaration table, a set of active Faces, an array of retained names, an optional array of already bound children and an optional non-negative integer limit on the total number of published arc, demand and offer facts. All hidden identities must be fresh, all private consumed Strands must have a joint producer and all external use must cross the retained interface. Reference closure is automatic. A Face cannot be exposed in this fragment. Hidden slots cannot carry history across calls.

The result is a data table containing public declarations, Strand ports, contributions and three ordinary typed relations. The default has no fact limit. The limit is checked on the finished representation and does not bound temporary work. Exhaustion returns `nil,'incomplete'` without a partial result. Invalid declarations raise. Incompatible incidence returns nil and a reason. A successful publication can still exclude every final encounter. For a second cut, use `N.publish(parentRows,parentActive,names,{b})` with all of b's public rows in parentRows.

`N.bind(b,at,rigid)` accepts a total injective correspondence over the reference-closed public rows. Mark each fixed identity with true in rigid. Rigid names cannot change. Establish any permissible coalescence on the original rows before publishing. Each application of a publication denotes a fresh interior. To share an occurrence across applications, retain it.

Pass bound publications to `G.react` in `options.children`. Include the exact bound rows in the receiver. The receiver derives the partition. A published child has no inverse expansion. Compare against the original rows in a separate run. In `W.form` put entries in `world.children` so a shared factor can drive declaration, activation and child selection together. Declaration guards must cover the selected child's full interface.

### Finite establishment

`R.subset(a,b,memo)` checks inclusion between two lists of relations with the same joint heading. It returns true, false with the failed factor index and a projected counterexample, or nil with 'heading' for incomparable signatures. `R.replace(plan,first,last,candidate,memo)` compares an inclusive interval with a list of factors in both directions and returns a new parent containing the candidate. Loss and gain return nil, the direction, failed factor and counterexample. Cut private coordinates before comparison. Heading equality includes all open coordinates. Equality on an empty domain grants no positive witness.

### Finite recursive questions

`W.logic` works on complete sets of tagged positions U. The predicate constructors are atom(set), var(name), both(a,b), neg(a), either(a,b), pre(edges,a), mu(name,a) and nu(name,a). A predecessor is existential over the listed target set. An omitted row has no targets. Use complement for a universal condition and add coverage if nonemptiness is required. Nested scopes must have distinct binders. Bound and open recursion variables must be syntactically positive.

- `L.solve(U,term)` solves a closed term. `L.invariant(U,good,edges)` returns the largest subset of good closed under every edge.
- `L.evidence(U,term,refusalName)` returns established, refuted and unresolved sets. The named parameter supplies negative evidence. `L.exists(q,B,P,N)` transports the signs over a complete codomain.
- `L.partition(U,observations,operations,param,budget)` computes the least distinguishing partition for the listed unary operations on public predicates. Supply fixed parameter instances as separate operations. Its labels carry no semantic identity.
- `L.surface(U,q,term,param,promise,budget)` checks either 'selected' or 'possible' over all required subsets. On success it returns a callable public step over the checked snapshot. Failure returns nil and 'distinguished'. A budget such as {left=100} is consumed per checked step. Exhaustion returns nil and 'incomplete'. Ordinary solving of finite closed terms runs to convergence.

### Portable services in the example client

Load `local P=require "clients.process"` separately. `P.receive(text,sort)` admits a finite rule presentation with a shared tuple element sort of 'integer' or 'string'. Its first line declares entry followed by a control name. Each remaining line has five words giving the source control, case, visible label, update and target. Controls start with a letter and continue with letters or digits. Cases are zero, positive and any. Updates are keep and pred. Only the positive case permits pred. Multiple matching alternatives retain their order. A missing branch has no response.

```text
entry Ready
Ready positive answer pred Ready
```

`P.publish(package)` emits normalised rule data. The receiver supplies the agreed element type separately. `P.prove(package,law,memo,hint)` checks 'rank' or 'productive' and returns the invariant, body, signature and entry, or nil and 'unproved'. An optional prior certificate supplies only a proposed invariant. The third return value then reports the repair regions. The current package supplies every obligation. `P.install(original,candidate)` checks a sufficient open equivalence and returns the accepted candidate for subsequent formation. Existing handles keep their original bindings.

`P.session()` makes a sequential host. Its functions use dot notation. `s.form(package,width,rank)` takes a positive Lua integer and a canonical natural decimal string. It returns an opaque handle. A caller uses `s.shape(handle)`, `s.available(handle,question)` and `s.apply(handle,tuple,choice)`. A response has label, tuple and successor. Choice defaults to one. A valid response consumes the old handle. The questions 'immediate' and 'sustained' distinguish current ability from indefinitely many responses. An unavailable proof returns nil and 'unproved'. A consumed handle returns nil and 'spent'. Only an authorised host should use `s.retire(handle)`. The preference policy in tests/release.lua checks refusal first.

See tests/client.lua for the caller, tests/publish.lua for the separate publisher and tests/release.lua for acceptance and revision. The host retains its history to expose the exact development during checking. This implementation favours inspectability over throughput.

## Bound residuals and native version 4

Use local names E for W.residual and N for W.native. This layer is for trusted adapters. Give their callers only the opaque handles and allowed operations.

### Context and evidence

- E.retain(context,conclusion,rights) snapshots an already trusted conclusion, its context and an array of Strand names. The resulting function accepts the context and a current old map. All named Strands must be live. This operation confers no proof of the conclusion.
- E.establish(context,claim,derive) runs a receiver-owned derivation on a copy of the context. A missing result returns nil and the reason. Failure of exact comparison returns nil and 'evidence'. Success returns a function of the original context that provides a fresh copy of the conclusion. Changing any field returns nil and 'context'. A proved false reading remains distinct from nil.
- N.compose(plan,expose,limit) takes an array of entries with surface, at and optional rigid. Each surface must be an established premise. It renames, checks shared declarations and publishes the composition.
- N.establish(context,claim,limit) expects version=4, plan and expose in the receiver's context. It checks the claim against the composition. The plan determines the judgement. Obtain the proved surface with the returned function applied to that same context. A supplied alternative plan cannot establish the desired statement.
- Version 4 carries nodes and bound, the numbers of local junction and support variables. In the three fact relations a colon prefixes a public carrier, an at sign prefixes a local number and the empty mark denotes grounding. Junctions and marks have separate scopes. Always compose via the native operations so that both sorts are freshened. Regenerate earlier publications from source for structural checks. Earlier native versions are rejected because a hidden root obligation may already have been discarded.

### Selected occurrences

- H=W.host() creates a sequential host. H.step(build) calls build(t) with a tentative extent. Return the proposed result and optionally a zero-argument observation function returning true on success or nil and a reason on failure. Return nil and a reason from build to abandon a proposal. A reported failure must imply no relevant effect or that safe retry has been established. An exception, no reply or a reason of 'uncertain' holds the staged commit and blocks selection and further steps. The host alone calls H.reconcile(true) for confirmed completion or H.reconcile(false) for confirmed absence of effect. Committed steps keep live Strands, definition Points and their reference closure. The allocator never recycles a name. Nested steps return nil and 'busy'. External effects are outside this transaction.
- t.wire(scope) allocates a fresh Strand at the common home. t.face(inputs,outputs) stages an active Face. t.child(bound) adds an established native child. These operations are only valid during build.
- t.issue(definition,shape,value,roles,inputs) stages a fresh owner, exact token and one right per ordered role. Use 's' for support, 'r' for a passive reference and 'bare' for empty scope. The right at index 1 is the token. The remaining rights are in role order. Omitted inputs request an authorised factory ingress. A successor must supply its actual consuming inputs. Retain the opaque handle by returning it as part of the proposed result.
- H.forward(k) gives a second handle to precisely the same occurrence. H.shape(k) reports its static shape even after withdrawal. H.select(k,shape,via) checks any supplied complete shape and alias, then the current liveness of every right. The trusted adapter obtains copies of owner, value, shape, roles and rights. H.withdraw(k,i) spends one right. Omit i to spend the whole bundle. A holder must not have unrestricted access to host methods.
- P.check(package,law,certificate) in clients/process.lua checks an invariant supplied as data. Apply its result to P.context(package,law). The wire never supplies executable code.

See tests/residual.lua for use after failed attempts, stale observations, scoped evidence and the difference between a fresh issue and a forwarded occurrence.
