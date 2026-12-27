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
