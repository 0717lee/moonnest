import json
import subprocess
import time
from pathlib import Path

root = Path(__file__).resolve().parents[1]
exe = root / "_build" / "native" / "release" / "build" / "cmd" / "moonnest" / "moonnest"
if not exe.exists():
    exe = exe.with_suffix(".exe")
case = root / "bench" / "nfp" / "many.json"


def run(workers, output):
    start = time.perf_counter()
    subprocess.run(
        [str(exe), "nfp", str(case), "--all-regions", "--precision", "0", "--workers", str(workers), "-o", str(output)],
        check=True,
    )
    return time.perf_counter() - start


serial_out = root / "_build" / "nfp_serial.json"
parallel_out = root / "_build" / "nfp_parallel.json"
serial_seconds = run(1, serial_out)
parallel_seconds = run(4, parallel_out)
serial = json.loads(serial_out.read_text(encoding="utf-8"))
parallel = json.loads(parallel_out.read_text(encoding="utf-8"))
print("regions", len(serial))
print("serial_s", round(serial_seconds, 3))
print("parallel_s", round(parallel_seconds, 3))
print("speedup", round(serial_seconds / parallel_seconds, 2))
print("identical", serial == parallel)
