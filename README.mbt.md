# MoonNest

[English](README.md) | [中文](README.zh-CN.mbt.md)

MoonNest is a deterministic polygon nesting library and command-line tool for
MoonBit. It quantizes decimal JSON geometry to an integer grid, generates
rotation and translation candidates, and verifies placements with exact polygon
predicates.

## Install

Add the library to another MoonBit module (requires `moonc` `1.0.0-rc3` or newer):

```sh
moon add 0717lee/moonnest@0.3.3
```

To run commands from a source checkout, run them from the repository root.

## Run

```sh
moon run cmd/moonnest -- nest examples/demo.json -o layout.json --svg layout.svg --stats
moon run cmd/moonnest -- nfp examples/demo.json --all-regions --workers 4 -o nfp.json
moon run cmd/moonnest -- validate examples/demo.json
moon run cmd/moonnest -- inspect examples/demo.json --pretty
moon run cmd/moonnest -- benchmark examples --workers 4 -o benchmark.json
moon run cmd/moonnest -- verify examples/demo.json -o verification.json
moon run cmd/moonnest -- cut examples/demo.json -o cutting.json --svg cutting.svg
moon run cmd/moonnest -- schedule examples/production.json --format json
moon run cmd/moonnest -- version
```

Both `nest` and `nfp` accept `--precision 0..6`; the default is three fractional
digits. Use `-` for standard input or output. `nest` supports JSON, SVG, CSV and
text output, `--config`, `--explain`, `--debug-svg` and `--pretty`.

## Input format

```json
{
  "sheet": {
    "contour": [
      { "x": 0, "y": 0 },
      { "x": 100, "y": 0 },
      { "x": 100, "y": 60 },
      { "x": 0, "y": 60 }
    ],
    "holes": []
  },
  "parts": [
    {
      "id": "bracket",
      "quantity": 4,
      "contours": [
        [
          { "x": 0, "y": 0 },
          { "x": 20, "y": 0 },
          { "x": 20, "y": 10 },
          { "x": 0, "y": 10 }
        ]
      ],
      "holes": [
        [
          { "x": 4, "y": 2 },
          { "x": 8, "y": 2 },
          { "x": 8, "y": 8 },
          { "x": 4, "y": 8 }
        ]
      ]
    }
  ],
  "gap": 0.75,
  "margin": 1,
  "rotations": { "step_degrees": 15 }
}
```

Contours are closed rings of at least three points. `sheet.holes` and
`parts[].holes` default to empty. Multiple filled islands can be supplied in
`contours`. Coordinates, `gap`, and `margin` are quantized before geometry
operations. The supported coordinate range is ±1,000,000,000 grid units per
axis.

`rotations.step_degrees` must be zero or divide 90. Zero enables rotations every
five degrees; 90 enables right angles. Identical rotated geometries are
deduplicated.

### Inventory, fixed instances and quality regions

A `sheets` array can replace the single `sheet` field:

```json
{
  "sheets": [
    {
      "id": "small",
      "quantity": 1,
      "cost": 1,
      "contour": [{ "x": 0, "y": 0 }, { "x": 10, "y": 0 }, { "x": 10, "y": 10 }, { "x": 0, "y": 10 }],
      "holes": []
    }
  ],
  "parts": []
}
```

Fixed instances and preoccupied material are expressed in sheet coordinates:

```json
{
  "fixed": [
    { "part": 0, "sheet": 0, "rotation_degrees": 0, "x": 0, "y": 0 }
  ],
  "preoccupied": [
    { "sheet": 0, "contours": [[{ "x": 20, "y": 0 }, { "x": 30, "y": 0 }, { "x": 30, "y": 10 }, { "x": 20, "y": 10 }]] }
  ]
}
```

Quality regions use `kind` values `forbidden`, `restricted`, `high_value`, and
`defect`. Restricted regions list eligible part indices in `parts`; weighted
regions influence deterministic candidate scoring.

### Part rules and suites

Each part may define:

```json
{
  "rules": {
    "rotations": [0, 90],
    "mirror": true,
    "priority": 10,
    "sheets": [0],
    "min_quantity": 1,
    "group": "kit",
    "label": "bracket",
    "metadata": { "material": "steel" }
  }
}
```

Suites place inner parts into holes of an outer part:

```json
{
  "suites": [{ "id": "assembly", "outer": 0, "inner": [1] }]
}
```

### Manufacturing constraints

`machine` validates stock against a machine envelope. Part rules accept
`grain_degrees`, `grain_tolerance_degrees`, `rotation_setup_cost`, and
`edge_clearance`. `cutting` configures the weighted rapid-travel/pierce objective,
safe height, lead-in, and lead-out. `production` defines machines and dated jobs
for deterministic due-date/setup-cost scheduling.

```json
{
  "machine": { "id": "laser-1", "max_width": 500, "max_height": 400 },
  "cutting": {
    "rapid_weight": 1,
    "cut_weight": 0.1,
    "pierce_weight": 1,
    "pierce_cost": 1,
    "safe_height": 5,
    "lead_in": 2,
    "lead_out": 2
  },
  "production": {
    "machines": [{ "id": "laser-1", "available_minute": 0 }],
    "jobs": [
      {
        "id": "job-1",
        "part": 0,
        "quantity": 10,
        "due_minute": 480,
        "priority": 10,
        "setup_group": "steel",
        "duration_minutes": 120,
        "setup_minutes": 15
      }
    ],
    "due_weight": 1,
    "setup_weight": 1
  }
}
```

### Spacing and search

`gap` and `margin` remain uniform defaults. `margin` also accepts
`{ "top": 0, "right": 0, "bottom": 0, "left": 0 }`. Additional controls are:

- `parts[].gap`: symmetric part-level clearance override.
- `pair_gaps`: symmetric overrides between two part indices.
- `hole_clearance`: safety clearance around sheet holes.
- `join`: `miter`, `bevel`, `square`, or `round`.
- `strategies`: independent `order`, `gravity`, and `scoring` combinations.
- `budget`: `max_nodes`, `max_backtracks`, `beam_width`, `workers`, `max_milliseconds`, and `max_candidates`.

```json
{
  "strategies": [
    { "order": "area", "gravity": "left_bottom", "scoring": "distance" },
    { "order": "longest_side", "gravity": "right_bottom", "scoring": "composite" }
  ],
  "budget": { "max_nodes": 1000, "max_backtracks": 4, "beam_width": 2, "workers": 4, "max_candidates": 500000 }
}
```

## Geometry and search

- Parts are normalized into counterclockwise outer contours and clockwise
  holes. Sheet holes are excluded from the usable region.
- `margin` insets the sheet outline. `gap` expands placed material before sheet
  containment and pairwise collision checks.
- Candidate sources include sheet corners, vertex contacts, NFP edges, hole
  interiors, and fixed points.
- Orthogonal geometry uses exact grid decomposition for no-fit regions,
  collision predicates, and unused-material reporting.
- Non-orthogonal no-fit queries use convex decomposition, Minkowski sums, and a
  normalized union boundary with clockwise holes. `NoFitRegion::contains`
  applies nonzero winding to the pre-display-quantization floating-point
  boundary and treats contour contact as allowed. JSON, CLI, and web outputs
  expose both integer `contours` and floating-point `exact_contours`. The library
  field uses grid units; JSON divides it by the nesting scale to emit input units.
- Search supports priority ordering, multiple deterministic strategies, bounded
  backtracking, true beam search, left/bottom or alternate-corner compaction,
  local reinsertion, rotation replay, instance swaps, and suite nesting.
- Local improvement supports non-orthogonal material and never moves fixed
  instances.
- Fixed instances participate in collision and quality checks but are never
  moved by search or compaction.
- `nest_with_transforms_async` can run independent strategies concurrently under
  `budget.workers`; the synchronous API remains serial for compatibility.
- `budget.max_milliseconds` is a global deadline shared by all strategies and
  bounds search and post-processing. Layout JSON reports
  deterministic `cache_hits`; CLI `--stats` reports elapsed time, and
  `--timeout-ms` overrides the input budget.
- CLI `benchmark --workers N` runs independent inputs in separate native
  processes, merges results by input index, and reports `peak_memory_bytes`.
- CLI `nfp --all-regions --workers N` partitions ordered part/rotation tasks into
  native subprocesses and merges raw JSON chunks in serial task order.
- `max_candidates` bounds total candidate evaluations across search, local
  improvement, and compression without relying on wall-clock timing.

## Output format

`Layout::to_json` emits:

- `width`, `height`, `precision`, `area2`, and `quality_cost`.
- `contours` and legacy contour-level `placements`.
- Stable `instances` with part sequence, sheet, transform, anchors, contour and
  hole indices, and fixed/searched origin.
- Per-sheet `sheets` with inventory identity, utilization, hole area, clearance
  area, unused area, and unused contours.
- Structured `unplaced_details`, material `report`, compaction statistics,
  strategy summaries, winning strategy, search budget, nodes, and backtracks.
- Resolved `suites` hierarchy.
- `cache_hits` and the complete search budget, including `max_milliseconds`.
  CLI `--stats` and benchmark reports include elapsed time.

`Layout::to_svg` produces a standalone SVG. `NestingResult::to_debug_svg` adds
source anchors, local anchors, and translation vectors.

## Library API

The complete runnable example is checked in at
[`examples/library_api`](examples/library_api/). From the repository root, run
`moon run examples/library_api`. To use it in your own module, create a package
directory with these two files:

`moon.pkg`:

```moon.pkg
import {
  "0717lee/moonnest",
}

pkgtype(kind: "executable")
```

`main.mbt`:

```moonbit nocheck
///|
async fn main {
  let input_json : Json = {
    "sheet": {
      "contour": [
        { "x": 0, "y": 0 },
        { "x": 40, "y": 0 },
        { "x": 40, "y": 30 },
        { "x": 0, "y": 30 },
      ],
      "holes": [],
    },
    "parts": [
      {
        "id": "bracket",
        "quantity": 2,
        "contours": [
          [
            { "x": 0, "y": 0 },
            { "x": 12, "y": 0 },
            { "x": 12, "y": 8 },
            { "x": 0, "y": 8 },
          ],
        ],
        "holes": [],
      },
      {
        "id": "plate",
        "quantity": 1,
        "contours": [
          [
            { "x": 0, "y": 0 },
            { "x": 10, "y": 0 },
            { "x": 10, "y": 6 },
            { "x": 0, "y": 6 },
          ],
        ],
        "holes": [],
      },
    ],
    "gap": 0.5,
    "margin": 1,
    "rotations": { "step_degrees": 90 },
  }
  let problem = @moonnest.Problem::from_json(input_json, precision={
    digits: Some(3),
  })
  let result = @moonnest.nest_with_transforms(problem)
  let parallel_result = @moonnest.nest_with_transforms_async(problem)
  let layout_json = result.layout.to_json()
  let svg = result.layout.to_svg()
  let debug_svg = result.to_debug_svg()
  let regions = @moonnest.no_fit_regions(problem)
  let orientations = @moonnest.no_fit_orientations(problem, 0)
  let region = @moonnest.no_fit_region_for(problem, 0, 1, 0, 0)
  let diagnostics = @moonnest.diagnose_geometry(problem)
  let has_region = match region {
    Some(_) => true
    None => false
  }
  println("placed=\{result.layout.instances.length()}")
  println("parallel_placed=\{parallel_result.layout.instances.length()}")
  println("layout_json_chars=\{layout_json.stringify().length()}")
  println("svg_chars=\{svg.length()} debug_svg_chars=\{debug_svg.length()}")
  println(
    "regions=\{regions.length()} orientations=\{orientations.length()} has_region=\{has_region} diagnostics=\{diagnostics.length()}",
  )
}
```

`PlacementTransform::to_sheet`, `to_output`, and `to_source` share one anchor
model. Right-angle transforms round-trip exactly; arbitrary-angle transforms
use the same deterministic grid rounding as placement.

## Web package

The `web` package is a thin JSON wrapper around the native engine:

```sh
moon build web --target wasm
moon build web/demo --target js
```

It exports `nest_json`, `nfp_regions_json`, and `inspect_json`. After building the
JS demo, open `web/demo/index.html` in a browser to edit JSON, run nesting,
inspect complete NFP regions, and render the resulting layout.

## Examples

`examples/` contains rectangle packing, concave parts, hole suites, multi-sheet
inventory, fixed/preoccupied layouts, spacing controls, multi-strategy search,
and the runnable `examples/library_api` program.

## Tests and build

CI pins MoonBit compiler `1.0.0-rc3+59b6157b9`. The published package is
[`0717lee/moonnest@0.3.3`](https://mooncakes.io/docs/0717lee/moonnest).

```sh
moon fmt
moon check --target all --deny-warn
moon test --target all
moon test --target all --release
moon build --target native
moon build web --target wasm
moon build web/demo --target js
moon build cmd/moonnest --target native --release
python scripts/generate_benchmarks.py
```

Tests cover public APIs, geometry diagnostics, exact NFP membership, anchors,
spacing, inventory, fixed instances, quality regions, strategies, budgets,
compaction, local improvement, suites, JSON/SVG serialization, determinism, and
CLI parsing, manufacturing constraints, cutting paths, scheduling, layout
verification, time budgets, and telemetry.

`bench/` contains graded 10/50/100/300-instance cases plus multi-sheet and
multi-rotation workloads. Benchmarks use deterministic node and candidate budgets,
so parallel execution changes elapsed time but not placement or work counters.
`benchmark --repeat N` reports mean, p50, p95, minimum, maximum, and peak memory.
`--check` enforces `--max-ms`, `--max-memory-mb`, `--min-utilization-pct`, and
`--max-unplaced` gates.

```sh
moon run cmd/moonnest -- benchmark bench --workers 4 --repeat 3 --check \
  --max-ms 120000 --max-memory-mb 4096 --max-unplaced 10000
python scripts/verify_performance.py
python scripts/benchmark_nfp.py
```

Current Windows release baseline with the generated budgets:

| Case | Placed | Unplaced | Elapsed |
| --- | ---: | ---: | ---: |
| 10 rectangles | 10 | 0 | 0.29s |
| 50 mixed | 50 | 0 | 2.96s |
| 100 hole parts | 71 | 29 | 3.77s |
| 300 stress | 79 | 221 | 5.66s |
| Multi-sheet | 60 | 0 | 3.36s |
| Multi-rotation | 30 | 0 | 34.68s |

The six-case serial benchmark completed in `51.32s`; four benchmark processes
completed it in `35.98s` (`1.43x`) with identical deterministic records. The
24,960-region NFP benchmark completed in `1.37s` serially and `1.02s` with four
workers (`1.35x`), with byte-identical JSON. These cases establish a reproducible
baseline, not a production placement-quality guarantee.

## Limitations

MoonNest is a deterministic heuristic packer, not a global optimizer or a proof
of optimal utilization. Non-orthogonal NFP `contours` are quantized to the
configured integer grid; `exact_contours` are pre-display-quantization
floating-point boundaries, not mathematically exact rational rings. Library
strategy concurrency follows MoonBit runtime scheduling, while CLI benchmark and
NFP subprocess parallelism are the validated CPU-scaling paths. Wall-clock
deadlines are cooperative; `max_candidates` is the deterministic work limit.
