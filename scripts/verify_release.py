import argparse
import hashlib
import json
import re
import sys
import zipfile
from pathlib import Path

root = Path(__file__).resolve().parents[1]
version = (root / "VERSION").read_text(encoding="utf-8").strip()
required = [
    "VERSION",
    "README.md",
    "README.zh-CN.md",
    "CHANGELOG.md",
    "LICENSE",
    "THIRD_PARTY_NOTICES.txt",
]


def sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def verify_archive(path):
    errors = []
    with zipfile.ZipFile(path) as archive:
        names = set(archive.namelist())
        for name in required:
            if name not in names:
                errors.append(f"missing {name}")
        if "VERSION" in names:
            archived_version = archive.read("VERSION").decode("utf-8").strip()
            if archived_version != version:
                errors.append(f"VERSION {archived_version!r} != {version!r}")
        binary = "moonnest.exe" if "windows" in path.name else "moonnest"
        if binary not in names:
            errors.append(f"missing {binary}")
        if not any(name.startswith(("examples/", "examples\\")) for name in names):
            errors.append("missing examples directory")
        if "README.md" in names:
            english = archive.read("README.md").decode("utf-8")
            if "[中文](README.zh-CN.md)" not in english:
                errors.append("README.md missing Chinese language link")
            if "README.zh-CN.mbt.md" in english:
                errors.append("README.md contains source-only language link")
        if "README.zh-CN.md" in names:
            chinese = archive.read("README.zh-CN.md").decode("utf-8")
            if "[English](README.md)" not in chinese:
                errors.append("README.zh-CN.md missing English language link")
            if "README.mbt.md" in chinese:
                errors.append("README.zh-CN.md contains source-only language link")
    return errors


def main():
    parser = argparse.ArgumentParser(description="Verify MoonNest release archives and write SHA256SUMS.")
    parser.add_argument("directory", nargs="?", default="dist")
    parser.add_argument("--write-sums", action="store_true")
    args = parser.parse_args()
    directory = Path(args.directory)
    if not directory.is_absolute():
        directory = root / directory
    archives = sorted(directory.glob("moonnest-*.zip"))
    if not archives:
        raise SystemExit(f"no MoonNest archives found in {directory}")
    results = []
    failed = False
    for archive in archives:
        errors = verify_archive(archive)
        failed = failed or bool(errors)
        results.append({"archive": archive.name, "sha256": sha256(archive), "errors": errors})
    sums_path = directory / "SHA256SUMS"
    if args.write_sums:
        sums_path.write_text(
            "".join(f"{item['sha256']}  {item['archive']}\n" for item in results),
            encoding="utf-8",
        )
    elif sums_path.exists():
        recorded = {}
        for line in sums_path.read_text(encoding="utf-8").splitlines():
            match = re.fullmatch(r"([0-9a-fA-F]{64})\s+(.+)", line)
            if match:
                recorded[match.group(2)] = match.group(1).lower()
        for item in results:
            if recorded.get(item["archive"]) != item["sha256"]:
                item["errors"].append("SHA256SUMS mismatch")
                failed = True
    print(json.dumps({"version": version, "archives": results, "ok": not failed}, ensure_ascii=False, indent=2))
    if failed:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
