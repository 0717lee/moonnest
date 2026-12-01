import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "bench"


def rect(x, y, width, height):
    return [
        {"x": x, "y": y},
        {"x": x + width, "y": y},
        {"x": x + width, "y": y + height},
        {"x": x, "y": y + height},
    ]


def part(part_id, quantity, contour, holes=None):
    return {
        "id": part_id,
        "quantity": quantity,
        "contours": [contour],
        "holes": holes or [],
    }


def write(name, sheet, parts, **extra):
    value = {
        "sheet": sheet,
        "parts": parts,
        "gap": 0.5,
        "margin": 1,
        "rotations": {"step_degrees": 90},
        "budget": {"max_nodes": 100, "max_backtracks": 0, "beam_width": 1, "workers": 1, "max_milliseconds": 0, "max_candidates": 500000},
    }
    value.update(extra)
    (OUT / name).write_text(json.dumps(value, indent=2) + "\n", encoding="utf-8")


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    write(
        "10_rect.json",
        {"contour": rect(0, 0, 200, 150), "holes": []},
        [part("small", 6, rect(0, 0, 20, 10)), part("large", 4, rect(0, 0, 30, 15))],
    )
    write(
        "50_mixed.json",
        {"contour": rect(0, 0, 400, 300), "holes": []},
        [
            part("bar", 20, rect(0, 0, 30, 8)),
            part("block", 20, rect(0, 0, 18, 18)),
            part("ell", 10, [
                {"x": 0, "y": 0}, {"x": 24, "y": 0}, {"x": 24, "y": 6},
                {"x": 6, "y": 6}, {"x": 6, "y": 24}, {"x": 0, "y": 24},
            ]),
        ],
    )
    write(
        "100_holes.json",
        {"contour": rect(0, 0, 500, 400), "holes": []},
        [
            part("frame", 25, rect(0, 0, 40, 40), [rect(10, 10, 20, 20)]),
            part("insert", 25, rect(0, 0, 12, 12)),
            part("strip", 25, rect(0, 0, 50, 6)),
            part("square", 25, rect(0, 0, 16, 16)),
        ],
    )
    write(
        "300_stress.json",
        {"contour": rect(0, 0, 1000, 800), "holes": []},
        [
            part("a", 100, rect(0, 0, 24, 8)),
            part("b", 100, rect(0, 0, 12, 18)),
            part("c", 100, rect(0, 0, 16, 16)),
        ],
        budget={"max_nodes": 80, "max_backtracks": 0, "beam_width": 1, "workers": 1, "max_milliseconds": 0, "max_candidates": 500000},
    )
    write(
        "multi_sheet.json",
        {"contour": rect(0, 0, 300, 220), "holes": []},
        [part("panel", 30, rect(0, 0, 36, 18)), part("clip", 30, rect(0, 0, 10, 10))],
        sheets=[
            {"id": "alpha", "quantity": 1, "cost": 1, "contour": rect(0, 0, 300, 220), "holes": []},
            {"id": "beta", "quantity": 1, "cost": 1.2, "contour": rect(0, 0, 260, 200), "holes": []},
        ],
    )
    write(
        "rotations.json",
        {"contour": rect(0, 0, 360, 260), "holes": []},
        [
            part("wedge", 10, [
                {"x": 0, "y": 0}, {"x": 28, "y": 4}, {"x": 8, "y": 22},
            ]),
            part("plate", 20, rect(0, 0, 22, 14)),
        ],
        rotations={"step_degrees": 45},
        budget={"max_nodes": 100, "max_backtracks": 0, "beam_width": 1, "workers": 1, "max_milliseconds": 0, "max_candidates": 500000},
    )


if __name__ == "__main__":
    main()
