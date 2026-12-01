import json
import subprocess
import time
from pathlib import Path

root = Path(__file__).resolve().parents[1]
exe = root / "_build" / "native" / "release" / "build" / "cmd" / "moonnest" / "moonnest"
if not exe.exists():
    exe = exe.with_suffix(".exe")


def benchmark(workers, output):
    start = time.perf_counter()
    subprocess.run(
        [str(exe), "benchmark", str(root / "bench"), "--workers", str(workers), "--repeat", "1", "--output", str(output)],
        check=True,
    )
    return time.perf_counter() - start


def stable_rows(rows):
    return [
        {key: value for key, value in row.items() if key not in ("elapsed_ms", "peak_memory_bytes", "elapsed_p50_ms", "elapsed_p95_ms", "elapsed_min_ms", "elapsed_max_ms")}
        for row in rows
    ]


serial_path = root / "_build" / "perf_serial.json"
parallel_path = root / "_build" / "perf_parallel.json"
serial_seconds = benchmark(1, serial_path)
parallel_seconds = benchmark(4, parallel_path)
serial = json.loads(serial_path.read_text(encoding="utf-8"))
parallel = json.loads(parallel_path.read_text(encoding="utf-8"))
stable = stable_rows(serial) == stable_rows(parallel)
speedup = serial_seconds / parallel_seconds

layout_paths = []
for index in range(2):
    output = root / "_build" / f"perf_layout_{index}.json"
    subprocess.run([str(exe), "nest", str(root / "examples" / "production.json"), "-o", str(output)], check=True)
    layout_paths.append(output)
identical_layout = layout_paths[0].read_bytes() == layout_paths[1].read_bytes()

print("benchmark_cases", len(serial))
print("serial_s", round(serial_seconds, 3))
print("parallel_s", round(parallel_seconds, 3))
print("speedup", round(speedup, 2))
print("stable_records", stable)
print("identical_layout", identical_layout)
if not stable or not identical_layout or speedup < 1.03:
    raise SystemExit(1)
