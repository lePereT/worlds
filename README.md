# Worlds 0.7.0

Worlds composes open descriptions and establishes what can happen under a specified interpretation. A Membrane situates occurrences, a Point supplies identity, a Strand carries exclusive availability and a Face consumes and produces Strands. Mathematical contributions can share discoveries, choices and unfulfilled requirements across the same boundary.

**Any number of pieces may be put together before their first successful encounter.** Grouping leaves their shared choices open. A publication defines what can be forgotten. A live operation still needs its own authority.

## First example

The consumer refers to a Strand for which nobody has yet supplied a producer. The answer depends on what is allowed to arrive later.

~~~lua
local W = require 'worlds'
local G = W.geometry

local take = W.form{
  {rows={take=G.F('m', {'item'}, {})}, active={take=true}}
}
local places = {
  rows={m=G.M(), seed=G.S('m'), item=G.S('m')}
}
local give = {
  rows={give=G.F('m', {'seed'}, {'item'})}, active={give=true}
}

local waiting = W.form{take, places}
local receiver = W.receiver{
  before={known={m=true}, old={seed=2}}
}

local now = waiting:at(receiver, {kind='exists'})
local proof, why = W.establish(now)
assert(not proof and why=='refuted')

local possibilities = waiting:at(receiver, {
  exteriors={alone=W.form{}, supplied=give}
})
local rows = W.continue(possibilities.ref, assert(W.establish(possibilities)))
for row in W.relation.rows(rows) do print(row.exterior) end

local whole = W.form{waiting, give}
local ready = whole:at(receiver, {kind='exists'})
assert(W.continue(ready.ref, assert(W.establish(ready))))
~~~

This prints `supplied`. The original subject remains available for a different question. No operation above spends the seed.

## Install

Use Lua 5.3 or 5.4 with 64-bit integers. The six files under src are the entire installation. Copy them together, or run `sh tools/native.sh /path/to/new-directory`. Require only `worlds`. The library has no external runtime dependency. The 0.6.6 interface is absent. Keep earlier clients pinned to their own 0.6.6 installation.

~~~sh
LUA_PATH='./src/?.lua;;' texlua speculations/ring.lua
./speculations/run.sh --strict
./run.sh
./check.sh
~~~

The speculations use a fresh installed copy. The unit tests include the symbolic service trial. The full check also runs the Relay System V x86-64 machine trial, isolated succession comparison and speculations. Use a writable extraction on Linux with a POSIX shell, Python 3.10 or later and GCC. Set LUA to an interpreter command or absolute path. A launcher for machines with liblua5.4.so.0 is included.

~~~sh
LUA="$PWD/succession/tests/lua54" ./check.sh
ORACLE=/absolute/path/to/worlds-library RELAY=/absolute/path/to/relay ./check.sh
sha256sum -c SHA256SUMS
~~~

The optional reference oracle uses the earlier library's solve.py with Z3. The optional historical Relay compiler needs texlua, LPeg and its vendored 0.6.6. It runs in a separate producer process. The archive includes eight precompiled packages for use without the compiler. The consumer is tested with only this release on its Worlds path.

## Read

- [API](API.md) gives the supported operations, their assumptions and failure results.
- [Mathematics](MATHEMATICS.md) gives the reaction law, proofs, open composition and conditions for substitution.
- [Speculations](speculations/README.md) gives twelve small clients of the public API.
- [Verification](VERIFICATION.md) describes the checks, the limits of the release and the evidence in [results](results/).
- [Relay](clients/README.md) and [succession](succession/README.md) reproduce the larger experiments.
