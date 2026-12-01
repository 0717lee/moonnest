///|
fn manufacturing_rect(
  x : Int32,
  y : Int32,
  width : Int32,
  height : Int32,
) -> Json {
  Json([
    { "x": Json(x), "y": Json(y) },
    { "x": Json(x + width), "y": Json(y) },
    { "x": Json(x + width), "y": Json(y + height) },
    { "x": Json(x), "y": Json(y + height) },
  ])
}

///|
fn manufacturing_base() -> Json {
  {
    "sheet": {
      "contour": manufacturing_rect(0, 0, 40, 40),
      "holes": Json::array([]),
    },
    "parts": Json::array([
      {
        "id": "plate",
        "quantity": Json(1),
        "contours": Json::array([manufacturing_rect(0, 0, 10, 10)]),
        "holes": Json::array([]),
      },
    ]),
    "gap": Json(0.0),
    "margin": Json(0.0),
    "rotations": { "step_degrees": 90 },
  }
}

///|
fn manufacturing_with_fields(
  base : Json,
  additions : Array[(String, Json)],
) -> Json {
  match base {
    Object(fields) => {
      let merged : Map[String, Json] = Map([])
      for (key, value) in fields {
        merged[key] = value
      }
      for (key, value) in additions {
        merged[key] = value
      }
      Json(merged)
    }
    _ => Json::null()
  }
}

///|
test "machine envelope rejects oversized stock" {
  let value = manufacturing_with_fields(manufacturing_base(), [
    (
      "machine",
      Json({ "id": Json("small"), "max_width": Json(5), "max_height": Json(5) }),
    ),
  ])
  let mut rejected = false
  ignore(@nest.Problem::from_json(value, precision={ digits: Some(0), })) catch {
    @nest.JsonError(_) => rejected = true
    @nest.PlacementFailed(_) => rejected = true
  }
  assert_true(rejected)
}

///|
test "grain direction filters allowed placement rotations" {
  let value = manufacturing_with_fields(manufacturing_base(), [
    (
      "parts",
      Json::array([
        {
          "id": "grained",
          "quantity": Json(1),
          "contours": Json::array([manufacturing_rect(0, 0, 10, 20)]),
          "holes": Json::array([]),
          "rules": { "grain_degrees": 90, "grain_tolerance_degrees": 0 },
        },
      ]),
    ),
  ])
  let problem = @nest.Problem::from_json(value, precision={ digits: Some(0), })
  let layout = @nest.nest(problem)
  assert_eq(layout.instances.length(), 1)
  assert_eq(layout.instances[0].rotation_degrees, 90)
}

///|
test "part edge clearance can make a part unplaceable" {
  let value = manufacturing_with_fields(manufacturing_base(), [
    (
      "sheet",
      { "contour": manufacturing_rect(0, 0, 20, 20), "holes": Json::array([]) },
    ),
    (
      "parts",
      Json::array([
        {
          "id": "clearance",
          "quantity": Json(1),
          "contours": Json::array([manufacturing_rect(0, 0, 10, 10)]),
          "holes": Json::array([]),
          "rules": { "edge_clearance": 6 },
        },
      ]),
    ),
  ])
  let problem = @nest.Problem::from_json(value, precision={ digits: Some(0), })
  let layout = @nest.nest(problem)
  assert_eq(layout.instances.length(), 0)
  assert_eq(layout.unplaced.length(), 1)
}

///|
test "layout JSON exposes time budget and telemetry" {
  let value = manufacturing_with_fields(manufacturing_base(), [
    ("budget", { "max_milliseconds": 1000 }),
  ])
  let problem = @nest.Problem::from_json(value, precision={ digits: Some(0), })
  let layout = @nest.nest(problem)
  let text = layout.to_json().stringify()
  assert_true(text.contains("\"max_milliseconds\""))
  assert_true(text.contains("\"cache_hits\""))
}
