---
name: performance
description: "Use when measuring or optimizing Python performance: pytest-benchmark regression gating in CI, cProfile/pyinstrument/line_profiler profiling, memray/tracemalloc memory analysis."
---

# Python Performance

## Benchmarking & Regression Testing

Deep dive on measuring performance repeatably and preventing regressions in CI. A benchmark you don't compare against a baseline is just a number.

### pytest-benchmark

```bash
uv add --dev pytest-benchmark
```

The `benchmark` fixture calls the target repeatedly, discards warmup, and reports a statistical distribution (min/mean/median/stddev/ops) rather than a single timing.

```python
def test_encode(benchmark):
    result = benchmark(encode, 37.7749, -122.4194)
    assert len(result) == 12  # correctness still asserted
```

Pass arguments through the fixture, not via a lambda, so setup stays out of the timed region:

```python
def test_encode_kwargs(benchmark):
    result = benchmark(encode, latitude=37.7749, longitude=-122.4194)
```

Use `pedantic` mode when you need explicit control over rounds, iterations, or per-round setup (e.g. a fresh input each round):

```python
def test_decode_pedantic(benchmark):
    benchmark.pedantic(decode, args=("9q8yyk8ytpxr",), rounds=100, iterations=10)
```

Run only benchmarks (normal test runs skip the timing overhead by default):

```bash
uv run pytest tests/ --benchmark-only     # run just benchmarks
uv run pytest tests/ --benchmark-skip     # skip them in the normal suite
```

Reading the table: `Min` is the most stable single figure (least contended by the OS), `Mean`/`Median` show typical cost, `StdDev` flags a noisy measurement, and `OPS` (operations/sec) is the throughput view. Prefer `Min` or `Median` over `Mean` when the machine is noisy.

### Groups & parametrization

Group related benchmarks so pytest-benchmark prints a side-by-side comparison and relative multipliers within the group:

```python
import pytest

@pytest.mark.benchmark(group="encode")
def test_encode_current(benchmark):
    benchmark(encode_current, 37.7749, -122.4194)

@pytest.mark.benchmark(group="encode")
def test_encode_candidate(benchmark):
    benchmark(encode_candidate, 37.7749, -122.4194)
```

Parametrize to see how cost scales with input size:

```python
import pytest

@pytest.mark.parametrize("input_size", [10, 100, 1000])
def test_bulk_encode(benchmark, input_size):
    points = [(37.7749, -122.4194)] * input_size
    benchmark(bulk_encode, points)
```

`--benchmark-group-by` regroups the report by `group`, `param`, `func`, or a combination (e.g. `--benchmark-group-by=param`).

### Comparing runs

Persist results, then diff a later run against them.

```bash
# Save this run under a named baseline (also autosaves to .benchmarks/)
uv run pytest tests/ --benchmark-only --benchmark-save=baseline

# Later, compare the current run against the most recent saved run
uv run pytest tests/ --benchmark-only --benchmark-compare

# Compare against a specific saved run by name or number
uv run pytest tests/ --benchmark-only --benchmark-compare=baseline
```

Inspect saved runs directly without re-running:

```bash
uv run pytest-benchmark list                 # list stored runs
uv run pytest-benchmark compare 0001 0002    # diff two stored runs
```

Saved runs live under `.benchmarks/` as JSON, keyed by machine and commit — commit these or store them as CI artifacts to build history.

### Guarding against regressions in CI

Make the build fail when a benchmark slows past a threshold. `--benchmark-compare-fail` takes a column and a tolerance; `min:5%` means fail if the minimum is more than 5% slower than the baseline.

```bash
uv run pytest tests/ --benchmark-only \
  --benchmark-compare \
  --benchmark-compare-fail=min:5%
```

Absolute thresholds work too (`mean:0.001` fails if mean regresses by more than 1ms). Typical CI flow:

```bash
# 1. On the base branch / main, save a baseline (restored from cache or artifact)
uv run pytest tests/ --benchmark-only --benchmark-save=main

# 2. On the PR, run and fail on a >10% median regression vs that baseline
uv run pytest tests/ --benchmark-only \
  --benchmark-compare=main \
  --benchmark-compare-fail=median:10%
```

Practical notes: pin the runner (benchmarks are meaningless across heterogeneous CI hardware), keep the tolerance loose enough to absorb runner noise (5–10%), and cache/restore `.benchmarks/` between jobs so the baseline persists. Use `--benchmark-disable-gc` for steadier numbers.

### timeit for micro-benchmarks

For a one-off snippet where a full pytest benchmark is overkill, `timeit` is the stdlib answer. It disables the GC and loops enough times to get a stable figure.

```bash
uv run python -m timeit -s "from mymod import encode" "encode(37.7749, -122.4194)"
```

In code, `repeat` gives several samples — take the minimum, since higher numbers are just interference:

```python
import timeit

samples = timeit.repeat(
    stmt="encode(37.7749, -122.4194)",
    setup="from mymod import encode",
    repeat=5,
    number=10000,
)
print(min(samples) / 10000)  # seconds per call
```

Keep setup in the `setup` argument so import and construction costs stay out of the timed loop. Use timeit for comparing two implementations of a tiny expression; use pytest-benchmark when you want assertions, grouping, and regression tracking.

### airspeed velocity (asv)

For tracking performance across your commit history over time (not just pass/fail in one CI run), asv runs a benchmark suite against many git commits and publishes an interactive HTML dashboard of trends — the standard tool for library-wide performance history.

```bash
uv add --dev asv
uv run asv run                 # benchmark the current commit
uv run asv run HASH1..HASH2    # benchmark a range of commits
uv run asv continuous main HEAD  # compare two commits, flag regressions
uv run asv publish             # build the trend dashboard
uv run asv preview             # serve it locally
```

Benchmarks live in a `benchmarks/` directory as timing (`time_*`), memory (`mem_*`/`peakmem_*`), or tracking (`track_*`) methods on classes. Reach for asv when you want a long-run performance graph across releases; pytest-benchmark remains the better fit for per-PR regression gating.

## Profiling

Deep dive on finding where time and memory actually go. Always profile before optimizing; the bottleneck is rarely where you guess.

### cProfile + pstats

Deterministic profiler built into the stdlib. Counts every call, so it inflates overhead on call-heavy code but gives exact call counts.

```bash
# Sort by cumulative time (time in a function + everything it calls)
uv run python -m cProfile -s cumulative script.py

# Sort by total time (time in the function body itself, excluding callees)
uv run python -m cProfile -s tottime script.py

# Save raw stats for later analysis
uv run python -m cProfile -o profile.stats script.py
```

Read a saved `.stats` file with `pstats`:

```python
import pstats
from pstats import SortKey

stats = pstats.Stats("profile.stats")
stats.strip_dirs().sort_stats(SortKey.CUMULATIVE).print_stats(20)

# Who calls the hot function, and who it calls
stats.print_callers("encode")
stats.print_callees("encode")
```

Profile a region in code instead of the whole script:

```python
import cProfile, pstats

with cProfile.Profile() as pr:
    result = my_function()

pstats.Stats(pr).sort_stats("tottime").print_stats(10)
```

Reading the columns:

| Column | Meaning |
|--------|---------|
| `ncalls` | Call count (`20/4` = 20 calls, 4 primitive after recursion) |
| `tottime` | Time in the function body only — high here means the function itself is slow |
| `cumtime` | Time including callees — high here means it drives a slow subtree |
| `percall` | tottime or cumtime divided by ncalls |

Rule of thumb: high `tottime` means optimize this function; high `cumtime` with low `tottime` means the cost is downstream — follow the call tree.

### PyInstrument

Statistical, wall-clock profiler. Samples the stack on an interval, so it captures I/O and sleep (which cProfile misses) with negligible overhead, and collapses uninteresting frames into a readable call tree. Times reflect real elapsed time, not just CPU.

```bash
uv run pyinstrument script.py

# Interactive HTML flame view in the browser
uv run pyinstrument -r html -o profile.html script.py

# Speedscope format for the speedscope.app viewer
uv run pyinstrument -r speedscope -o profile.json script.py
```

Programmatic use for a specific region:

```python
from pyinstrument import Profiler

profiler = Profiler()
profiler.start()
result = my_function()
profiler.stop()

print(profiler.output_text(unicode=True, color=True))
```

Or as a context manager:

```python
from pyinstrument import Profiler

with Profiler() as profiler:
    result = my_function()
profiler.print()
```

Reading the tree: indentation is the call stack, and each line shows wall-clock seconds and the percentage of total runtime. Follow the largest percentages down until the number stops dropping — that frame is where the time is spent. Because it is statistical, sub-millisecond functions may not appear; that is intentional noise reduction, not a bug.

Use PyInstrument first for a fast, honest picture of wall-clock cost; drop to cProfile when you need exact call counts.

### Memory: memray

Tracks every allocation (including in C extensions) and produces flame graphs and leak reports. Best tool for "why does this use so much RAM" and native-allocation questions.

```bash
uv add --dev memray

# Record allocations to a binary file
uv run memray run -o output.bin script.py

# Render an allocation flame graph
uv run memray flamegraph output.bin

# Only allocations still live at exit — the leak view
uv run memray flamegraph --leaks output.bin

# Terminal summary and a live table of the biggest allocators
uv run memray summary output.bin
uv run memray table output.bin

# Watch memory live while the program runs
uv run memray run --live script.py
```

Reading it: the flame graph width is bytes allocated, and stacks show the allocation path. The default view counts total allocations over the run (churn/peak); `--leaks` restricts to memory never freed, which is what you want when hunting an actual leak. A growing `--leaks` graph across a longer run points straight at the retaining call site.

### Memory: tracemalloc

Stdlib allocation tracker. No dependency, pure-Python allocations only, and its snapshot/diff API makes it the right tool for pinpointing growth between two moments — e.g. across one iteration of a loop that leaks.

```python
import tracemalloc

tracemalloc.start()

# ... run the code under test ...

snapshot = tracemalloc.take_snapshot()

for stat in snapshot.statistics("lineno")[:10]:
    print(stat)
```

Diff two snapshots to isolate what grew between them:

```python
import tracemalloc

tracemalloc.start()
snapshot1 = tracemalloc.take_snapshot()

run_one_cycle()

snapshot2 = tracemalloc.take_snapshot()

for stat in snapshot2.compare_to(snapshot1, "lineno")[:10]:
    print(stat)  # shows +size / +count deltas per line
```

If the diff line grows every cycle, that line is retaining memory. Prefer tracemalloc for reproducible in-process leak hunts; reach for memray when the allocations are in C code or you want a flame graph.

### line_profiler

Line-by-line timing for a single hot function once profiling has already told you which function to look at. Overhead is high, so scope it tightly with `@profile`.

```bash
uv add --dev line_profiler
```

Decorate the target function with `@profile` (injected by the tool — no import needed) and run under `kernprof`:

```python
@profile
def encode(latitude, longitude):
    ...
```

```bash
uv run kernprof -l -v script.py
```

Or profile explicitly without editing source:

```python
from line_profiler import LineProfiler

profiler = LineProfiler()
wrapped = profiler(encode)
wrapped(37.7749, -122.4194)
profiler.print_stats()
```

Reading the output: `% Time` is the share of the function's runtime spent on each line — scan that column for the one or two lines that dominate. `Hits` reveals unexpected loop counts; `Per Hit` reveals a line that is cheap once but called constantly.

### Choosing a tool

| Question | Tool |
|----------|------|
| Where does wall-clock time go? | PyInstrument |
| Exact call counts / call graph | cProfile + pstats |
| Which line in this function is slow? | line_profiler |
| Peak memory / native allocations / flame graph | memray |
| What grew between two points (in-process leak) | tracemalloc |

Workflow: PyInstrument or cProfile to find the hot function, then line_profiler to find the hot line; memray for peak-memory questions, tracemalloc to diff a leaking cycle.
