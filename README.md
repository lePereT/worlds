# Worlds 0.7.0

Implementation candidate, 20 December 2026

A World describes occurrences that can participate together. A Membrane situates the mathematics, a Point identifies a position, a Strand carries availability and a Face consumes and produces Strands. To discard a part, specify the remaining use and retain the distinctions that use can still observe.

Read [the release assessment](REVIEW.md), [the implementation contract](docs/Worlds-implementation-contract.md), [the constitution](CONSTITUTION.md) and [the API](API.md). Earlier reviews in docs record the development history. The current implementation and version 4 publication rules take precedence.

## Speculations

Seven [small client experiments](speculations/README.md) exercise the native API without migrating a client. Run them separately with `./speculations/run.sh`. The optional strict run currently fails the nested live capture pressure. The release assessment describes the baseline candidate.

## Use

The library requires Lua 5.3 or 5.4 with 64-bit integers. Put the contents of src together on the Lua search path. The full installation includes the 0.6.6 structural operations. To install only the native implementation, run `sh tools/native.sh /path/to/new-directory` and place that directory on the search path instead.

~~~sh
export LUA_PATH='./src/?.lua;./?.lua;;'
texlua judgement.lua
texlua example.lua
texlua surface.lua
texlua revision.lua
~~~

The [judgement example](judgement.lua) shows how a missed rendezvous differs from an unproved one. The [succession experiment](succession/README.md) removes the original mathematics before service begins. The [Relay experiment](clients/README.md) takes a selected occurrence through a physical return.

## Check

~~~sh
LUA=texlua ./run.sh
LUA=texlua ./check.sh
~~~

The first command runs the library tests. The second includes the isolated services and Linux System V x86-64 machine tests. It needs Python 3.10 or later, a POSIX shell, GCC and a writable extraction. Precompiled Relay packages are included. Set LUA to a command on PATH or an absolute path. On Linux with liblua5.4.so.0, the included launcher can be used with `LUA="$PWD/succession/tests/lua54" ./check.sh`.

The optional full comparison needs the historical oracle with its Z3 dependency, and the attached Relay source with LPeg available to the publisher. The publisher defaults to texlua. Supply absolute paths.

~~~sh
ORACLE=/path/to/worlds-library RELAY=/path/to/relay ./check.sh
sh tools/integration.sh legacy /path/to/worlds-0.6.6
sh tools/integration.sh fibers /path/to/fibers
sh tools/integration.sh relay /path/to/relay
sh tools/integration.sh atlas /path/to/atlas
~~~

The external tests run in temporary copies. Use the directory containing each client's source and tests. The most complete external run here uses texlua, including FFI for the Fibers Linux tests. See [the recorded results](results/) for runtime differences.

## Moving from 0.6.6

1. Start with the full installation. Check `W.version` and `W.profiles`. Existing builders, constructions, queries, history and advance retain their [structural interface](docs/Structural-API.md). The implementation is loaded on demand. Lua 5.1 and LuaJIT are outside this distribution's runtime profile.
2. Use `W.describe(g)` on a strict structural result for the first comparison. It supplies a fresh local naming and assumes each ingress is live. Authenticate the actual inputs before use. Keep the returned map for any required correspondence. Independently described templates need fresh names or explicit equations. A source-only structural description needs separate host authority to run.
3. Move live encounters to `W.geometry.react`. Use `W.geometry.boundary` for a closed temporal step and `W.native.publish` for an open encounter which can receive feedback. Regenerate all earlier native publications. Choose which identities can return before discarding anything.
4. Give a receiver its local interpretations. Form a subject, establish the specific claim and continue only at its exact binding. A proof never supplies a live Strand. Use the sequential host for commitment where its assumptions apply.

The client adapters, proof investigators, sample protocols, machine decoder and comparison oracles are outside the library. This package does not install or replace any external dependency.
