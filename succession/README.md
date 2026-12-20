# Worlds | The succession experiment

20 December 2026

Read [the proposed design](Worlds-design.md) and [the experiment](EXPERIMENT.md). The [earlier mathematical enquiry](Worlds-forgetting.md) gives the original challenge. The earlier write-ups describe the original experiment. This version uses the parent library for establishment and the retained boundary.

## Run

Use Python 3.10 or later with assertions enabled, and Lua 5.3 or 5.4 with 64-bit integers. The default Lua command is texlua. Run in a writable extracted directory. No network access, solver or compiler is needed.

~~~sh
python3 run.py
LUA=lua5.4 python3 run.py
~~~

The recorded runs used texlua and the system Lua 5.4 shared library through the included Linux launcher. To reproduce the latter on a compatible system with liblua5.4.so.0 use the following command.

~~~sh
LUA="$PWD/tests/lua54" python3 run.py
~~~

The benchmark of interest is agreement, erasure and distinguishability. The row counts do not measure elapsed time, peak memory or heap allocation.

## Inspect the separation

- contributors/ holds two isolated investigators. Each receives only its own problem and returns inert proof data.
- establish/ holds the corresponding local checkers and the joint formation. The checkers are trusted interpretations of the two kinds of evidence.
- receiver/ holds the continuing service and its restricted native boundary. Neither establishment module is used here.
- ../src/worlds/ contains the shared library. These are the only library sources needed for the experiment. The harness explicitly selects the modules available to each process.
- tests/lab.py stages and removes the disposable copies, checks module inventories and verifies each runtime import. tests/run.lua supplies the closed Lua environment.
- tests/detailed.py retains a separate full model. tests/traces.py checks the live service. tests/erase.py tests harmful mergers. tests/history.lua is an independent comparison run of the same encounters retaining every native row.
- ../results/check53.log and ../results/check54.log contain the transcripts for both receiving runtimes. The historical comparison and Relay build from the earlier RC are outside this experiment.

## Try the receiver alone

From a fresh unpacking, copy only the receiver and the seven listed library modules to a new empty directory. The commands below do so without deleting anything in the original.

~~~sh
d=$(mktemp -d ./standalone.XXXXXXXX)
mkdir "$d/worlds"
cp receiver/*.lua tests/run.lua "$d/"
for m in data relation equation graph geometry incidence junction; do
    cp "../src/worlds/$m.lua" "$d/worlds/"
done
(
  cd "$d"
  texlua run.lua service service extent worlds.data worlds.relation worlds.equation \
    worlds.graph worlds.geometry worlds.incidence worlds.junction <<'INPUT'
NEW L*0 L00
CALL A A L1 closed
RET A L1 ok 1
CALL A A R0 closed
RET A R0 bad 2
CALL A A R0 closed
RET A R0 ok 3
OLD A A L0L1R0R1 closed
CALL B B L1 closed
INPUT
)
~~~

The first owner accepts L1, advances to R, rejects a bad observation, retries and commits. Its original alias is stale. The second owner has previously selected L0 and refuses L1. The host's NEW command is privileged test setup. Publications alone have no authority.

An offer word concatenates command names from L0, L1, R0 and R1. Use a dash for none. A missing alternative under an open catalogue gives an unresolved answer. A RET carries owner, command, status and attempt number. An attempt number correlates a trusted observation and supplies no authentication on its own.
