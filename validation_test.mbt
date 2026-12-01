///|
fn validation_rect(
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
fn validation_problem(fixed : Array[@nest.FixedPlacement]) -> @nest.Problem {
  let part : @nest.Part = {
    id: "square",
    quantity: 2,
    contours: [validation_rect(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: @nest.PartRules::default(),
  }
  {
    sheet: { contour: validation_rect(0L, 0L, 20L, 10L), holes: [], },
    sheets: None,
    parts: [part],
    gap: 0.0,
    margin: 0.0,
    sheet_margin: None,
    pair_gaps: [],
    hole_clearance: 0.0,
    join: @nest.GapJoin::Miter,
    fixed,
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
test "valid layout has no validation errors" {
  let problem = validation_problem([])
  let result = @nest.nest_with_transforms(problem)
  let report = @nest.validate_layout(problem, result)
  assert_eq(report.has_errors(), false)
  assert_eq(report.issues, [])
  assert_eq(report.checked_instances, 2)
  assert_eq(report.checked_pairs, 1)
}

///|
test "overlapping instances produce an error" {
  let problem = validation_problem([])
  let result = @nest.nest_with_transforms(problem)
  let instances = result.layout.instances.copy()
  instances[1] = { ..instances[1], translation_x: 0L, translation_y: 0L, }
  let invalid : @nest.NestingResult = {
    ..result,
    layout: { ..result.layout, instances, },
  }
  let report = @nest.validate_layout(problem, invalid)
  assert_eq(report.has_errors(), true)
  assert_true(report.issues.any(fn(issue) { issue.code == "overlap" }))
}

///|
test "moved fixed instance produces an error" {
  let problem = validation_problem([
    {
      part: 0,
      sheet: 0,
      rotation_degrees: 0,
      mirrored: false,
      translation_x: 0L,
      translation_y: 0L,
    },
  ])
  let result = @nest.nest_with_transforms(problem)
  let instances = result.layout.instances.copy()
  instances[0] = { ..instances[0], translation_x: 1_000L, }
  let invalid : @nest.NestingResult = {
    ..result,
    layout: { ..result.layout, instances, },
  }
  let report = @nest.validate_layout(problem, invalid)
  assert_eq(report.has_errors(), true)
  assert_true(report.issues.any(fn(issue) { issue.code == "fixed_mismatch" }))
}

///|
test "validation report JSON contains all public fields" {
  let problem = validation_problem([])
  let result = @nest.nest_with_transforms(problem)
  let instances = result.layout.instances.copy()
  instances[1] = { ..instances[1], translation_x: 0L, translation_y: 0L, }
  let invalid : @nest.NestingResult = {
    ..result,
    layout: { ..result.layout, instances, },
  }
  let json = @nest.validate_layout(problem, invalid).to_json()
  guard json is Object(fields) else { fail("expected a JSON object") }
  assert_eq(fields.get("checked_instances"), Some(Json(2)))
  assert_eq(fields.get("checked_pairs"), Some(Json(1)))
  let issues = fields.get("issues").unwrap()
  guard issues is [.. items] else { fail("expected issues array") }
  assert_eq(items.length(), 1)
  let issue = items[0]
  guard issue is Object(issue_fields) else { fail("expected issue object") }
  assert_eq(issue_fields.get("severity"), Some(Json("error")))
  assert_eq(issue_fields.get("code"), Some(Json("overlap")))
  assert_true(issue_fields.get("message").unwrap() is String(_))
  assert_eq(issue_fields.get("instance_id"), Some(Json(0)))
}
