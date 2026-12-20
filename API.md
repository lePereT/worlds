# Worlds 0.7.0 API

Use `local W = require 'worlds'`. This document defines the public surface. Only src is installed. The individual modules are implementation details. The example in [README.md](README.md) is executable.

Use standard Lua 5.3 or 5.4 with 64-bit integers. Input descriptions are acyclic plain data with scalar keys. Arrays are dense and one-based. Names are strings. Sets map members to true. Treat returned data as immutable. The host, local checker, interpreter and initial authority are trusted. Do not pass untrusted publications directly to low-level operations. No description can install an evaluator callback.

## Assemble and ask

**W.form(parts)** takes an array of contributions. Each may be a subject, a finite relation, an equation term, an established version 4 publication or a table containing the fields below. Raw contributions are snapshotted. Existing subjects are shared. `W.form{}` contributes nothing. Traversal uses an explicit stack. No closed reaction is required at assembly.

| Field | Meaning |
|---|---|
| rows | Carrier declarations keyed by their relative names |
| active | Face name to true, false or Boolean coordinate. Omission leaves activity unspecified until closing, when it defaults to false. |
| guard | Carrier name to declaration condition, true by default |
| factors | Array of relation literals or equation terms. All must hold on one assignment. |
| offers | Named alternatives. Terms contributed under a common name are united. Refer to the combined offer by Q.var(name). Offer definitions read receiver premises. |
| read | Coordinate to a pair of field and carrier name. The fields are old for Strands, known or introduced for Points and Membranes, declared or part for any carrier. An absent old reading is zero. |
| children | Array of records with surface and optional Boolean guard or driver. Public rows are shared with the assembly. Each use has a fresh interior. |

Terms are inert mathematical data. A receiver may import the locally checked conclusions of another mathematical discipline. It must account for its interpretation, correspondence, completeness assumptions and actual scope. A receiver cannot obtain authority by claiming a true proposition.

Use a common name for a single shared occurrence or a single choice, with identical declarations on overlaps. Give independent occurrences distinct names. Reusing a named Face is idempotent when its specification agrees. Repetition within a Face input bag counts. Alternative implementations need a guard or an explicit relation. Two different definitions under the same carrier name are an error.

**W.bind(part, map, rigid)** places carrier names by simultaneous substitution, including forward references. Unmentioned names stay fixed. Unknown map keys and capture of a rigid anchor are errors. The rigid set is optional. Use explicit names apart before sharing. Coordinates of mathematical terms are a separate sort. Use Q.rename for them. A version 4 publication can be renamed injectively. Carrier identifications requiring access to its hidden interior must precede publication.

**W.receiver(context, premises)** returns a fresh receiver and a separate private revision function. Supply the actual antecedent in context.before for geometry. Other context fields describe the local interpretation. Distinct receivers always have disjoint scopes. Changing the interpretation or actual antecedent means making a new receiver. Premises default to an empty map.

An import is an exact relation or a record with a complete domain and optional evidence. Evidence maps source names to records containing yes and/or no subrelations of the domain. Missing signs are unknown. For instance, `{domain=slots, evidence={clock={yes=early,no=late}}}` declares two signed parts. Different sources refine one premise. Use different premises for independent laws.

The writer accepts a batch of replacements for existing premise names at unchanged headings. Validation precedes installation. A replaced premise invalidates every proof which read it, even if the answer would be unchanged. An unused premise need not invalidate a proof. This is conservative, and is independent of the exact tracker described below.

**subject:at(receiver, question)** fixes an immutable request. Its opaque `ref` identifies this precise request at this receiver. Keep the reference if the description is to be discarded. Reuse the request when re-establishing after edits. A request with equal contents created independently has a different reference.

| Question field | Meaning |
|---|---|
| kind | exact by default, or bounds, include, exclude, equal, exists, impossible |
| term | Optional additional factor, often an equation over offers or imports |
| observe | Array of retained coordinates. Omit to preserve the joint heading including declared reads. Use an empty array for a proposition. Existence and impossibility test the empty heading. |
| target | Required precisely for include, exclude and equal. Must have the observed heading. |
| exteriors | Optional non-empty map from distinct string names to contributions. Each completes the same subject separately under the same receiver. Omit to close as given. Required for impossible. |

With exteriors, exact answers, bounds and target tests use an extra string column named `exterior`. All observed headings must agree. Use a common explicit observe list when private coordinates differ. The implementation visits each declared exterior. Use ordinary shared factors for a wide symbolic family. A finite list has no force outside that list. The client is responsible for its completeness. An unnamed unbounded future is never inferred from a failed closing.

**W.establish(request)** returns a private proof token on success. Otherwise it returns nil, a reason, and sometimes a name or counterexample. The receiver checks both signs. Repeated use of one unknown may produce conservative bounds. Express correlated alternatives as joint coordinates.

| Kind | Promise on success |
|---|---|
| exact | Lower and upper agree. The result may be an empty relation. |
| bounds | A record containing lower and upper relations. |
| include | Every target row is established. |
| exclude | Every target row is excluded, with no overlap even in the upper relation. |
| equal | Both bounds agree with the target. |
| exists | At least one witness is established for the stated closing or some listed exterior. |
| impossible | All listed exteriors exclude every witness. |

**W.continue(ref, proof)** checks the exact scope and the stamps of the premises actually read. It returns a copy of the promised result and the kind. For target questions the result is the target, including for exclusion. For exists and impossible the result is true. A proof and reference need no copy of the original expression, producer or discarded rows. A receiver must still report every relevant change. A proof of possibility reserves no live occurrence.

| Reason | Interpretation |
|---|---|
| open | A referenced carrier or premise is missing. A declaration may arrive later. |
| unresolved | The signs do not settle the requested claim. |
| conflict | Contradictory evidence in a consulted premise. |
| refuted | The specified question is false within its scope. |
| binding or stale | Wrong request or revised premise. |

Malformed data, undeclared drivers, invalid incidence sorts and inadmissible recurrence raise errors. A well-formed encounter which cannot react contributes no answer. Adding a further piece forms a new subject. A proof about the earlier one does not silently transfer.

## Two very different cuts

**W.publish(subject, ports, options)** erases a fixed active geometry while retaining its open obligations. The public interface closes over intrinsic references. It cannot expose Faces. Every consumed private Strand requires an internal producer. Keep every exterior crossing and independently addressable name, including any identity with history. Each subsequent application has a fresh interior. An admissible publication need not admit a reaction on its own.

The plain result is version 4 data. Reuse it inside W.form or bind it first. Its junction facts expose the conditions under which later feedback and inherited support can meet. Establish the full claim locally before accepting it from another party. The optional non-negative integer `limit` bounds the final count of arc, need and offer facts. Exceeding it gives nil and incomplete. This limit does not bound temporary work.

For independent exact finite factors supply `options.observe` explicitly to project them alongside the geometric publication. This returns a reusable subject. Guarded activity, conditional children, reads, named offers and unevaluated terms are outside this erasure fragment. Publication returns nil and unsupported. They can still participate in open formation. A missing declaration gives open. An incompatible fixed incidence may return nil and its reason.

**G.boundary(rows, after, keep)** takes a completed reaction and every name which may re-enter. It returns retained rows, the next antecedent and the number of retained rows. It closes references and preserves occupancy, knownness and intrinsic bindings. Discarding an addressable retired occurrence would permit invalid replay. Use open publication for prospective feedback.

## Geometry

Use `local G=W.geometry`.

- `G.M(parent)`, `G.P(home)`, `G.S(home,scope)` and `G.F(home,inputs,outputs)` describe the four carriers. G.M() is a root. A scope entry {'s',p} supports a Point. {'r',x} is passive. An optional refs array carries further passive references.
- `G.interface(rows,names)` returns the reference-closed set. `G.identify(rows,equations,rigid)` closes pairs under ordered incidence and returns the renamed rows and class map. Use that map consistently for observations and activity.
- `G.react(rows,before,active,declared,options)` tests a fixed encounter, returning after and statistics, or nil and a reason. Omit declared for all rows. The antecedent old map uses 0 absent, 1 vacant, 2 live and 3 spent. An omitted Strand is new. Use known for existing support and declared for a complete preceding extent. Pass the whole returned state for a subsequent step, or take a boundary first. A new root cannot be introduced by a reaction.
- `G.condition` takes the same arguments and produces a closed Boolean equation for the fixed encounter. Rebuild after changing it. Both operations accept bound publications in options.children. The receiving rows must include the complete public declarations. The reference option selects literal relational reachability for comparisons on small cases.


## Relations and discovery

Use `local R=W.relation`. A heading maps string coordinate names to 'boolean', 'integer' or 'string'. Use R.new(types,rows) to build an exact finite set of complete rows. Use R.rows(r) to iterate copies, R.empty(r) for emptiness and R.missing(a,b) for a witness in a outside b at the same heading.

R.cut(plan,keep) joins an array of factors and projects the named columns. Shared coordinates agree including false and zero. R.project(plan,keep) returns a factored projection. Both preserve unobserved contradictions. R.subset(a,b) compares factored plans at a common heading. It returns true, false with a failed factor and projected witness, or nil with 'heading'. R.replace(plan,first,last,candidate) rechecks both directions before substituting an inclusive interval. Failure reports loss, gain or a heading mismatch.

### Discovering a binding

`R.extend(plan, partial, options)` takes a finite extension question. Give a dense array of valid, closed relations, a partial row and an optional table. Both trailing arguments default to empty tables. Relations carry scalar readings only. Evaluate any equations first. A missing row is a prohibition, so supply a complete account of the legal choices. Reuse a coordinate wherever decisions have to agree.

~~~lua
local W=require 'worlds'
local alternatives=W.relation.new({a='boolean',b='boolean'},{
  {a=true,b=false},{a=false,b=true},{a=true,b=true}})
local row,cost,stats=W.relation.extend({alternatives},{},
  {cost={a={[true]=4},b={[true]=1}}})
assert(cost==1 and row.b and not row.a)
local absent,why,details=W.relation.extend({alternatives},{a=false,b=false},{explain=true})
assert(not absent and why=='excluded' and details.core.b==false)
~~~

On success the first result is a complete compatible assignment and the second is its minimum cost. A charge `options.cost[name][reading]` is a non-negative Lua integer. Omitted charges are zero. Each coordinate is charged once. Encode a joint charge with an extra coordinate constrained by a factor. Ties give one witness. The particular choice under ties is outside the contract.

| First result | Second result | Meaning |
|---|---|---|
| nil | excluded | No extension in this exact plan. With `explain=true`, `stats.core` is one inclusion-minimal failing subassignment. An empty core means the plan itself is impossible. |
| nil | incomplete | The join work limit interrupted discovery or explanation. No exclusion or partial answer is offered. |
| nil | overflow | A solution exists but its least cost exceeds the Lua integer range. |

The third result gives `work` in matched row pairs including joins with the unit relation and explanation rechecks, `width` in other coordinates at the widest elimination, and the optional `limit`. A non-negative integer `options.limit` allows that many matches. Validation, planning, indexing, preparation of inputs and memory use have no such bound. Invalid input raises an error. `R.project` and discovery both prefer the private coordinate with fewest remaining neighbours. Names break ties. This heuristic preserves the answer and can still be expensive.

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

### Factored proofs and revision

Use `local C=W.cover`. All constructors below yield ordinary Q terms except `repair`, which solves several terms. See [the retry test](speculations/retry.lua) for revision and [the viability calculation](speculations/viability.lua) for a cover equation.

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
- `local use=t.retain(name,context,claim)` establishes inclusion of the requested rows. Missing rows give `nil,'unproved',row`. Each `use(context)` checks the exact context and inclusion again, returning a copy of the requested relation, the same failure form, or `nil,'context'`. Recovery is possible after further changes. Empty claims are vacuous. For exact equality use a scoped request with kind 'equal'.

The host supplies the authoritative context and reports every relevant change before use. A tracker cannot detect an omitted edit or deactivate a different tracker. Use separate inputs for positive and negative evidence when absence is inconclusive. Carry selected identities, shared witnesses and authorised observations at the required headings. No proof here spends or restores a live right.

## Trusted sequential host

- H=W.host() creates a sequential host. H.step(build) calls build(t) with a tentative extent. Return the proposed result and optionally a zero-argument observation function returning true on success or nil and a reason on failure. Return nil and a reason from build to abandon a proposal. A reported failure must imply no relevant effect or that safe retry has been established. An exception, no reply or a reason of 'uncertain' holds the staged commit and blocks selection and further steps. The host alone calls H.reconcile(true) for confirmed completion or H.reconcile(false) for confirmed absence of effect. Committed steps keep live Strands, definition Points and their reference closure. The allocator never recycles a name. Nested steps return nil and 'busy'. External effects are outside this transaction.
- t.wire(scope) allocates a fresh Strand at the common home. t.face(inputs,outputs) stages an active Face. t.child(bound) adds an established native child. These operations are only valid during build.
- t.issue(definition,shape,value,roles,inputs) stages a fresh owner, exact token and one right per ordered role. Use 's' for support, 'r' for a passive reference and 'bare' for empty scope. The right at index 1 is the token. The remaining rights are in role order. Omitted inputs request an authorised factory ingress. A successor must supply its actual consuming inputs. Retain the opaque handle by returning it as part of the proposed result.
- Values and shapes may contain opaque occurrences issued by this host, including earlier issues in the same proposal. Use them as values under scalar keys. Copying ordinary fields preserves those references. Two aliases compare by their target in shapes. A separately issued sibling differs. Foreign and abandoned handles raise an error. Definitions, ordinary relations and portable data cannot convey this authority. Select the captured target itself before use and include its actual rights in the consuming Face. Withdrawing it leaves the wrapper's own rights unchanged.
- H.forward(k) gives a second handle to precisely the same occurrence. H.shape(k) reports its static shape even after withdrawal. H.select(k,shape,via) checks any supplied complete shape and alias, then the current liveness of every right. The trusted adapter obtains copies of owner, value, shape, roles and rights. H.withdraw(k,i) spends one right. Omit i to spend the whole bundle. A holder must not have unrestricted access to host methods.
