# Contributing

## Local checks

```sh
moon fmt
moon check --target all --deny-warn
moon test --target all
moon test --target all --release
moon build --target native
moon build web --target wasm
moon build web/demo --target js
```

## Benchmarks

Regenerate the graded cases and run the native release CLI:

```sh
python scripts/generate_benchmarks.py
moon build cmd/moonnest --target native --release
_build/native/release/build/cmd/moonnest/moonnest.exe benchmark bench --workers 4 --repeat 3 --check --max-ms 120000 --max-memory-mb 4096 --max-unplaced 10000
python scripts/verify_performance.py
python scripts/benchmark_nfp.py
```

Benchmark results are evidence for performance changes, not a replacement for correctness tests.
