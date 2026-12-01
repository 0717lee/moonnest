const sample = {
  sheet: {
    contour: [
      { x: 0, y: 0 }, { x: 40, y: 0 },
      { x: 40, y: 20 }, { x: 0, y: 20 },
    ],
    holes: [],
  },
  parts: [
    {
      id: "rectangle",
      quantity: 6,
      contours: [[
        { x: 0, y: 0 }, { x: 10, y: 0 },
        { x: 10, y: 10 }, { x: 0, y: 10 },
      ]],
      holes: [],
    },
  ],
  gap: 0,
  margin: 0,
  rotations: { step_degrees: 90 },
};

const input = document.querySelector("#input");
const output = document.querySelector("#output");
const svg = document.querySelector("#svg");
input.value = JSON.stringify(sample, null, 2);

function render(layout) {
  svg.replaceChildren();
  if (!layout || !Array.isArray(layout.contours)) return;
  const colors = ["#2563eb", "#ea580c", "#059669", "#9333ea", "#db2777", "#0891b2"];
  const node = document.createElementNS("http://www.w3.org/2000/svg", "svg");
  node.setAttribute("viewBox", `0 0 ${layout.width} ${layout.height}`);
  const background = document.createElementNS("http://www.w3.org/2000/svg", "rect");
  background.setAttribute("width", "100%");
  background.setAttribute("height", "100%");
  background.setAttribute("fill", "#f8fafc");
  node.append(background);
  const byContour = new Map((layout.placements || []).map((p) => [p.contour_index, p]));
  const groups = new Map();
  layout.contours.forEach((contour, index) => {
    const placement = byContour.get(index);
    const part = placement?.part || 0;
    if (!groups.has(part)) groups.set(part, []);
    groups.get(part).push(contour.map((p, i) => `${i ? "L" : "M"}${p.x} ${p.y}`).join(" ") + "Z");
  });
  for (const [part, paths] of groups) {
    const path = document.createElementNS("http://www.w3.org/2000/svg", "path");
    path.setAttribute("fill", colors[part % colors.length]);
    path.setAttribute("fill-rule", "evenodd");
    path.setAttribute("d", paths.join(" "));
    node.append(path);
  }
  svg.append(node);
}

async function run(kind) {
  const fn = globalThis[kind];
  if (!fn) {
    output.textContent = "MoonNest JS module not loaded";
    return;
  }
  try {
    const result = fn(input.value);
    output.textContent = JSON.stringify(JSON.parse(result), null, 2);
    if (kind === "moonnestNest") render(JSON.parse(result));
  } catch (error) {
    output.textContent = String(error);
  }
}

document.querySelector("#nest").addEventListener("click", () => run("moonnestNest"));
document.querySelector("#nfp").addEventListener("click", () => run("moonnestNfp"));
document.querySelector("#inspect").addEventListener("click", () => run("moonnestInspect"));
