# Changelog

## 0.3.3

- Raised the CI-pinned MoonBit toolchain to `1.0.0-rc3+59b6157b9` and synchronized README toolchain metadata.
- Added a runnable `examples/library_api` package and made the README library API example self-contained.
- Added unit tests for NFP chunk partitioning, empty parallel NFP tasks, and time/candidate budget exhaustion checks.
- Published the `Return errors for area overflow` and `Propagate inset errors` fixes to mooncakes (previously unreleased since 0.3.2).

## 0.3.2

- Added deterministic `max_candidates` budgets across search, local improvement, and compression.
- Added native multi-process `nfp --all-regions --workers N` with stable task ordering and raw JSON chunk merging.
- Added single-region and unique-orientation NFP APIs.
- Re-tuned graded benchmarks to deterministic node/candidate budgets; parallel records and layouts now match serial output.
- Measured 24,960-region NFP parallelism at 1.33x with identical JSON.
- Included Apache-2.0 LICENSE and third-party notices in release archives; synchronized module metadata to 0.3.2.
- Made benchmark scripts select the native executable on Windows, Linux, and macOS.

## 0.3.1

- Reused inflated obstacle geometry across candidate scoring, reducing the 10-rectangle profile from 26.16s to 0.30s.
- Enforced the global deadline inside local improvement and compression loops.
- Kept deterministic layout output and all correctness tests unchanged.

## 0.3.0

- Added normalized non-orthogonal no-fit regions with exact floating-point membership contours.
- Added true beam search, non-orthogonal local improvement, deterministic benchmark workers, and peak-memory reporting.
- Added machine envelopes, grain direction, rotation setup costs, part edge clearance, and search time budgets.
- Added independent layout verification, weighted cutting-path planning, and due-date/setup-cost production scheduling.
- Added graded benchmarks, repeat/p95 reporting, performance gates, telemetry, and release packaging.
