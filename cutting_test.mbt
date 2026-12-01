///|
fn cutting_rect(x : Int32, y : Int32, width : Int32, height : Int32) -> Json {
  Json([
    { "x": Json(x), "y": Json(y) },
    { "x": Json(x + width), "y": Json(y) },
    { "x": Json(x + width), "y": Json(y + height) },
    { "x": Json(x), "y": Json(y + height) },
  ])
}

///|
fn cutting_problem(
  quantity : Int32,
  sheet_width : Int32,
  sheet_height : Int32,
  cutting : @nest.CuttingConfig?,
) -> @nest.Problem raise @nest.NestError {
  let fields : Map[String, Json] = Map([
    (
      "sheet",
      Json({
        "contour": cutting_rect(0, 0, sheet_width, sheet_height),
        "holes": Json::array([]),
      }),
    ),
    (
      "parts",
      Json::array([
        Json({
          "id": Json("rectangle"),
          "quantity": Json(quantity),
          "contours": Json::array([cutting_rect(0, 0, 10, 10)]),
          "holes": Json::array([]),
        }),
      ]),
    ),
    ("gap", Json(0.0)),
    ("margin", Json(0.0)),
    ("rotations", Json({ "step_degrees": Json(90) })),
  ])
  match cutting {
    Some(config) =>
      fields["cutting"] = Json({
        "rapid_weight": Json(config.rapid_weight),
        "cut_weight": Json(config.cut_weight),
        "pierce_weight": Json(config.pierce_weight),
        "pierce_cost": Json(config.pierce_cost),
        "safe_height": Json(config.safe_height),
        "lead_in": Json(config.lead_in),
        "lead_out": Json(config.lead_out),
      })
    None => ()
  }
  @nest.Problem::from_json(Json(fields), precision={ digits: Some(2), })
}

///|
fn cutting_result(
  quantity : Int32,
  sheet_width : Int32,
  sheet_height : Int32,
  cutting : @nest.CuttingConfig?,
) -> @nest.NestingResult raise @nest.NestError {
  let problem = cutting_problem(quantity, sheet_width, sheet_height, cutting)
  @nest.nest_with_transforms(problem)
}

///|
test "cutting plans one rectangle deterministically with default cost" {
  let result = cutting_result(1, 20, 20, None) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  let problem = cutting_problem(1, 20, 20, None) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  let plan = @nest.plan_cutting(problem, result) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  let repeated = @nest.plan_cutting(problem, result) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  assert_eq(plan, repeated)
  assert_eq(plan.pierces, 1)
  assert_eq(plan.moves.length(), 8)
  assert_eq(plan.rapid_distance, 0.0)
  assert_eq(plan.cut_distance, 40.0)
  assert_eq(plan.cost, 6.0)

  let json = plan.to_json(precision={ digits: Some(2), }) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  guard json is Object(fields) else { fail("expected a cutting plan object") }
  assert_eq(fields.get("pierces"), Some(Json(1)))
  assert_eq(fields.get("rapid_distance"), Some(Json::number(0.0, repr="0")))
  assert_eq(fields.get("cut_distance"), Some(Json::number(40.0, repr="40")))
  assert_eq(fields.get("cost"), Some(Json::number(6.0, repr="6")))
  let moves_json = fields.get("moves").unwrap()
  guard moves_json is [.. moves] else { fail("expected cutting moves") }
  assert_eq(moves.length(), 8)
  guard moves[0] is Object(first) else { fail("expected first move object") }
  assert_eq(first.get("kind"), Some(Json("rapid")))
  assert_eq(first.get("contour_index"), Some(Json(0)))
  assert_eq(first.get("instance_id"), Some(Json(0)))
  assert_eq(first.get("from_x"), Some(Json::number(0.0, repr="0")))
  assert_eq(first.get("to_x"), Some(Json::number(0.0, repr="0")))
  assert_eq(first.get("safe_height"), Some(Json::number(0.0, repr="0")))

  let svg = plan.to_svg(precision={ digits: Some(2), }) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  assert_true(svg.has_prefix("<svg xmlns=\"http://www.w3.org/2000/svg\""))
  assert_true(svg.has_suffix("</svg>\n"))
  assert_true(svg.contains("viewBox=\"0 0 10 10\""))
  assert_true(svg.contains("data-kind=\"rapid\""))
  assert_true(svg.contains("data-kind=\"pierce\""))
  assert_true(svg.contains("data-kind=\"lead_in\""))
  assert_true(svg.contains("data-kind=\"cut\""))
  assert_true(svg.contains("data-kind=\"lead_out\""))
}

///|
test "cutting plans two rectangles with weighted leads in input units" {
  let config : @nest.CuttingConfig = {
    rapid_weight: 2.0,
    cut_weight: 0.5,
    pierce_weight: 3.0,
    pierce_cost: 4.0,
    safe_height: 5.0,
    lead_in: 1.0,
    lead_out: 2.0,
  }
  let result = cutting_result(2, 20, 10, Some(config)) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  let problem = cutting_problem(2, 20, 10, Some(config)) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  let plan = @nest.plan_cutting(problem, result) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  let repeated = @nest.plan_cutting(problem, result) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  assert_eq(plan, repeated)
  assert_eq(plan.pierces, 2)
  assert_eq(plan.moves.length(), 16)
  assert_eq(plan.cut_distance, 86.0)
  let expected_rapid = 1.0 + 85.0.sqrt()
  assert_true((plan.rapid_distance - expected_rapid).abs() < 0.000000001)
  let expected_cost = 2.0 * expected_rapid + 57.0
  assert_true((plan.cost - expected_cost).abs() < 0.000000001)

  let json = plan.to_json(precision={ digits: Some(2), }) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  guard json is Object(fields) else { fail("expected a cutting plan object") }
  assert_eq(fields.get("pierces"), Some(Json(2)))
  assert_eq(fields.get("cut_distance"), Some(Json::number(86.0, repr="86")))
  let moves_json = fields.get("moves").unwrap()
  guard moves_json is [.. moves] else { fail("expected cutting moves") }
  guard moves[0] is Object(first) else { fail("expected first move object") }
  assert_eq(first.get("kind"), Some(Json("rapid")))
  assert_eq(first.get("to_x"), Some(Json::number(-1.0, repr="-1")))
  assert_eq(first.get("safe_height"), Some(Json::number(5.0, repr="5")))

  let svg = plan.to_svg(precision={ digits: Some(2), }) catch {
    @nest.JsonError(message) => fail(message)
    @nest.PlacementFailed(message) => fail(message)
  }
  assert_true(svg.contains("data-safe-height=\"5\""))
  assert_true(svg.contains("x1=\"0\" y1=\"0\" x2=\"-1\" y2=\"0\""))
  assert_true(svg.contains("data-kind=\"lead_in\""))
  assert_true(svg.contains("data-kind=\"lead_out\""))
}
