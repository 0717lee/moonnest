import json
import re
import sys
from pathlib import Path

root = Path(__file__).resolve().parents[1]
pairs = [
    ("README.md", "README.zh-CN.md"),
    ("README.mbt.md", "README.zh-CN.mbt.md"),
]


def blocks(text):
    return re.findall(r"\x60\x60\x60.*?\x60\x60\x60", text, re.S)


def relative_links(text):
    links = re.findall(r"\[[^\]]+\]\(([^)]+)\)", text)
    return {link for link in links if not re.match(r"https?://", link) and not link.startswith("#")}


def missing_local_targets(text):
    return sorted(link for link in relative_links(text) if not (root / link).exists())


def main():
    results = []
    failed = False
    for english_name, chinese_name in pairs:
        english = (root / english_name).read_text(encoding="utf-8")
        chinese = (root / chinese_name).read_text(encoding="utf-8")
        checks = {
            "code_blocks_match": blocks(english) == blocks(chinese),
            "english_links_chinese": chinese_name in english,
            "chinese_links_english": english_name in chinese,
            "english_local_links_exist": not missing_local_targets(english),
            "chinese_local_links_exist": not missing_local_targets(chinese),
        }
        failed = failed or not all(checks.values())
        results.append({"pair": [english_name, chinese_name], "checks": checks})
    print(json.dumps({"ok": not failed, "pairs": results}, ensure_ascii=False, indent=2))
    if failed:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
