///|
fn json_rect(x : Int32, y : Int32, width : Int32, height : Int32) -> Json {
  Json([
    { "x": Json(x), "y": Json(y) },
    { "x": Json(x + width), "y": Json(y) },
    { "x": Json(x + width), "y": Json(y + height) },
    { "x": Json(x), "y": Json(y + height) },
  ])
}

///|
fn path_rect(
  x : Int64,
  y : Int64,
  width : Int64,
  height : Int64,
) -> @moonclip.Path64 {
  [
    @moonclip.Point64::new(x, y),
    @moonclip.Point64::new(x + width, y),
    @moonclip.Point64::new(x + width, y + height),
    @moonclip.Point64::new(x, y + height),
  ]
}

///|
fn test_rules(
  rotations : Array[Int32]?,
  mirror : Bool,
  priority : Int32,
  sheets : Array[Int32]?,
  min_quantity : Int32,
  group : String?,
) -> @nest.PartRules {
  {
    rotations,
    mirror,
    priority,
    sheets,
    min_quantity,
    group,
    label: None,
    metadata: [],
    grain_degrees: None,
    grain_tolerance_degrees: 0,
    rotation_setup_cost: 0.0,
    edge_clearance: 0.0,
  }
}

///|
fn spacing_problem(
  sheet : @nest.Stock,
  parts : Array[@nest.Part],
  gap : Double,
  margin : Double,
  sheet_margin : @nest.SheetMargin?,
  pair_gaps : Array[@nest.PairGap],
  hole_clearance : Double,
  join : @nest.GapJoin,
) -> @nest.Problem {
  {
    sheet,
    sheets: None,
    parts,
    gap,
    margin,
    sheet_margin,
    pair_gaps,
    hole_clearance,
    join,
    fixed: [],
    preoccupied: [],
    quality_regions: [],
    strategies: None,
    budget: @nest.SearchBudget::default(),
    suites: [],
    precision: Some({ digits: Some(0), }),
    rotations: { step_degrees: 90, },
    machine: None,
    cutting: None,
    production: None,
  }
}

///|
fn inventory_problem(
  sheets : Array[@nest.SheetSpec],
  parts : Array[@nest.Part],
) -> @nest.Problem {
  {
    sheet: sheets[0].stock,
    sheets: Some(sheets),
    parts,
    gap: 0.0,
    margin: 0.0,
    sheet_margin: None,
    pair_gaps: [],
    hole_clearance: 0.0,
    join: @nest.GapJoin::Miter,
    fixed: [],
    preoccupied: [],
    quality_regions: [],
    strategies: None,
    budget: @nest.SearchBudget::default(),
    suites: [],
    precision: Some({ digits: Some(0), }),
    rotations: { step_degrees: 90, },
    machine: None,
    cutting: None,
    production: None,
  }
}

///|
fn with_fixed(
  problem : @nest.Problem,
  fixed : Array[@nest.FixedPlacement],
  preoccupied : Array[@nest.PreoccupiedRegion],
) -> @nest.Problem {
  {
    sheet: problem.sheet,
    sheets: problem.sheets,
    parts: problem.parts,
    gap: problem.gap,
    margin: problem.margin,
    sheet_margin: problem.sheet_margin,
    pair_gaps: problem.pair_gaps,
    hole_clearance: problem.hole_clearance,
    join: problem.join,
    fixed,
    preoccupied,
    quality_regions: problem.quality_regions,
    strategies: problem.strategies,
    budget: problem.budget,
    suites: problem.suites,
    precision: problem.precision,
    rotations: problem.rotations,
    machine: problem.machine,
    cutting: problem.cutting,
    production: problem.production,
  }
}

///|
fn with_quality(
  problem : @nest.Problem,
  regions : Array[@nest.QualityRegion],
) -> @nest.Problem {
  {
    sheet: problem.sheet,
    sheets: problem.sheets,
    parts: problem.parts,
    gap: problem.gap,
    margin: problem.margin,
    sheet_margin: problem.sheet_margin,
    pair_gaps: problem.pair_gaps,
    hole_clearance: problem.hole_clearance,
    join: problem.join,
    fixed: problem.fixed,
    preoccupied: problem.preoccupied,
    quality_regions: regions,
    strategies: problem.strategies,
    budget: problem.budget,
    suites: problem.suites,
    precision: problem.precision,
    rotations: problem.rotations,
    machine: problem.machine,
    cutting: problem.cutting,
    production: problem.production,
  }
}

///|
fn with_strategies(
  problem : @nest.Problem,
  strategies : Array[@nest.SearchStrategy],
) -> @nest.Problem {
  {
    sheet: problem.sheet,
    sheets: problem.sheets,
    parts: problem.parts,
    gap: problem.gap,
    margin: problem.margin,
    sheet_margin: problem.sheet_margin,
    pair_gaps: problem.pair_gaps,
    hole_clearance: problem.hole_clearance,
    join: problem.join,
    fixed: problem.fixed,
    preoccupied: problem.preoccupied,
    quality_regions: problem.quality_regions,
    strategies: Some(strategies),
    budget: problem.budget,
    suites: problem.suites,
    precision: problem.precision,
    rotations: problem.rotations,
    machine: problem.machine,
    cutting: problem.cutting,
    production: problem.production,
  }
}

///|
fn with_budget(
  problem : @nest.Problem,
  budget : @nest.SearchBudget,
) -> @nest.Problem {
  {
    sheet: problem.sheet,
    sheets: problem.sheets,
    parts: problem.parts,
    gap: problem.gap,
    margin: problem.margin,
    sheet_margin: problem.sheet_margin,
    pair_gaps: problem.pair_gaps,
    hole_clearance: problem.hole_clearance,
    join: problem.join,
    fixed: problem.fixed,
    preoccupied: problem.preoccupied,
    quality_regions: problem.quality_regions,
    strategies: problem.strategies,
    budget,
    suites: problem.suites,
    precision: problem.precision,
    rotations: problem.rotations,
    machine: problem.machine,
    cutting: problem.cutting,
    production: problem.production,
  }
}

///|
fn with_suites(
  problem : @nest.Problem,
  suites : Array[@nest.SuiteSpec],
) -> @nest.Problem {
  {
    sheet: problem.sheet,
    sheets: problem.sheets,
    parts: problem.parts,
    gap: problem.gap,
    margin: problem.margin,
    sheet_margin: problem.sheet_margin,
    pair_gaps: problem.pair_gaps,
    hole_clearance: problem.hole_clearance,
    join: problem.join,
    fixed: problem.fixed,
    preoccupied: problem.preoccupied,
    quality_regions: problem.quality_regions,
    strategies: problem.strategies,
    budget: problem.budget,
    suites,
    precision: problem.precision,
    rotations: problem.rotations,
    machine: problem.machine,
    cutting: problem.cutting,
    production: problem.production,
  }
}

///|
fn fixture(
  sheet_width : Int32,
  sheet_height : Int32,
  quantity : Int32,
  gap~ : Double = 0.0,
  margin~ : Double = 0.0,
  rotations~ : Json = { "step_degrees": 90 },
) -> Json {
  {
    "sheet": {
      "contour": json_rect(0, 0, sheet_width, sheet_height),
      "holes": Json::array([]),
    },
    "parts": Json::array([
      {
        "id": "rectangle",
        "quantity": Json(quantity),
        "contours": Json::array([json_rect(0, 0, 10, 10)]),
        "holes": Json::array([]),
      },
    ]),
    "gap": Json(gap),
    "margin": Json(margin),
    "rotations": rotations,
  }
}

///|
test "rectangles fill a sheet without overlap" {
  let stats : Array[@nest.Stats] = []
  let layout = @nest.nest(
    @nest.Problem::from_json(fixture(20, 10, 2), precision={ digits: Some(3), }),
    stats~,
  )
  assert_eq(layout.placements.length(), 2)
  assert_eq(layout.unplaced.length(), 0)
  assert_eq(layout.area2, 400_000_000L)
  assert_eq(layout.width, 20.0)
  assert_eq(layout.height, 10.0)
  assert_eq(stats[0].placements, 2)
  assert_true(
    @nest.contact(layout.contours[0], [layout.contours[1]]) is Ok(@nest.Clear) ||
    @nest.contact(layout.contours[0], [layout.contours[1]]) is Ok(@nest.Touch),
  )
}

///|
test "sheet inventory reports placed and unplaced instances" {
  let part : @nest.Part = {
    id: "square",
    quantity: 2,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let one_sheet = inventory_problem(
    [
      {
        id: "only",
        stock: { contour: path_rect(0L, 0L, 10L, 10L), holes: [], },
        quantity: 1,
        cost: 1.0,
      },
    ],
    [part],
  )
  let first = @nest.nest(one_sheet)
  assert_eq(first.placements.length(), 1)
  assert_eq(first.unplaced, [0])
  assert_eq(first.sheets.length(), 1)
  assert_eq(first.sheets[0].instance_ids, [0])
  assert_eq(first.sheets[0].material_area2, 200L)
  assert_eq(first.sheets[0].used_area2, 200L)
  assert_eq(first.sheets[0].utilization, 1.0)
  assert_eq(first.sheets[0].unused.length(), 0)
  let two_sheets = inventory_problem(
    [
      {
        id: "only",
        stock: { contour: path_rect(0L, 0L, 10L, 10L), holes: [], },
        quantity: 2,
        cost: 1.0,
      },
    ],
    [part],
  )
  let second = @nest.nest(two_sheets)
  assert_eq(second.placements.length(), 2)
  assert_eq(second.unplaced.length(), 0)
  assert_eq(second.sheets.length(), 2)
  assert_eq(second.sheets[0].instance_ids, [0])
  assert_eq(second.sheets[1].instance_ids, [1])
  assert_eq(second.placements[0].sheet, 0)
  assert_eq(second.placements[1].sheet, 1)
  assert_eq(second.placements[0].instance_id, 0)
  assert_eq(second.placements[1].instance_id, 1)
  assert_eq(second.to_json(), @nest.nest(two_sheets).to_json())
}

///|
test "multi-sheet area overflow returns an error" {
  let stock : @nest.Stock = {
    contour: path_rect(
      -1_000_000_000L, -1_000_000_000L, 2_000_000_000L, 2_000_000_000L,
    ),
    holes: [],
  }
  let part : @nest.Part = {
    id: "full-sheet",
    quantity: 2,
    contours: [stock.contour],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let problem = inventory_problem(
    [
      { id: "first", stock, quantity: 1, cost: 1.0, },
      { id: "second", stock, quantity: 1, cost: 1.0, },
    ],
    [part],
  )
  let problem = with_fixed(
    problem,
    [
      {
        part: 0,
        sheet: 0,
        rotation_degrees: 0,
        mirrored: false,
        translation_x: -1_000_000_000L,
        translation_y: -1_000_000_000L,
      },
      {
        part: 0,
        sheet: 1,
        rotation_degrees: 0,
        mirrored: false,
        translation_x: -1_000_000_000L,
        translation_y: -1_000_000_000L,
      },
    ],
    [],
  )
  let mut overflow = ""
  ignore(@nest.nest(problem)) catch {
    @nest.JsonError(message) => overflow = message
    @nest.PlacementFailed(_) => ()
  }
  assert_eq(overflow, "layout area exceeds Int64")
}

///|
test "different sheet sizes keep placement and collision state isolated" {
  let part : @nest.Part = {
    id: "square",
    quantity: 2,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let problem = inventory_problem(
    [
      {
        id: "small",
        stock: { contour: path_rect(0L, 0L, 5L, 5L), holes: [], },
        quantity: 1,
        cost: 1.0,
      },
      {
        id: "large",
        stock: { contour: path_rect(0L, 0L, 10L, 10L), holes: [], },
        quantity: 1,
        cost: 2.0,
      },
    ],
    [part],
  )
  let layout = @nest.nest(problem)
  assert_eq(layout.placements.length(), 1)
  assert_eq(layout.unplaced, [0])
  assert_eq(layout.placements[0].sheet, 1)
  assert_eq(layout.sheets[0].instance_ids.length(), 0)
  assert_eq(layout.sheets[0].used_area2, 0L)
  assert_eq(layout.sheets[0].unused.length(), 1)
  assert_eq(layout.sheets[1].instance_ids, [0])
}

///|
test "sheet inventory parses from JSON" {
  let value = fixture_two_parts()
  guard value is Object(fields) else { fail("expected an object") }
  fields["sheets"] = Json([
    {
      "id": Json("first"),
      "quantity": Json(2),
      "cost": Json(1.5),
      "contour": json_rect(0, 0, 40, 20),
      "holes": Json::array([]),
    },
    {
      "id": Json("second"),
      "quantity": Json(1),
      "cost": Json(2.5),
      "contour": json_rect(0, 0, 20, 40),
      "holes": Json::array([]),
    },
  ])
  let problem = @nest.Problem::from_json(value, precision={ digits: Some(3), })
  let sheets = problem.sheets.unwrap()
  assert_eq(sheets.length(), 2)
  assert_eq(sheets[0].id, "first")
  assert_eq(sheets[0].quantity, 2)
  assert_eq(sheets[0].cost, 1.5)
  assert_eq(sheets[1].id, "second")
}

///|
test "fixed instances consume quantity and remain stationary" {
  let part : @nest.Part = {
    id: "square",
    quantity: 2,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 20L, 10L), holes: [], },
    [part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let problem = with_fixed(
    base,
    [
      {
        part: 0,
        sheet: 0,
        rotation_degrees: 0,
        mirrored: false,
        translation_x: 0L,
        translation_y: 0L,
      },
    ],
    [],
  )
  let result = @nest.nest_with_transforms(problem)
  assert_eq(result.layout.placements.length(), 2)
  assert_eq(result.layout.unplaced.length(), 0)
  assert_eq(result.layout.placements[0].origin, @nest.PlacementOrigin::Fixed)
  assert_eq(result.layout.placements[1].origin, @nest.PlacementOrigin::Searched)
  assert_eq(result.transforms[0].origin, @nest.PlacementOrigin::Fixed)
  assert_eq(result.transforms[0].translation_x, 0L)
  assert_eq(result.transforms[0].translation_y, 0L)
  assert_eq(result.layout.to_json(), @nest.nest(problem).to_json())
}

///|
test "fixed placement conflicts are rejected" {
  let part : @nest.Part = {
    id: "square",
    quantity: 2,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 20L, 10L), holes: [], },
    [part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let fixed : Array[@nest.FixedPlacement] = [
    {
      part: 0,
      sheet: 0,
      rotation_degrees: 0,
      mirrored: false,
      translation_x: 0L,
      translation_y: 0L,
    },
    {
      part: 0,
      sheet: 0,
      rotation_degrees: 0,
      mirrored: false,
      translation_x: 0L,
      translation_y: 0L,
    },
  ]
  let mut failed = false
  ignore(@nest.nest(with_fixed(base, fixed, []))) catch {
    @nest.PlacementFailed(_) => failed = true
    @nest.JsonError(_) => ()
  }
  assert_true(failed)
}

///|
test "preoccupied regions participate in candidate search" {
  let part : @nest.Part = {
    id: "square",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 20L, 10L), holes: [], },
    [part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let problem = with_fixed(base, [], [
    { sheet: 0, contours: [path_rect(0L, 0L, 10L, 10L)], },
  ])
  let layout = @nest.nest(problem)
  assert_eq(layout.placements.length(), 1)
  let min_x = layout.contours[0]
    .iter()
    .map(fn(point) { point.x })
    .fold(init=9_223_372_036_854_775_807L, fn(a, b) {
      if a < b {
        a
      } else {
        b
      }
    })
  assert_eq(min_x, 10L)
  assert_eq(layout.sheets[0].unused.length(), 0)
}

///|
test "fixed placements can target a specific inventory sheet" {
  let part : @nest.Part = {
    id: "square",
    quantity: 2,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = inventory_problem(
    [
      {
        id: "first",
        stock: { contour: path_rect(0L, 0L, 10L, 10L), holes: [], },
        quantity: 1,
        cost: 1.0,
      },
      {
        id: "second",
        stock: { contour: path_rect(0L, 0L, 10L, 10L), holes: [], },
        quantity: 1,
        cost: 1.0,
      },
    ],
    [part],
  )
  let problem = with_fixed(
    base,
    [
      {
        part: 0,
        sheet: 1,
        rotation_degrees: 0,
        mirrored: false,
        translation_x: 0L,
        translation_y: 0L,
      },
    ],
    [],
  )
  let layout = @nest.nest(problem)
  assert_eq(layout.placements.length(), 2)
  assert_eq(layout.placements[0].sheet, 0)
  assert_eq(layout.placements[0].origin, @nest.PlacementOrigin::Searched)
  assert_eq(layout.placements[1].sheet, 1)
  assert_eq(layout.placements[1].origin, @nest.PlacementOrigin::Fixed)
}

///|
test "fixed and preoccupied input parses from JSON" {
  let value = fixture(20, 10, 2)
  guard value is Object(fields) else { fail("expected an object") }
  fields["fixed"] = Json([
    {
      "part": Json(0),
      "sheet": Json(0),
      "rotation_degrees": Json(0),
      "x": Json(0.0),
      "y": Json(0.0),
    },
  ])
  fields["preoccupied"] = Json([
    { "sheet": Json(0), "contours": Json::array([json_rect(10, 0, 10, 10)]) },
  ])
  let problem = @nest.Problem::from_json(value, precision={ digits: Some(3), })
  assert_eq(problem.fixed.length(), 1)
  assert_eq(problem.fixed[0].translation_x, 0L)
  assert_eq(problem.preoccupied.length(), 1)
  assert_eq(problem.preoccupied[0].contours.length(), 1)
}

///|
test "part rotation rules override the global policy" {
  let part : @nest.Part = {
    id: "bar",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 20L)],
    holes: [],
    gap: None,
    rules: test_rules(Some([0]), false, 0, None, 0, None),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 10L, 20L), holes: [], },
    [part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  assert_eq(@nest.nest(base).placements[0].rotation_degrees, 0)
  let rotated_part : @nest.Part = {
    id: part.id,
    quantity: part.quantity,
    contours: part.contours,
    holes: part.holes,
    gap: part.gap,
    rules: test_rules(Some([90]), false, 0, None, 0, None),
  }
  let rotated = spacing_problem(
    base.sheet,
    [rotated_part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  assert_eq(@nest.nest(rotated).placements.length(), 0)
}

///|
test "part priority controls scarce sheet allocation" {
  let large : @nest.Part = {
    id: "large",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: test_rules(None, false, 0, None, 0, None),
  }
  let small : @nest.Part = {
    id: "small",
    quantity: 1,
    contours: [path_rect(0L, 0L, 6L, 6L)],
    holes: [],
    gap: None,
    rules: test_rules(None, false, 10, None, 0, None),
  }
  let problem = spacing_problem(
    { contour: path_rect(0L, 0L, 10L, 10L), holes: [], },
    [large, small],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let layout = @nest.nest(problem)
  assert_eq(layout.placements.length(), 1)
  assert_eq(layout.placements[0].part, 1)
  assert_eq(layout.unplaced, [0])
}

///|
test "part sheet rules and minimum quantities are enforced" {
  let part : @nest.Part = {
    id: "large",
    quantity: 1,
    contours: [path_rect(0L, 0L, 15L, 15L)],
    holes: [],
    gap: None,
    rules: test_rules(None, false, 0, Some([1]), 1, None),
  }
  let problem = inventory_problem(
    [
      {
        id: "small",
        stock: { contour: path_rect(0L, 0L, 10L, 10L), holes: [], },
        quantity: 1,
        cost: 1.0,
      },
      {
        id: "large",
        stock: { contour: path_rect(0L, 0L, 20L, 20L), holes: [], },
        quantity: 1,
        cost: 1.0,
      },
    ],
    [part],
  )
  let layout = @nest.nest(problem)
  assert_eq(layout.placements.length(), 1)
  assert_eq(layout.placements[0].sheet, 1)
  let impossible = inventory_problem(
    [
      {
        id: "small",
        stock: { contour: path_rect(0L, 0L, 10L, 10L), holes: [], },
        quantity: 1,
        cost: 1.0,
      },
    ],
    [part],
  )
  let mut failed = false
  ignore(@nest.nest(impossible)) catch {
    @nest.PlacementFailed(_) => failed = true
    @nest.JsonError(_) => ()
  }
  assert_true(failed)
}

///|
test "group rules require complete placement" {
  let first : @nest.Part = {
    id: "first",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: test_rules(None, false, 0, None, 0, Some("kit")),
  }
  let second : @nest.Part = {
    id: "second",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: test_rules(None, false, 0, None, 0, Some("kit")),
  }
  let one_sheet = spacing_problem(
    { contour: path_rect(0L, 0L, 10L, 10L), holes: [], },
    [first, second],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let mut failed = false
  ignore(@nest.nest(one_sheet)) catch {
    @nest.PlacementFailed(_) => failed = true
    @nest.JsonError(_) => ()
  }
  assert_true(failed)
  let two_sheets = inventory_problem(
    [
      {
        id: "first",
        stock: { contour: path_rect(0L, 0L, 10L, 10L), holes: [], },
        quantity: 2,
        cost: 1.0,
      },
    ],
    [first, second],
  )
  assert_eq(@nest.nest(two_sheets).placements.length(), 2)
}

///|
test "mirror rules round-trip fixed geometry and appear in NFP results" {
  let part : @nest.Part = {
    id: "ell",
    quantity: 1,
    contours: [
      [
        @moonclip.Point64::new(0L, 0L),
        @moonclip.Point64::new(10L, 0L),
        @moonclip.Point64::new(10L, 2L),
        @moonclip.Point64::new(2L, 2L),
        @moonclip.Point64::new(2L, 10L),
        @moonclip.Point64::new(0L, 10L),
      ],
    ],
    holes: [],
    gap: None,
    rules: test_rules(None, true, 0, None, 0, None),
  }
  let other : @nest.Part = {
    id: "other",
    quantity: 1,
    contours: [path_rect(0L, 0L, 5L, 5L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 30L, 30L), holes: [], },
    [part, other],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let problem = with_fixed(
    base,
    [
      {
        part: 0,
        sheet: 0,
        rotation_degrees: 0,
        mirrored: true,
        translation_x: 0L,
        translation_y: 0L,
      },
    ],
    [],
  )
  let result = @nest.nest_with_transforms(problem) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  assert_eq(result.transforms[0].mirrored, true)
  for point in part.contours[0] {
    assert_eq(
      result.transforms[0].to_source(result.transforms[0].to_output(point)),
      point,
    )
  }
  let regions = @nest.no_fit_regions(base) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  assert_true(regions.any(fn(region) { region.moving_mirrored }))
}

///|
test "forbidden quality regions remove material from candidate search" {
  let part : @nest.Part = {
    id: "square",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 20L, 10L), holes: [], },
    [part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let problem = with_quality(base, [
    {
      sheet: 0,
      kind: @nest.QualityKind::Forbidden,
      contours: [path_rect(0L, 0L, 10L, 10L)],
      parts: [],
      weight: 1.0,
    },
  ])
  let layout = @nest.nest(problem)
  assert_eq(layout.placements.length(), 1)
  let min_x = layout.contours[0]
    .iter()
    .map(fn(point) { point.x })
    .fold(init=9_223_372_036_854_775_807L, fn(a, b) {
      if a < b {
        a
      } else {
        b
      }
    })
  assert_eq(min_x, 10L)
}

///|
test "restricted quality regions enforce part eligibility" {
  let first : @nest.Part = {
    id: "first",
    quantity: 1,
    contours: [path_rect(0L, 0L, 6L, 6L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let second : @nest.Part = {
    id: "second",
    quantity: 1,
    contours: [path_rect(0L, 0L, 6L, 6L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 20L, 10L), holes: [], },
    [first, second],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let problem = with_quality(base, [
    {
      sheet: 0,
      kind: @nest.QualityKind::PartRestricted,
      contours: [path_rect(0L, 0L, 10L, 10L)],
      parts: [1],
      weight: 1.0,
    },
  ])
  let layout = @nest.nest(problem)
  assert_eq(layout.placements.length(), 2)
  for placement in layout.placements {
    let contour = layout.contours[placement.contour_index]
    let min_x = contour
      .iter()
      .map(fn(point) { point.x })
      .fold(init=9_223_372_036_854_775_807L, fn(a, b) {
        if a < b {
          a
        } else {
          b
        }
      })
    if placement.part == 0 {
      assert_true(min_x >= 10L)
    } else {
      assert_true(min_x < 10L)
    }
  }
}

///|
test "high value regions influence deterministic candidate scoring" {
  let part : @nest.Part = {
    id: "square",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 20L, 10L), holes: [], },
    [part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let problem = with_quality(base, [
    {
      sheet: 0,
      kind: @nest.QualityKind::HighValue,
      contours: [path_rect(10L, 0L, 10L, 10L)],
      parts: [],
      weight: 100.0,
    },
  ])
  let layout = @nest.nest(problem)
  let min_x = layout.contours[0]
    .iter()
    .map(fn(point) { point.x })
    .fold(init=9_223_372_036_854_775_807L, fn(a, b) {
      if a < b {
        a
      } else {
        b
      }
    })
  assert_eq(min_x, 10L)
  assert_true(layout.quality_cost < 0L)
}

///|
test "defect regions remain placeable and report a quality cost" {
  let part : @nest.Part = {
    id: "square",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 10L, 10L), holes: [], },
    [part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let problem = with_quality(base, [
    {
      sheet: 0,
      kind: @nest.QualityKind::Defect,
      contours: [path_rect(0L, 0L, 10L, 10L)],
      parts: [],
      weight: 2.0,
    },
  ])
  let layout = @nest.nest(problem)
  assert_eq(layout.placements.length(), 1)
  assert_eq(layout.quality_cost, 400L)
}

///|
test "stable instances separate contour and hole indices" {
  let part : @nest.Part = {
    id: "holed",
    quantity: 2,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [path_rect(2L, 2L, 2L, 2L)],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let problem = spacing_problem(
    { contour: path_rect(0L, 0L, 30L, 20L), holes: [], },
    [part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let layout = @nest.nest(problem) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  assert_eq(layout.instances.length(), 2)
  assert_eq(layout.instances[0].instance_id, 0)
  assert_eq(layout.instances[1].instance_id, 1)
  assert_eq(layout.instances[0].part_instance_index, 0)
  assert_eq(layout.instances[1].part_instance_index, 1)
  for instance in layout.instances {
    assert_eq(instance.contour_indices.length(), 2)
    assert_eq(instance.hole_indices.length(), 1)
    assert_true(instance.contour_indices.contains(instance.hole_indices[0]))
  }
  let json = layout.to_json()
  assert_true(json.stringify().contains("\"instances\""))
  assert_true(json.stringify().contains("\"report\""))
}

///|
test "unplaced details distinguish size sheet and occupancy failures" {
  let oversized : @nest.Part = {
    id: "oversized",
    quantity: 1,
    contours: [path_rect(0L, 0L, 20L, 20L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let too_large = spacing_problem(
    { contour: path_rect(0L, 0L, 10L, 10L), holes: [], },
    [oversized],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  assert_eq(
    @nest.nest(too_large).unplaced_details[0].reason,
    @nest.UnplacedReason::TooLarge,
  )
  let restricted : @nest.Part = {
    id: "restricted",
    quantity: 1,
    contours: [path_rect(0L, 0L, 5L, 5L)],
    holes: [],
    gap: None,
    rules: test_rules(None, false, 0, Some([3]), 0, None),
  }
  let no_sheet = spacing_problem(
    { contour: path_rect(0L, 0L, 10L, 10L), holes: [], },
    [restricted],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  assert_eq(
    @nest.nest(no_sheet).unplaced_details[0].reason,
    @nest.UnplacedReason::NoAllowedSheet,
  )
  let first : @nest.Part = {
    id: "first",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let second : @nest.Part = {
    id: "second",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let occupied = spacing_problem(
    { contour: path_rect(0L, 0L, 10L, 10L), holes: [], },
    [first, second],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  assert_eq(
    @nest.nest(occupied).unplaced_details[0].reason,
    @nest.UnplacedReason::Occupied,
  )
}

///|
test "material reports separate holes gaps and unused area" {
  let part : @nest.Part = {
    id: "square",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: Some(1.0),
    rules: @nest.PartRules::default(),
  }
  let problem = spacing_problem(
    {
      contour: path_rect(0L, 0L, 20L, 20L),
      holes: [path_rect(15L, 15L, 2L, 2L)],
    },
    [part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let layout = @nest.nest(problem)
  assert_eq(layout.report.hole_area2, 8L)
  assert_true(layout.report.gap_area2 > 0L)
  assert_true(layout.report.unused_area2 > 0L)
  assert_eq(layout.report.part_totals.length(), 1)
  assert_eq(layout.report.part_totals[0].count, 1)
  assert_eq(layout.report.part_totals[0].area2, 200L)
  assert_eq(layout.sheets[0].hole_area2, 8L)
  assert_eq(layout.sheets[0].gap_area2, layout.report.gap_area2)
  assert_eq(layout.sheets[0].unused_area2, layout.report.unused_area2)
}

///|
test "multiple strategies produce stable summaries and a winner" {
  let square : @nest.Part = {
    id: "square",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let bar : @nest.Part = {
    id: "bar",
    quantity: 1,
    contours: [path_rect(0L, 0L, 6L, 15L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 10L, 15L), holes: [], },
    [square, bar],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let problem = with_strategies(base, [
    {
      order: @nest.PartOrder::Area,
      gravity: @nest.Gravity::LeftBottom,
      scoring: @nest.CandidateScoring::Distance,
    },
    {
      order: @nest.PartOrder::LongestSide,
      gravity: @nest.Gravity::LeftBottom,
      scoring: @nest.CandidateScoring::Distance,
    },
  ])
  let layout = @nest.nest(problem)
  assert_eq(layout.strategy_summaries.length(), 2)
  assert_eq(layout.strategy_summaries[0].area2, 200L)
  assert_eq(layout.strategy_summaries[1].area2, 180L)
  assert_eq(layout.winning_strategy, 0)
  assert_eq(layout.to_json(), @nest.nest(problem).to_json())
}

///|
test "gravity strategies place parts toward the selected corner" {
  let part : @nest.Part = {
    id: "square",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 20L, 20L), holes: [], },
    [part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let problem = with_strategies(base, [
    {
      order: @nest.PartOrder::Area,
      gravity: @nest.Gravity::RightBottom,
      scoring: @nest.CandidateScoring::Distance,
    },
  ])
  let layout = @nest.nest(problem)
  let min_x = layout.contours[0]
    .iter()
    .map(fn(point) { point.x })
    .fold(init=9_223_372_036_854_775_807L, fn(a, b) {
      if a < b {
        a
      } else {
        b
      }
    })
  let min_y = layout.contours[0]
    .iter()
    .map(fn(point) { point.y })
    .fold(init=9_223_372_036_854_775_807L, fn(a, b) {
      if a < b {
        a
      } else {
        b
      }
    })
  assert_eq(min_x, 10L)
  assert_eq(min_y, 0L)
}

///|
test "node budget returns the current layout with structured exhaustion" {
  let part : @nest.Part = {
    id: "square",
    quantity: 3,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 20L, 10L), holes: [], },
    [part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let problem = with_budget(base, {
    max_nodes: 2,
    max_backtracks: 0,
    beam_width: 1,
    workers: 1,
    max_milliseconds: 0L,
    max_candidates: 0,
  })
  let layout = @nest.nest(problem)
  assert_true(layout.budget_exhausted)
  assert_true(layout.placements.length() > 0)
  assert_true(layout.unplaced_details.length() > 0)
  assert_eq(
    layout.unplaced_details[0].reason,
    @nest.UnplacedReason::BudgetExhausted,
  )
}

///|
test "bounded backtracking reports rollback work" {
  let part : @nest.Part = {
    id: "square",
    quantity: 2,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 10L, 10L), holes: [], },
    [part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let problem = with_budget(base, {
    max_nodes: 3,
    max_backtracks: 1,
    beam_width: 1,
    workers: 1,
    max_milliseconds: 0L,
    max_candidates: 0,
  })
  let layout = @nest.nest(problem)
  assert_true(layout.backtracks > 0)
  assert_true(layout.budget_exhausted)
  assert_eq(layout.placements.length(), 1)
  assert_eq(layout.unplaced.length(), 1)
}

///|
test "suite members nest inside outer holes with a resolved hierarchy" {
  let outer : @nest.Part = {
    id: "frame",
    quantity: 1,
    contours: [path_rect(0L, 0L, 20L, 20L)],
    holes: [path_rect(8L, 8L, 4L, 4L)],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let inner : @nest.Part = {
    id: "insert",
    quantity: 1,
    contours: [path_rect(0L, 0L, 4L, 4L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 30L, 30L), holes: [], },
    [outer, inner],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let problem = with_suites(base, [{ id: "assembly", outer: 0, inner: [1], }])
  let layout = @nest.nest(problem)
  assert_eq(layout.instances.length(), 2)
  assert_eq(layout.area2, 800L)
  assert_eq(layout.suites.length(), 1)
  assert_eq(layout.suites[0].outer_instance, 0)
  assert_eq(layout.suites[0].inner_instances, [1])
  let mut inner_contour = -1
  for placement in layout.placements {
    if placement.part == 1 {
      inner_contour = placement.contour_index
    }
  }
  assert_true(inner_contour >= 0)
  let contour = layout.contours[inner_contour]
  let min_x = contour
    .iter()
    .map(fn(point) { point.x })
    .fold(init=9_223_372_036_854_775_807L, fn(a, b) {
      if a < b {
        a
      } else {
        b
      }
    })
  let min_y = contour
    .iter()
    .map(fn(point) { point.y })
    .fold(init=9_223_372_036_854_775_807L, fn(a, b) {
      if a < b {
        a
      } else {
        b
      }
    })
  assert_eq(min_x, 8L)
  assert_eq(min_y, 8L)
}

///|
test "offset sheets report no unused material when fully occupied" {
  let part : @nest.Part = {
    id: "square",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let problem = spacing_problem(
    { contour: path_rect(100L, 50L, 10L, 10L), holes: [], },
    [part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let layout = @nest.nest(problem)
  assert_eq(layout.placements.length(), 1)
  assert_eq(layout.sheets[0].unused_area2, 0L)
  assert_eq(layout.report.unused_area2, 0L)
}

///|
test "minimum quantity counts instances rather than contours" {
  let frame : @nest.Part = {
    id: "frame",
    quantity: 2,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [path_rect(2L, 2L, 2L, 2L)],
    gap: None,
    rules: test_rules(None, false, 0, None, 2, None),
  }
  let problem = spacing_problem(
    { contour: path_rect(0L, 0L, 10L, 10L), holes: [], },
    [frame],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let mut failed = false
  ignore(@nest.nest(problem)) catch {
    @nest.PlacementFailed(_) => failed = true
    @nest.JsonError(_) => ()
  }
  assert_true(failed)
}

///|
test "suite hierarchy excludes inserts larger than the outer hole" {
  let outer : @nest.Part = {
    id: "frame",
    quantity: 1,
    contours: [path_rect(0L, 0L, 20L, 20L)],
    holes: [path_rect(8L, 8L, 4L, 4L)],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let inner : @nest.Part = {
    id: "insert",
    quantity: 1,
    contours: [path_rect(0L, 0L, 6L, 6L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 40L, 40L), holes: [], },
    [outer, inner],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let layout = @nest.nest(
    with_suites(base, [{ id: "assembly", outer: 0, inner: [1], }]),
  )
  assert_eq(layout.suites.length(), 0)
}

///|
test "suite children preserve relative translation during compaction" {
  let outer : @nest.Part = {
    id: "frame",
    quantity: 2,
    contours: [path_rect(0L, 0L, 20L, 20L)],
    holes: [path_rect(8L, 8L, 4L, 4L)],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let inner : @nest.Part = {
    id: "insert",
    quantity: 2,
    contours: [path_rect(0L, 0L, 4L, 4L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 60L, 40L), holes: [], },
    [outer, inner],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let layout = @nest.nest(
    with_suites(base, [{ id: "assembly", outer: 0, inner: [1], }]),
  )
  assert_eq(layout.suites.length(), 2)
  for suite in layout.suites {
    let parent = layout.instances[suite.outer_instance]
    let child = layout.instances[suite.inner_instances[0]]
    assert_eq(child.translation_x - parent.translation_x, 8L)
    assert_eq(child.translation_y - parent.translation_y, 8L)
  }
}

///|
test "beam search retains the second-ranked placement when it enables more parts" {
  let first : @nest.Part = {
    id: "first",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: test_rules(None, false, 10, None, 0, None),
  }
  let second : @nest.Part = {
    id: "second",
    quantity: 1,
    contours: [path_rect(0L, 0L, 20L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 30L, 10L), holes: [], },
    [first, second],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let with_region = with_quality(base, [
    {
      sheet: 0,
      kind: @nest.QualityKind::HighValue,
      contours: [path_rect(10L, 0L, 10L, 10L)],
      parts: [],
      weight: 1_000.0,
    },
  ])
  let greedy = with_budget(with_region, {
    max_nodes: 100,
    max_backtracks: 0,
    beam_width: 1,
    workers: 1,
    max_milliseconds: 0L,
    max_candidates: 0,
  })
  assert_eq(@nest.nest(greedy).instances.length(), 1)
  let beam = with_budget(with_region, {
    max_nodes: 100,
    max_backtracks: 0,
    beam_width: 2,
    workers: 1,
    max_milliseconds: 0L,
    max_candidates: 0,
  })
  let layout = @nest.nest(beam)
  assert_eq(layout.instances.length(), 2)
  assert_eq(layout.unplaced.length(), 0)
}

///|
async test "parallel strategies match serial output byte for byte" {
  let part : @nest.Part = {
    id: "square",
    quantity: 6,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let base = spacing_problem(
    { contour: path_rect(0L, 0L, 40L, 20L), holes: [], },
    [part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let strategies = with_strategies(base, [
    {
      order: @nest.PartOrder::Area,
      gravity: @nest.Gravity::LeftBottom,
      scoring: @nest.CandidateScoring::Distance,
    },
    {
      order: @nest.PartOrder::LongestSide,
      gravity: @nest.Gravity::RightBottom,
      scoring: @nest.CandidateScoring::Composite,
    },
  ])
  let serial_problem = with_budget(strategies, {
    max_nodes: 0,
    max_backtracks: 0,
    beam_width: 1,
    workers: 1,
    max_milliseconds: 0L,
    max_candidates: 0,
  })
  let parallel_problem = with_budget(strategies, {
    max_nodes: 0,
    max_backtracks: 0,
    beam_width: 1,
    workers: 4,
    max_milliseconds: 0L,
    max_candidates: 0,
  })
  let serial = @nest.nest_with_transforms(serial_problem)
  let parallel = @nest.nest_with_transforms_async(parallel_problem)
  assert_eq(parallel.layout.contours, serial.layout.contours)
  assert_eq(parallel.layout.instances, serial.layout.instances)
  assert_eq(parallel.layout.placements, serial.layout.placements)
  assert_eq(parallel.layout.sheets, serial.layout.sheets)
  assert_eq(
    parallel.layout.strategy_summaries,
    serial.layout.strategy_summaries,
  )
  assert_eq(parallel.layout.strategy_summaries.length(), 2)
}

///|
test "gap and margin reduce usable space" {
  let layout = @nest.nest(
    @nest.Problem::from_json(fixture(23, 12, 2, gap=0.5, margin=0.5), precision={
      digits: Some(3),
    }),
  )
  assert_eq(layout.placements.length(), 2)
  assert_eq(layout.unplaced.length(), 0)
  assert_eq(layout.width, 23.0)
  assert_eq(layout.height, 12.0)
  let exact = @nest.nest(
    @nest.Problem::from_json(fixture(22, 11, 2), precision={ digits: Some(3), }),
  )
  assert_eq(exact.placements.length(), 2)
}

///|
test "part gap overrides apply symmetrically" {
  let first : @nest.Part = {
    id: "first",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: Some(1.0),
    rules: @nest.PartRules::default(),
  }
  let second : @nest.Part = {
    id: "second",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let wide = spacing_problem(
    { contour: path_rect(0L, 0L, 22L, 12L), holes: [], },
    [first, second],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  assert_eq(@nest.nest(wide).placements.length(), 2)
  let narrow = spacing_problem(
    { contour: path_rect(0L, 0L, 21L, 12L), holes: [], },
    wide.parts,
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  assert_eq(@nest.nest(narrow).placements.length(), 1)
}

///|
test "pair gap overrides the global gap" {
  let first : @nest.Part = {
    id: "first",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let second : @nest.Part = {
    id: "second",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let overridden = spacing_problem(
    { contour: path_rect(0L, 0L, 20L, 30L), holes: [], },
    [first, second],
    5.0,
    0.0,
    None,
    [{ first: 0, second: 1, gap: 0.0, }],
    0.0,
    @nest.GapJoin::Miter,
  )
  assert_eq(@nest.nest(overridden).placements.length(), 2)
  let inherited = spacing_problem(
    overridden.sheet,
    overridden.parts,
    5.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  assert_eq(@nest.nest(inherited).placements.length(), 1)
}

///|
test "sheet edge margins are independent" {
  let part : @nest.Part = {
    id: "wide",
    quantity: 1,
    contours: [path_rect(0L, 0L, 15L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let problem = spacing_problem(
    { contour: path_rect(0L, 0L, 20L, 20L), holes: [], },
    [part],
    0.0,
    0.0,
    Some({ top: 0.0, right: 0.0, bottom: 0.0, left: 5.0, }),
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let layout = @nest.nest(problem)
  assert_eq(layout.placements.length(), 1)
  let min_x = layout.contours[0]
    .iter()
    .map(fn(point) { point.x })
    .fold(init=9_223_372_036_854_775_807L, fn(a, b) {
      if a < b {
        a
      } else {
        b
      }
    })
  assert_eq(min_x, 5L)
}

///|
test "sheet hole clearance participates in placement" {
  let part : @nest.Part = {
    id: "small",
    quantity: 1,
    contours: [path_rect(0L, 0L, 2L, 2L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let sheet : @nest.Stock = {
    contour: path_rect(0L, 0L, 20L, 20L),
    holes: [path_rect(2L, 2L, 16L, 16L)],
  }
  let without_clearance = spacing_problem(
    sheet,
    [part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  assert_eq(@nest.nest(without_clearance).placements.length(), 1)
  let with_clearance = spacing_problem(
    sheet,
    [part],
    0.0,
    0.0,
    None,
    [],
    1.0,
    @nest.GapJoin::Miter,
  )
  assert_eq(@nest.nest(with_clearance).placements.length(), 0)
}

///|
test "sheet hole clearance reports swallowed usable material" {
  let part : @nest.Part = {
    id: "small",
    quantity: 1,
    contours: [path_rect(0L, 0L, 1L, 1L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let problem = spacing_problem(
    {
      contour: path_rect(0L, 0L, 10L, 10L),
      holes: [path_rect(4L, 4L, 2L, 2L)],
    },
    [part],
    0.0,
    0.0,
    None,
    [],
    4.0,
    @nest.GapJoin::Miter,
  )
  let mut failed = false
  ignore(@nest.nest(problem)) catch {
    @nest.JsonError(_) => failed = true
    @nest.PlacementFailed(_) => ()
  }
  assert_true(failed)
}

///|
test "gap clearance preserves material contours and size" {
  let with_gap = @nest.nest(
    @nest.Problem::from_json(fixture(40, 20, 2, gap=1.0), precision={
      digits: Some(3),
    }),
  )
  let without_gap = @nest.nest(
    @nest.Problem::from_json(fixture(40, 20, 2), precision={ digits: Some(3), }),
  )
  assert_eq(with_gap.placements.length(), 2)
  assert_eq(with_gap.area2, 400_000_000L)
  assert_eq(with_gap.contours.length(), 2)
  for contour in with_gap.contours {
    assert_eq(contour.length(), 4)
    let min_x = contour
      .iter()
      .map(fn(point) { point.x })
      .fold(init=9_007_199_254_740_992L, fn(a, b) { if a < b { a } else { b } })
    let min_y = contour
      .iter()
      .map(fn(point) { point.y })
      .fold(init=9_007_199_254_740_992L, fn(a, b) { if a < b { a } else { b } })
    let max_x = contour
      .iter()
      .map(fn(point) { point.x })
      .fold(init=0L, fn(a, b) { if a > b { a } else { b } })
    let max_y = contour
      .iter()
      .map(fn(point) { point.y })
      .fold(init=0L, fn(a, b) { if a > b { a } else { b } })
    assert_eq(max_x - min_x, 10_000L)
    assert_eq(max_y - min_y, 10_000L)
  }
  let relative_corners = with_gap.contours[1].map(fn(point) {
    point.x - point.y
  })
  relative_corners.sort()
  assert_eq(relative_corners, [1_000L, 11_000L, 11_000L, 21_000L])
  assert_eq(with_gap.width, 40.0)
  assert_eq(without_gap.width, 40.0)
}

///|
test "layout serialization defaults to its nesting precision" {
  let layout = @nest.nest(
    @nest.Problem::from_json(fixture(10, 10, 1), precision={ digits: Some(2), }),
  )
  let json = layout.to_json()
  guard json is Object(fields) else { fail("expected a JSON object") }
  assert_eq(fields.get("width"), Some(Json::number(10.0, repr="10")))
  assert_eq(fields.get("precision"), Some(Json(2)))
  let contours_json = fields.get("contours").unwrap()
  guard contours_json is [.. contours] else { fail("expected contours") }
  guard contours[0] is [.. points] else { fail("expected contour points") }
  guard points[0] is Object(point) else { fail("expected point object") }
  assert_eq(point.get("x"), Some(Json::number(10.0, repr="10")))
  assert_eq(point.get("y"), Some(Json::number(10.0, repr="10")))
  let coarser = layout.to_json(precision={ digits: Some(1), })
  guard coarser is Object(coarse_fields) else { fail("expected a JSON object") }
  let coarse_contours = coarse_fields.get("contours").unwrap()
  guard coarse_contours is [.. coarse_rings] else { fail("expected contours") }
  guard coarse_rings[0] is [.. coarse_points] else {
    fail("expected contour points")
  }
  guard coarse_points[0] is Object(coarse_point) else {
    fail("expected point object")
  }
  assert_eq(coarse_point.get("x"), Some(Json::number(10.0, repr="10")))
  assert_eq(coarse_point.get("y"), Some(Json::number(10.0, repr="10")))
}

///|
test "rotations include right angles and quantized five degree steps" {
  let right_angle = @nest.nest(
    @nest.Problem::from_json(fixture(10, 20, 1), precision={ digits: Some(3), }),
  )
  assert_eq(right_angle.placements[0].rotation_degrees, 0)
  let angled = @nest.nest(
    @nest.Problem::from_json(
      fixture(20, 20, 1, rotations={ "step_degrees": 0 }),
      precision={ digits: Some(3), },
    ),
  )
  assert_eq(angled.placements[0].rotation_degrees % 5, 0)
  let repeated = @nest.nest(
    @nest.Problem::from_json(
      fixture(20, 20, 1, rotations={ "step_degrees": 0 }),
      precision={ digits: Some(3), },
    ),
  )
  assert_eq(angled.to_json(), repeated.to_json())
}

///|
test "part holes are preserved" {
  let part = fixture_with_part_hole()
  let holed_problem = @nest.Problem::from_json(part, precision={
    digits: Some(3),
  }) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  let holed = @nest.nest(holed_problem) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  assert_eq(holed.placements.length(), 2)
  assert_eq(holed.area2, 768_000_000L)
  assert_eq(holed.contours.length(), 2)
}

///|
test "sheet holes preserve remaining placements" {
  let value = fixture_with_holes(30, 20)
  let sheet_hole = @nest.nest(
    @nest.Problem::from_json(value, precision={ digits: Some(3), }),
  )
  assert_eq(sheet_hole.placements.length(), 1)
}

///|
fn fixture_with_holes(width : Int32, height : Int32) -> Json {
  {
    "sheet": {
      "contour": json_rect(0, 0, width, height),
      "holes": Json::array([json_rect(11, 1, 2, 18)]),
    },
    "parts": Json::array([
      {
        "id": "rectangle",
        "quantity": Json(1),
        "contours": Json::array([json_rect(0, 0, 10, 10)]),
        "holes": Json::array([]),
      },
    ]),
    "gap": Json(0.0),
    "margin": Json(0.0),
    "rotations": { "step_degrees": 90 },
  }
}

///|
fn fixture_with_part_hole() -> Json {
  {
    "sheet": { "contour": json_rect(0, 0, 30, 20), "holes": Json::array([]) },
    "parts": Json::array([
      {
        "id": "holed",
        "quantity": Json(1),
        "contours": Json::array([json_rect(0, 0, 20, 20)]),
        "holes": Json::array([json_rect(2, 2, 4, 4)]),
      },
    ]),
    "gap": Json(0.0),
    "margin": Json(0.0),
    "rotations": { "step_degrees": 90 },
  }
}

///|
test "demo geometry nests with holes, gap, and margin" {
  let problem = fixture_demo_problem()
  let layout = @nest.nest(problem) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  assert_eq(layout.placements.length(), 3)
  assert_eq(layout.unplaced.length(), 0)
  assert_eq(layout.contours.length(), 3)
  assert_eq(layout.area2, 1_269_680_000L)
  let json = layout.to_json()
  guard json is Object(fields) else { fail("expected a JSON object") }
  let svg = layout.to_svg()
  assert_true(svg.has_prefix("<svg xmlns=\"http://www.w3.org/2000/svg\""))
  assert_true(svg.has_suffix("</svg>\n"))
  let placements = fields.get("placements").unwrap()
  assert_eq(placements.stringify().contains("\"rotation_degrees\""), true)
}

///|
fn fixture_demo_problem() -> @nest.Problem raise @nest.NestError {
  let source = Json(
    Map([
      (
        "sheet",
        Json({ "contour": json_rect(0, 0, 120, 80), "holes": Json::array([]) }),
      ),
      (
        "parts",
        Json::array([
          Json(
            Map([
              ("id", Json("plate")),
              ("quantity", Json(1)),
              ("contours", Json([Json(json_rect(0, 0, 24, 16))])),
              ("holes", Json([Json(json_rect(6, 4, 4, 8))])),
            ]),
          ),
          Json(
            Map([
              ("id", Json("round")),
              ("quantity", Json(1)),
              (
                "contours",
                Json([
                  Json([
                    { "x": Json(10), "y": Json(0) },
                    { "x": Json(7.0710678119), "y": Json(7.0710678119) },
                    { "x": Json(0), "y": Json(10) },
                    { "x": Json(-7.0710678119), "y": Json(7.0710678119) },
                    { "x": Json(-10), "y": Json(0) },
                    { "x": Json(-7.0710678119), "y": Json(-7.0710678119) },
                    { "x": Json(0), "y": Json(-10) },
                    { "x": Json(7.0710678119), "y": Json(-7.0710678119) },
                  ]),
                ]),
              ),
              ("holes", Json::array([])),
            ]),
          ),
        ]),
      ),
      ("gap", Json(0.75)),
      ("margin", Json(1.0)),
      ("rotations", Json({ "step_degrees": 90 })),
    ]),
  )
  @nest.Problem::from_json(source, precision={ digits: Some(3), })
}

///|
test "gap expands round polygons with a round join" {
  let source = Json(
    Map([
      (
        "sheet",
        Json({ "contour": json_rect(0, 0, 20, 20), "holes": Json::array([]) }),
      ),
      (
        "parts",
        Json::array([
          Json(
            Map([
              ("id", Json("round")),
              ("quantity", Json(1)),
              (
                "contours",
                Json([
                  Json([
                    { "x": Json(5), "y": Json(0) },
                    { "x": Json(3.5355), "y": Json(3.5355) },
                    { "x": Json(0), "y": Json(5) },
                    { "x": Json(-3.5355), "y": Json(3.5355) },
                    { "x": Json(-5), "y": Json(0) },
                    { "x": Json(-3.5355), "y": Json(-3.5355) },
                    { "x": Json(0), "y": Json(-5) },
                    { "x": Json(3.5355), "y": Json(-3.5355) },
                  ]),
                ]),
              ),
              ("holes", Json::array([])),
            ]),
          ),
        ]),
      ),
      ("gap", Json(0.5)),
      ("margin", Json(0.0)),
      ("rotations", Json({ "step_degrees": 90 })),
    ]),
  )
  let layout = @nest.nest(
    @nest.Problem::from_json(source, precision={ digits: Some(3), }),
  )
  assert_eq(layout.area2, 141_440_000L)
  assert_eq(layout.width, 20.0)
  assert_eq(layout.height, 20.0)
}

///|
test "oversized parts remain unplaced" {
  let layout = @nest.nest(
    @nest.Problem::from_json(fixture(5, 5, 2), precision={ digits: Some(2), }),
  )
  assert_eq(layout.placements.length(), 0)
  assert_eq(layout.unplaced, [0, 0])
  assert_eq(layout.area2, 0L)
  assert_eq(layout.precision.digits, Some(2))
  let json = layout.to_json()
  guard json is Object(fields) else { fail("expected a JSON object") }
  assert_eq(fields.get("precision"), Some(Json(2)))
}

///|
test "precision quantizes before geometry operations" {
  let value = fixture_precision()
  let problem = @nest.Problem::from_json(value, precision={ digits: Some(2), })
  assert_eq(problem.parts[0].contours[0][1].x, 900L)
  let layout = @nest.nest(problem)
  assert_eq(layout.area2, 1_620_000L)
  let json = layout.to_json(precision={ digits: Some(2), })
  guard json is Object(fields) else { fail("expected a JSON object") }
  assert_eq(fields.get("width"), Some(Json::number(10.0, repr="10")))
}

///|
fn fixture_precision() -> Json {
  {
    "sheet": { "contour": json_rect(0, 0, 10, 10), "holes": Json::array([]) },
    "parts": Json::array([
      {
        "id": "precision",
        "quantity": Json(1),
        "contours": Json::array([
          Json([
            { "x": Json(0.0), "y": Json(0.0) },
            { "x": Json::number(9.0006, repr="9.0006"), "y": Json(0.0) },
            { "x": Json(9.0), "y": Json(9.0) },
            { "x": Json(0.0), "y": Json(9.0) },
          ]),
        ]),
        "holes": Json::array([]),
      },
    ]),
    "gap": Json(0.0),
    "margin": Json(0.0),
    "rotations": { "step_degrees": 90 },
  }
}

///|
test "no fit polygons cover the forbidden translation of two rectangles" {
  let value = fixture_two_parts()
  let polygons = @nest.no_fit_polygons(
    @nest.Problem::from_json(value, precision={ digits: Some(3), }),
  )
  assert_eq(polygons.length(), 2)
  let polygon = polygons[0]
  assert_eq(polygon.moving, 0)
  assert_eq(polygon.stationary, 1)
  assert_eq(polygon.moving_degrees, 0)
  assert_true(polygon.contour.length() >= 3)
  assert_eq(
    @moonclip.point_in_polygon(@moonclip.Point64::new(0L, 0L), polygon.contour),
    Ok(@moonclip.Inside),
  )
}

///|
fn fixture_two_parts() -> Json {
  {
    "sheet": { "contour": json_rect(0, 0, 40, 20), "holes": Json::array([]) },
    "parts": Json::array([
      {
        "id": "first",
        "quantity": Json(1),
        "contours": Json::array([json_rect(0, 0, 10, 10)]),
        "holes": Json::array([]),
      },
      {
        "id": "second",
        "quantity": Json(1),
        "contours": Json::array([json_rect(0, 0, 10, 10)]),
        "holes": Json::array([]),
      },
    ]),
    "gap": Json(0.0),
    "margin": Json(0.0),
    "rotations": { "step_degrees": 90 },
  }
}

///|
test "placement transforms round-trip offset holed multi-island geometry" {
  let value = Json(
    Map([
      (
        "sheet",
        Json({ "contour": json_rect(100, 50, 20, 40), "holes": Json::array([]) }),
      ),
      (
        "parts",
        Json::array([
          Json(
            Map([
              ("id", Json("offset")),
              ("quantity", Json(1)),
              (
                "contours",
                Json::array([
                  json_rect(-10, -5, 20, 10),
                  json_rect(15, -5, 5, 5),
                ]),
              ),
              ("holes", Json::array([json_rect(-6, -2, 4, 4)])),
            ]),
          ),
        ]),
      ),
      ("gap", Json(0.0)),
      ("margin", Json(0.0)),
      ("rotations", Json({ "step_degrees": 90 })),
    ]),
  )
  let problem = @nest.Problem::from_json(value, precision={ digits: Some(0), })
  let result = @nest.nest_with_transforms(problem)
  assert_eq(result.transforms.length(), 1)
  assert_eq(result.layout.unplaced.length(), 0)
  let transform = result.transforms[0]
  assert_eq(transform.rotation_degrees, 90)
  assert_eq(transform.source_anchor_x, -10L)
  assert_eq(transform.source_anchor_y, -5L)
  assert_eq(transform.rotated_anchor_x, -10L)
  assert_eq(transform.rotated_anchor_y, 0L)
  assert_eq(transform.output_origin_x, 100L)
  assert_eq(transform.output_origin_y, 50L)
  let source_paths = problem.parts[0].contours.add(problem.parts[0].holes)
  for path in source_paths {
    for point in path {
      let output = transform.to_output(point)
      assert_eq(transform.to_source(output), point)
      assert_true(
        result.layout.contours.any(fn(contour) { contour.contains(output) }),
      )
    }
  }
  assert_eq(@nest.nest(problem).to_json(), result.layout.to_json())
  let debug_svg = result.to_debug_svg()
  assert_true(debug_svg.contains("debug-anchors"))
  assert_true(debug_svg.contains("source"))
  assert_true(debug_svg.contains("local"))
  assert_true(debug_svg.contains("translation"))
}

///|
test "placement transforms use deterministic grid rounding for arbitrary angles" {
  let transform : @nest.PlacementTransform = {
    instance_id: 0,
    part: 0,
    rotation_degrees: 15,
    mirrored: false,
    source_anchor_x: 10L,
    source_anchor_y: 20L,
    rotated_anchor_x: 0L,
    rotated_anchor_y: 0L,
    translation_x: 100L,
    translation_y: 200L,
    output_origin_x: 0L,
    output_origin_y: 0L,
    origin: @nest.PlacementOrigin::Searched,
  }
  assert_eq(
    transform.to_output(@moonclip.Point64::new(20L, 20L)),
    @moonclip.Point64::new(110L, 203L),
  )
  assert_eq(
    transform.to_sheet(@moonclip.Point64::new(20L, 20L)),
    @moonclip.Point64::new(110L, 203L),
  )
}

///|
test "complete no-fit regions expose holes and rotation pairs" {
  let value = fixture_complete_nfp()
  let problem = @nest.Problem::from_json(value, precision={ digits: Some(0), })
  let regions = @nest.no_fit_regions(problem)
  assert_eq(regions.length(), 2)
  assert_eq(regions[0].moving, 0)
  assert_eq(regions[0].stationary, 1)
  assert_eq(regions[0].moving_degrees, 0)
  assert_eq(regions[0].stationary_degrees, 0)
  assert_eq(regions[0].contours.length(), 2)
  let point = @moonclip.Point64::new(4L, 4L)
  let mut inside = false
  for contour in regions[0].contours {
    match @moonclip.point_in_polygon(point, contour) {
      Ok(@moonclip.Inside) => inside = !inside
      Ok(@moonclip.OnBoundary) => inside = !inside
      Ok(@moonclip.Outside) => ()
      Err(error) => fail(error.message())
    }
  }
  assert_eq(inside, false)
  let legacy = @nest.no_fit_polygons(problem)
  assert_eq(legacy.length(), 2)
  assert_eq(legacy[0].stationary_degrees, 0)
}

///|
fn fixture_complete_nfp() -> Json {
  {
    "sheet": { "contour": json_rect(0, 0, 40, 30), "holes": Json::array([]) },
    "parts": Json::array([
      {
        "id": "insert",
        "quantity": Json(1),
        "contours": Json::array([json_rect(0, 0, 2, 2)]),
        "holes": Json::array([]),
      },
      {
        "id": "frame",
        "quantity": Json(1),
        "contours": Json::array([json_rect(0, 0, 10, 10)]),
        "holes": Json::array([json_rect(3, 3, 4, 4)]),
      },
    ]),
    "gap": Json(0.0),
    "margin": Json(0.0),
    "rotations": { "step_degrees": 90 },
  }
}

///|
test "complete no-fit regions cover asymmetric rotation combinations" {
  let value = Json(
    Map([
      (
        "sheet",
        Json({ "contour": json_rect(0, 0, 60, 60), "holes": Json::array([]) }),
      ),
      (
        "parts",
        Json::array([
          Json(
            Map([
              ("id", Json("ell")),
              ("quantity", Json(1)),
              (
                "contours",
                Json([
                  Json([
                    { "x": Json(0), "y": Json(0) },
                    { "x": Json(20), "y": Json(0) },
                    { "x": Json(20), "y": Json(5) },
                    { "x": Json(5), "y": Json(5) },
                    { "x": Json(5), "y": Json(20) },
                    { "x": Json(0), "y": Json(20) },
                  ]),
                ]),
              ),
              ("holes", Json::array([])),
            ]),
          ),
          Json(
            Map([
              ("id", Json("bar")),
              ("quantity", Json(1)),
              ("contours", Json::array([json_rect(0, 0, 10, 20)])),
              ("holes", Json::array([])),
            ]),
          ),
        ]),
      ),
      ("gap", Json(0.0)),
      ("margin", Json(0.0)),
      ("rotations", Json({ "step_degrees": 90 })),
    ]),
  )
  let regions = @nest.no_fit_regions(
    @nest.Problem::from_json(value, precision={ digits: Some(0), }),
  )
  assert_eq(regions.length(), 16)
  let moving_angles : Array[Int32] = []
  let stationary_angles : Array[Int32] = []
  for region in regions {
    if !moving_angles.contains(region.moving_degrees) {
      moving_angles.push(region.moving_degrees)
    }
    if !stationary_angles.contains(region.stationary_degrees) {
      stationary_angles.push(region.stationary_degrees)
    }
  }
  moving_angles.sort()
  stationary_angles.sort()
  assert_eq(moving_angles, [0, 90, 180, 270])
  assert_eq(stationary_angles, [0, 90, 180, 270])
}

///|
test "layout JSON and SVG are serializable" {
  let layout = @nest.nest(
    @nest.Problem::from_json(fixture(20, 10, 2), precision={ digits: Some(3), }),
  )
  let json = layout.to_json()
  guard json is Object(fields) else { fail("expected a JSON object") }
  assert_eq(fields.get("area2"), Some(Json(400_000_000L)))
  let contours_json = fields.get("contours").unwrap()
  guard contours_json is [.. contours] else { fail("expected contours") }
  guard contours[0] is [.. points] else { fail("expected contour points") }
  guard points[0] is Object(point) else { fail("expected point object") }
  assert_eq(point.get("x"), Some(Json::number(10.0, repr="10")))
  assert_eq(point.get("y"), Some(Json::number(10.0, repr="10")))
  let placements_json = fields.get("placements").unwrap()
  guard placements_json is [.. placements] else { fail("expected placements") }
  assert_eq(placements.length(), 2)
  let svg = layout.to_svg()
  assert_true(svg.has_prefix("<svg xmlns=\"http://www.w3.org/2000/svg\""))
  assert_true(svg.has_suffix("</svg>\n"))
  assert_eq(svg.contains("viewBox=\"0 0 20 10\""), true)
  assert_eq(svg.contains("M100 0"), false)
  assert_eq(svg.contains("Z\"/>"), true)
  assert_eq(svg.contains("fill-rule=\"evenodd\""), true)
}

///|
test "spacing configuration parses from JSON" {
  let value = fixture_two_parts()
  guard value is Object(fields) else { fail("expected an object") }
  fields["margin"] = Json({
    "top": Json(0.0),
    "right": Json(1.0),
    "bottom": Json(2.0),
    "left": Json(3.0),
  })
  fields["pair_gaps"] = Json([
    { "first": Json(0), "second": Json(1), "gap": Json(0.5) },
  ])
  fields["hole_clearance"] = Json(1.25)
  fields["join"] = Json("round")
  let parts_json = fields.get("parts").unwrap()
  guard parts_json is [.. parts] else { fail("expected parts") }
  guard parts[0] is Object(part_fields) else { fail("expected part object") }
  part_fields["gap"] = Json(0.25)
  let problem = @nest.Problem::from_json(value, precision={ digits: Some(3), })
  assert_eq(problem.parts[0].gap, Some(0.25))
  assert_eq(problem.pair_gaps.length(), 1)
  assert_eq(problem.pair_gaps[0].gap, 0.5)
  assert_eq(problem.hole_clearance, 1.25)
  assert_eq(problem.join, @nest.GapJoin::Round)
  let margin = problem.sheet_margin.unwrap()
  assert_eq(margin.top, 0.0)
  assert_eq(margin.right, 1.0)
  assert_eq(margin.bottom, 2.0)
  assert_eq(margin.left, 3.0)
}

///|
test "geometry diagnostics identify degenerate and intersecting rings" {
  let duplicate_part : @nest.Part = {
    id: "duplicate",
    quantity: 1,
    contours: [
      [
        @moonclip.Point64::new(0L, 0L),
        @moonclip.Point64::new(2L, 0L),
        @moonclip.Point64::new(2L, 0L),
        @moonclip.Point64::new(0L, 2L),
      ],
    ],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let crossing_part : @nest.Part = {
    id: "crossing",
    quantity: 1,
    contours: [
      [
        @moonclip.Point64::new(0L, 0L),
        @moonclip.Point64::new(4L, 4L),
        @moonclip.Point64::new(0L, 4L),
        @moonclip.Point64::new(4L, 0L),
        @moonclip.Point64::new(4L, 2L),
      ],
    ],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let problem = spacing_problem(
    { contour: path_rect(0L, 0L, 20L, 20L), holes: [], },
    [duplicate_part, crossing_part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let diagnostics = @nest.diagnose_geometry(problem)
  assert_true(
    diagnostics.any(fn(item) {
      item.issue == @nest.GeometryIssue::DuplicatePoint
    }),
  )
  assert_true(
    diagnostics.any(fn(item) {
      item.issue == @nest.GeometryIssue::SelfIntersection ||
      item.issue == @nest.GeometryIssue::ZeroArea
    }),
  )
}

///|
test "geometry diagnostics identify hole and island conflicts" {
  let part : @nest.Part = {
    id: "conflicts",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L), path_rect(5L, 5L, 10L, 10L)],
    holes: [path_rect(1L, 1L, 3L, 3L), path_rect(2L, 2L, 3L, 3L)],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let problem = spacing_problem(
    { contour: path_rect(0L, 0L, 30L, 30L), holes: [], },
    [part],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let diagnostics = @nest.diagnose_geometry(problem)
  assert_true(
    diagnostics.any(fn(item) {
      item.issue == @nest.GeometryIssue::IslandOverlap
    }),
  )
  assert_true(
    diagnostics.any(fn(item) {
      item.issue == @nest.GeometryIssue::HoleIntersection
    }),
  )
}

///|
test "geometry diagnostics report coordinate range and quantization collapse" {
  let oversized : @nest.Part = {
    id: "oversized",
    quantity: 1,
    contours: [
      [
        @moonclip.Point64::new(0L, 0L),
        @moonclip.Point64::new(1_000_000_001L, 0L),
        @moonclip.Point64::new(0L, 1L),
      ],
    ],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let problem = spacing_problem(
    { contour: path_rect(0L, 0L, 10L, 10L), holes: [], },
    [oversized],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let diagnostics = @nest.diagnose_geometry(problem)
  assert_true(
    diagnostics.any(fn(item) {
      item.issue == @nest.GeometryIssue::CoordinateRange
    }),
  )
  let value = fixture(10, 10, 1)
  guard value is Object(fields) else { fail("expected an object") }
  let parts_json = fields.get("parts").unwrap()
  guard parts_json is [.. parts] else { fail("expected parts") }
  guard parts[0] is Object(part_fields) else { fail("expected part") }
  part_fields["contours"] = Json::array([
    Json([
      { "x": Json(0.0), "y": Json(0.0) },
      { "x": Json(0.4), "y": Json(0.0) },
      { "x": Json(0.4), "y": Json(0.4) },
      { "x": Json(0.0), "y": Json(0.4) },
    ]),
  ])
  let mut collapsed = false
  ignore(@nest.Problem::from_json(value, precision={ digits: Some(0), })) catch {
    @nest.JsonError(message) => collapsed = message.contains("quantization")
    @nest.PlacementFailed(_) => ()
  }
  assert_true(collapsed)
}

///|
test "part rules parse rotations mirror sheets and metadata" {
  let value = fixture(10, 10, 1)
  guard value is Object(fields) else { fail("expected an object") }
  let parts_json = fields.get("parts").unwrap()
  guard parts_json is [.. parts] else { fail("expected parts") }
  guard parts[0] is Object(part_fields) else { fail("expected part") }
  part_fields["rules"] = Json({
    "rotations": Json([Json(0), Json(90)]),
    "mirror": Json::boolean(true),
    "priority": Json(7),
    "sheets": Json([Json(0)]),
    "min_quantity": Json(1),
    "group": Json("kit"),
    "label": Json("bracket"),
    "metadata": Json({ "material": Json("steel") }),
  })
  let problem = @nest.Problem::from_json(value, precision={ digits: Some(3), })
  let rules = problem.parts[0].rules
  assert_eq(rules.rotations.unwrap(), [0, 90])
  assert_eq(rules.mirror, true)
  assert_eq(rules.priority, 7)
  assert_eq(rules.sheets.unwrap(), [0])
  assert_eq(rules.min_quantity, 1)
  assert_eq(rules.group, Some("kit"))
  assert_eq(rules.label, Some("bracket"))
  assert_eq(rules.metadata, [("material", "steel")])
}

///|
test "quality regions parse from JSON" {
  let value = fixture(20, 10, 1)
  guard value is Object(fields) else { fail("expected an object") }
  fields["quality_regions"] = Json([
    {
      "sheet": Json(0),
      "kind": Json("forbidden"),
      "contours": Json::array([json_rect(0, 0, 5, 5)]),
      "weight": Json(1.0),
    },
    {
      "sheet": Json(0),
      "kind": Json("high_value"),
      "contours": Json::array([json_rect(10, 0, 10, 10)]),
      "weight": Json(2.5),
    },
  ])
  let problem = @nest.Problem::from_json(value, precision={ digits: Some(3), })
  assert_eq(problem.quality_regions.length(), 2)
  assert_eq(problem.quality_regions[0].kind, @nest.QualityKind::Forbidden)
  assert_eq(problem.quality_regions[1].kind, @nest.QualityKind::HighValue)
  assert_eq(problem.quality_regions[1].weight, 2.5)
}

///|
test "search strategies parse from JSON" {
  let value = fixture(10, 10, 1)
  guard value is Object(fields) else { fail("expected an object") }
  fields["strategies"] = Json([
    {
      "order": Json("longest_side"),
      "gravity": Json("right_bottom"),
      "scoring": Json("composite"),
    },
  ])
  let problem = @nest.Problem::from_json(value, precision={ digits: Some(3), })
  let strategies = problem.strategies.unwrap()
  assert_eq(strategies.length(), 1)
  assert_eq(strategies[0].order, @nest.PartOrder::LongestSide)
  assert_eq(strategies[0].gravity, @nest.Gravity::RightBottom)
  assert_eq(strategies[0].scoring, @nest.CandidateScoring::Composite)
}

///|
test "sloped NFP membership agrees with direct Boolean intersection" {
  let moving : @nest.Part = {
    id: "triangle",
    quantity: 1,
    contours: [
      [
        @moonclip.Point64::new(3L, 0L),
        @moonclip.Point64::new(13L, 3L),
        @moonclip.Point64::new(0L, 10L),
      ],
    ],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let stationary : @nest.Part = {
    id: "rectangle",
    quantity: 1,
    contours: [path_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let problem = spacing_problem(
    { contour: path_rect(0L, 0L, 40L, 40L), holes: [], },
    [moving, stationary],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let region = @nest.no_fit_regions(problem)[0]
  let mut saw_overlap = false
  let mut saw_clear = false
  for
    (x, y) in [
      (-13L, -3L),
      (0L, -10L),
      (10L, -10L),
      (10L, 0L),
      (7L, 10L),
      (-3L, 10L),
      (-13L, 7L),
      (0L, 0L),
      (20L, 0L),
      (-15L, 0L),
      (3L, 3L),
    ] {
    let translated = moving.contours.map(fn(path) {
      path.map(fn(point) { @moonclip.Point64::new(point.x + x, point.y + y) })
    })
    let intersection = match
      @moonclip.boolean_op(
        translated,
        stationary.contours,
        @moonclip.Intersection,
        fill_rule=@moonclip.NonZero,
      ) {
      Ok(paths) => paths
      Err(error) => fail(error.message())
    }
    let mut area = 0L
    for path in intersection {
      area += @moonclip.area2(path).unwrap().to_int64()
    }
    let point = @moonclip.Point64::new(x, y)
    let inside = region.contains(point)
    let expected = area != 0L
    assert_eq(inside, expected, msg="NFP translation (\{x}, \{y})")
    if expected {
      saw_overlap = true
    } else {
      saw_clear = true
    }
  }
  assert_true(saw_overlap)
  assert_true(saw_clear)
}

///|
test "thin non-orthogonal NFP retains coincident placement" {
  let thin : @nest.Part = {
    id: "thin",
    quantity: 1,
    contours: [
      [
        @moonclip.Point64::new(0L, 0L),
        @moonclip.Point64::new(1000000L, 1L),
        @moonclip.Point64::new(999999L, 1L),
      ],
    ],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let problem = spacing_problem(
    { contour: path_rect(0L, 0L, 2000000L, 20L), holes: [], },
    [thin, { ..thin, id: "thin-copy", }],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let region = @nest.no_fit_regions(problem)[0]
  assert_true(region.contains(@moonclip.Point64::new(0L, 0L)))
}

///|
test "thin diagonal NFP retains coincident placement at large coordinates" {
  let thin : @nest.Part = {
    id: "thin-diagonal",
    quantity: 1,
    contours: [
      [
        @moonclip.Point64::new(0L, 0L),
        @moonclip.Point64::new(999999999L, 999999998L),
        @moonclip.Point64::new(1000000000L, 999999999L),
      ],
    ],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let problem = spacing_problem(
    { contour: path_rect(0L, 0L, 1000000000L, 1000000000L), holes: [], },
    [thin, { ..thin, id: "thin-diagonal-copy", }],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let region = @nest.no_fit_regions(problem)[0]
  assert_true(region.contains(@moonclip.Point64::new(0L, 0L)))
}

///|
test "rotated frame NFP matches Boolean overlap in normalized coordinates" {
  let insert : @nest.Part = {
    id: "insert",
    quantity: 1,
    contours: [
      [
        @moonclip.Point64::new(1L, 0L),
        @moonclip.Point64::new(5L, 1L),
        @moonclip.Point64::new(4L, 5L),
        @moonclip.Point64::new(0L, 4L),
      ],
    ],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let frame : @nest.Part = {
    id: "frame",
    quantity: 1,
    contours: [
      [
        @moonclip.Point64::new(5L, 0L),
        @moonclip.Point64::new(24L, 5L),
        @moonclip.Point64::new(19L, 24L),
        @moonclip.Point64::new(0L, 19L),
      ],
    ],
    holes: [
      [
        @moonclip.Point64::new(7L, 16L),
        @moonclip.Point64::new(11L, 19L),
        @moonclip.Point64::new(15L, 14L),
        @moonclip.Point64::new(8L, 11L),
      ],
    ],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  let problem = spacing_problem(
    { contour: path_rect(0L, 0L, 60L, 60L), holes: [], },
    [insert, frame],
    0.0,
    0.0,
    None,
    [],
    0.0,
    @nest.GapJoin::Miter,
  )
  let region = @nest.no_fit_regions(problem)[0] catch {
      @nest.JsonError(message) => fail(message)
      @nest.PlacementFailed(message) => fail(message)
    }
  assert_eq(region.contours.length(), 2)
  assert_eq(
    region.contours
    .filter(fn(contour) { @moonclip.area2(contour).unwrap().to_int64() > 0L })
    .length(),
    1,
  )
  assert_eq(
    region.contours
    .filter(fn(contour) { @moonclip.area2(contour).unwrap().to_int64() < 0L })
    .length(),
    1,
  )
  let frame_material = frame.contours.add(frame.holes)
  assert_true(region.contains(@moonclip.Point64::new(8L, 12L)))
  assert_true(region.contains(@moonclip.Point64::new(8L, 13L)))
  let mut saw_overlap = false
  let mut saw_clear = false
  for
    (x, y) in [
      (5L, 5L),
      (8L, 11L),
      (7L, 16L),
      (7L, 12L),
      (11L, 6L),
      (30L, 30L),
      (-10L, 5L),
      (20L, 10L),
    ] {
    let translated = insert.contours.map(fn(path) {
      path.map(fn(point) { @moonclip.Point64::new(point.x + x, point.y + y) })
    })
    let intersection = match
      @moonclip.boolean_op(
        translated,
        frame_material,
        @moonclip.Intersection,
        fill_rule=@moonclip.NonZero,
      ) {
      Ok(paths) => paths
      Err(error) => fail(error.message())
    }
    let mut area = 0L
    for path in intersection {
      area += @moonclip.area2(path).unwrap().to_int64()
    }
    let expected = area != 0L
    assert_eq(
      region.contains(@moonclip.Point64::new(x, y)),
      expected,
      msg="rotated translation (\{x}, \{y}) expected=\{expected}",
    )
    if expected {
      saw_overlap = true
    } else {
      saw_clear = true
    }
  }
  assert_true(saw_overlap)
  assert_true(saw_clear)
}

///|
test "invalid quantity and geometry are rejected" {
  let mut quantity_failed = false
  ignore(@nest.Problem::from_json(fixture_invalid_quantity())) catch {
    @nest.JsonError(_) => quantity_failed = true
    @nest.PlacementFailed(_) => ()
  }
  assert_true(quantity_failed)
  let mut geometry_failed = false
  ignore(@nest.Problem::from_json(fixture_degenerate())) catch {
    @nest.JsonError(_) => geometry_failed = true
    @nest.PlacementFailed(_) => ()
  }
  assert_true(geometry_failed)
}

///|
fn fixture_invalid_quantity() -> Json {
  {
    "sheet": { "contour": json_rect(0, 0, 10, 10), "holes": Json::array([]) },
    "parts": Json::array([
      {
        "id": "invalid",
        "quantity": Json(0),
        "contours": Json::array([json_rect(0, 0, 10, 10)]),
        "holes": Json::array([]),
      },
    ]),
    "gap": Json(0.0),
    "margin": Json(0.0),
    "rotations": { "step_degrees": 90 },
  }
}

///|
fn fixture_degenerate() -> Json {
  {
    "sheet": { "contour": json_rect(0, 0, 10, 10), "holes": Json::array([]) },
    "parts": Json::array([
      {
        "id": "degenerate",
        "quantity": Json(1),
        "contours": Json::array([json_rect(0, 0, 0, 10)]),
        "holes": Json::array([]),
      },
    ]),
    "gap": Json(0.0),
    "margin": Json(0.0),
    "rotations": { "step_degrees": 90 },
  }
}
