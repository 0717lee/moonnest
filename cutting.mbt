///|
#derive(Eq, @debug.Debug)
pub(all) enum CuttingMoveKind {
  Rapid
  Pierce
  LeadIn
  Cut
  LeadOut
}

///|
#derive(Eq, @debug.Debug)
pub(all) struct CuttingMove {
  kind : CuttingMoveKind
  contour_index : Int32
  instance_id : Int32
  from_x : Double
  from_y : Double
  to_x : Double
  to_y : Double
  safe_height : Double
}

///|
#derive(Eq, @debug.Debug)
pub(all) struct CuttingPlan {
  moves : Array[CuttingMove]
  rapid_distance : Double
  cut_distance : Double
  pierces : Int32
  cost : Double
}

///|
priv struct CuttingContour {
  contour_index : Int32
  instance_id : Int32
  points : Array[(Double, Double)]
}

///|
priv struct CuttingOption {
  contour : CuttingContour
  start : Int32
  reversed : Bool
  entry_x : Double
  entry_y : Double
  exit_x : Double
  exit_y : Double
}

///|
fn cutting_distance(
  from_x : Double,
  from_y : Double,
  to_x : Double,
  to_y : Double,
) -> Double {
  let dx = to_x - from_x
  let dy = to_y - from_y
  (dx * dx + dy * dy).sqrt()
}

///|
fn cutting_lead_point(
  origin : (Double, Double),
  direction : (Double, Double),
  distance : Double,
) -> (Double, Double) {
  let length = (direction.0 * direction.0 + direction.1 * direction.1).sqrt()
  if length == 0.0 {
    return origin
  }
  (
    origin.0 + direction.0 * distance / length,
    origin.1 + direction.1 * distance / length,
  )
}

///|
fn cutting_options(
  contour : CuttingContour,
  lead_in : Double,
  lead_out : Double,
) -> Array[CuttingOption] {
  let count = contour.points.length()
  let result : Array[CuttingOption] = []
  for start in 0..<count {
    for reversed in [false, true] {
      let point = contour.points[start]
      let next_index = if reversed {
        (start - 1 + count) % count
      } else {
        (start + 1) % count
      }
      let previous_index = if reversed {
        (start + 1) % count
      } else {
        (start - 1 + count) % count
      }
      let next = contour.points[next_index]
      let previous = contour.points[previous_index]
      let entry = cutting_lead_point(
        point,
        (point.0 - next.0, point.1 - next.1),
        lead_in,
      )
      let exit = cutting_lead_point(
        point,
        (point.0 - previous.0, point.1 - previous.1),
        lead_out,
      )
      result.push({
        contour,
        start,
        reversed,
        entry_x: entry.0,
        entry_y: entry.1,
        exit_x: exit.0,
        exit_y: exit.1,
      })
    }
  }
  result
}

///|
fn cutting_option_better(
  candidate : CuttingOption,
  current : CuttingOption,
  from_x : Double,
  from_y : Double,
) -> Bool {
  let candidate_distance = cutting_distance(
    from_x,
    from_y,
    candidate.entry_x,
    candidate.entry_y,
  )
  let current_distance = cutting_distance(
    from_x,
    from_y,
    current.entry_x,
    current.entry_y,
  )
  if candidate_distance != current_distance {
    return candidate_distance < current_distance
  }
  if candidate.contour.contour_index != current.contour.contour_index {
    return candidate.contour.contour_index < current.contour.contour_index
  }
  if candidate.start != current.start {
    return candidate.start < current.start
  }
  if candidate.reversed != current.reversed {
    return !candidate.reversed
  }
  false
}

///|
fn cutting_nearest_neighbor(
  contours : Array[CuttingContour],
  options : Map[Int32, Array[CuttingOption]],
) -> Array[CuttingOption] {
  let remaining = contours
  let result : Array[CuttingOption] = []
  let mut from_x = 0.0
  let mut from_y = 0.0
  while !remaining.is_empty() {
    let mut selected = 0
    let mut best = options[remaining[0].contour_index][0]
    for i in 0..<remaining.length() {
      for candidate in options[remaining[i].contour_index] {
        if cutting_option_better(candidate, best, from_x, from_y) {
          best = candidate
          selected = i
        }
      }
    }
    result.push(best)
    ignore(remaining.remove(selected))
    from_x = best.exit_x
    from_y = best.exit_y
  }
  result
}

///|
fn cutting_two_opt(order : Array[CuttingOption]) -> Array[CuttingOption] {
  let result = order
  let mut improved = true
  while improved {
    improved = false
    for i in 0..<(result.length() - 1) {
      for j in (i + 1)..<result.length() {
        let before_x = if i == 0 { 0.0 } else { result[i - 1].exit_x }
        let before_y = if i == 0 { 0.0 } else { result[i - 1].exit_y }
        let mut old_cost = cutting_distance(
          before_x,
          before_y,
          result[i].entry_x,
          result[i].entry_y,
        )
        let mut new_cost = cutting_distance(
          before_x,
          before_y,
          result[j].entry_x,
          result[j].entry_y,
        )
        if j + 1 < result.length() {
          old_cost += cutting_distance(
            result[j].exit_x,
            result[j].exit_y,
            result[j + 1].entry_x,
            result[j + 1].entry_y,
          )
          new_cost += cutting_distance(
            result[i].exit_x,
            result[i].exit_y,
            result[j + 1].entry_x,
            result[j + 1].entry_y,
          )
        }
        for k in i..<j {
          old_cost += cutting_distance(
            result[k].exit_x,
            result[k].exit_y,
            result[k + 1].entry_x,
            result[k + 1].entry_y,
          )
          new_cost += cutting_distance(
            result[k + 1].exit_x,
            result[k + 1].exit_y,
            result[k].entry_x,
            result[k].entry_y,
          )
        }
        if new_cost < old_cost {
          let mut left = i
          let mut right = j
          while left < right {
            let temporary = result[left]
            result[left] = result[right]
            result[right] = temporary
            left += 1
            right -= 1
          }
          improved = true
        }
      }
    }
  }
  result
}

///|
fn cutting_reselect_options(
  order : Array[CuttingOption],
  options : Map[Int32, Array[CuttingOption]],
) -> Array[CuttingOption] {
  let result : Array[CuttingOption] = []
  let mut from_x = 0.0
  let mut from_y = 0.0
  for selected in order {
    let candidates = options[selected.contour.contour_index]
    let mut best = candidates[0]
    for candidate in candidates {
      if cutting_option_better(candidate, best, from_x, from_y) {
        best = candidate
      }
    }
    result.push(best)
    from_x = best.exit_x
    from_y = best.exit_y
  }
  result
}

///|
fn cutting_contours(layout : Layout, scale : Int64) -> Array[CuttingContour] {
  let instance_by_contour : Map[Int32, Int32] = Map([])
  for placement in layout.placements {
    instance_by_contour[placement.contour_index] = placement.instance_id
  }
  let result : Array[CuttingContour] = []
  for contour_index in 0..<layout.contours.length() {
    let path = layout.contours[contour_index]
    if path.is_empty() {
      continue
    }
    let divisor = scale.to_double()
    let points = path.map(fn(point) {
      (point.x.to_double() / divisor, point.y.to_double() / divisor)
    })
    if points.length() > 1 && points[0] == points[points.length() - 1] {
      ignore(points.pop())
    }
    result.push({
      contour_index,
      instance_id: match instance_by_contour.get(contour_index) {
        Some(instance_id) => instance_id
        None => -1
      },
      points,
    })
  }
  result
}

///|
fn cutting_push_move(
  moves : Array[CuttingMove],
  kind : CuttingMoveKind,
  option : CuttingOption,
  from : (Double, Double),
  to : (Double, Double),
  safe_height : Double,
) -> Unit {
  moves.push({
    kind,
    contour_index: option.contour.contour_index,
    instance_id: option.contour.instance_id,
    from_x: from.0,
    from_y: from.1,
    to_x: to.0,
    to_y: to.1,
    safe_height,
  })
}

///|
/// Builds a deterministic weighted cutting path from existing layout contours.
pub fn plan_cutting(
  problem : Problem,
  result : NestingResult,
) -> CuttingPlan raise NestError {
  let grid = json_config(problem.precision)
  let config = match problem.cutting {
    Some(value) => value
    None => CuttingConfig::default()
  }
  let contours = cutting_contours(result.layout, grid.scale)
  let options : Map[Int32, Array[CuttingOption]] = Map([])
  for contour in contours {
    options[contour.contour_index] = cutting_options(
      contour,
      config.lead_in,
      config.lead_out,
    )
  }
  let nearest = cutting_nearest_neighbor(contours, options)
  let ordered = cutting_reselect_options(cutting_two_opt(nearest), options)
  let moves : Array[CuttingMove] = []
  let mut rapid_distance = 0.0
  let mut cut_distance = 0.0
  let mut pierces = 0
  let mut from : (Double, Double) = (0.0, 0.0)
  for option in ordered {
    let contour = option.contour
    let count = contour.points.length()
    let start = contour.points[option.start]
    let entry = (option.entry_x, option.entry_y)
    let exit = (option.exit_x, option.exit_y)
    rapid_distance += cutting_distance(from.0, from.1, entry.0, entry.1)
    cutting_push_move(
      moves,
      CuttingMoveKind::Rapid,
      option,
      from,
      entry,
      config.safe_height,
    )
    cutting_push_move(
      moves,
      CuttingMoveKind::Pierce,
      option,
      entry,
      entry,
      config.safe_height,
    )
    cutting_push_move(
      moves,
      CuttingMoveKind::LeadIn,
      option,
      entry,
      start,
      config.safe_height,
    )
    for step in 0..<count {
      let from_index = if option.reversed {
        (option.start - step + count) % count
      } else {
        (option.start + step) % count
      }
      let to_index = if option.reversed {
        (from_index - 1 + count) % count
      } else {
        (from_index + 1) % count
      }
      let segment_from = contour.points[from_index]
      let segment_to = contour.points[to_index]
      cut_distance += cutting_distance(
        segment_from.0,
        segment_from.1,
        segment_to.0,
        segment_to.1,
      )
      cutting_push_move(
        moves,
        CuttingMoveKind::Cut,
        option,
        segment_from,
        segment_to,
        config.safe_height,
      )
    }
    cutting_push_move(
      moves,
      CuttingMoveKind::LeadOut,
      option,
      start,
      exit,
      config.safe_height,
    )
    cut_distance += config.lead_in + config.lead_out
    pierces += 1
    from = exit
  }
  let cost = config.rapid_weight * rapid_distance +
    config.cut_weight * cut_distance +
    (config.pierce_weight + config.pierce_cost) * pierces.to_double()
  { moves, rapid_distance, cut_distance, pierces, cost, }
}

///|
/// Serializes the cutting plan with coordinates in input units.
pub fn CuttingPlan::to_json(
  self : CuttingPlan,
  precision? : Precision,
) -> Json raise NestError {
  let effective : Precision = match precision {
    Some(value) => value
    None => { digits: Some(3), }
  }
  let config = json_config(Some(effective))
  let moves = self.moves.map(fn(item) raise NestError {
    {
      "kind": Json(
        match item.kind {
          CuttingMoveKind::Rapid => "rapid"
          CuttingMoveKind::Pierce => "pierce"
          CuttingMoveKind::LeadIn => "lead_in"
          CuttingMoveKind::Cut => "cut"
          CuttingMoveKind::LeadOut => "lead_out"
        },
      ),
      "contour_index": Json(item.contour_index),
      "instance_id": Json(item.instance_id),
      "from_x": json_number(item.from_x, config),
      "from_y": json_number(item.from_y, config),
      "to_x": json_number(item.to_x, config),
      "to_y": json_number(item.to_y, config),
      "safe_height": json_number(item.safe_height, config),
    }
  })
  {
    "moves": Json(moves),
    "rapid_distance": json_number(self.rapid_distance, config),
    "cut_distance": json_number(self.cut_distance, config),
    "pierces": Json(self.pierces),
    "cost": json_number(self.cost, config),
  }
}

///|
/// Renders the cutting plan as a standalone SVG in input units.
pub fn CuttingPlan::to_svg(
  self : CuttingPlan,
  precision? : Precision,
) -> String raise NestError {
  let effective : Precision = match precision {
    Some(value) => value
    None => { digits: Some(3), }
  }
  let config = json_config(Some(effective))
  let mut min_x = 0.0
  let mut min_y = 0.0
  let mut max_x = 0.0
  let mut max_y = 0.0
  if self.moves.length() > 0 {
    let first = self.moves[0]
    min_x = first.from_x
    min_y = first.from_y
    max_x = first.from_x
    max_y = first.from_y
  }
  for item in self.moves {
    if item.from_x < min_x {
      min_x = item.from_x
    }
    if item.from_y < min_y {
      min_y = item.from_y
    }
    if item.to_x < min_x {
      min_x = item.to_x
    }
    if item.to_y < min_y {
      min_y = item.to_y
    }
    if item.from_x > max_x {
      max_x = item.from_x
    }
    if item.from_y > max_y {
      max_y = item.from_y
    }
    if item.to_x > max_x {
      max_x = item.to_x
    }
    if item.to_y > max_y {
      max_y = item.to_y
    }
  }
  let width = if max_x > min_x { max_x - min_x } else { 1.0 }
  let height = if max_y > min_y { max_y - min_y } else { 1.0 }
  let body = StringBuilder()
  body.write_string(
    "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"\{format_number(min_x, config)} \{format_number(min_y, config)} \{format_number(width, config)} \{format_number(height, config)}\">\n",
  )
  for item in self.moves {
    let kind = match item.kind {
      CuttingMoveKind::Rapid => "rapid"
      CuttingMoveKind::Pierce => "pierce"
      CuttingMoveKind::LeadIn => "lead_in"
      CuttingMoveKind::Cut => "cut"
      CuttingMoveKind::LeadOut => "lead_out"
    }
    let color = match item.kind {
      CuttingMoveKind::Rapid => "#94a3b8"
      CuttingMoveKind::Pierce => "#dc2626"
      CuttingMoveKind::LeadIn => "#f59e0b"
      CuttingMoveKind::Cut => "#2563eb"
      CuttingMoveKind::LeadOut => "#059669"
    }
    body.write_string(
      "<line data-kind=\"\{kind}\" data-contour-index=\"\{item.contour_index}\" data-instance-id=\"\{item.instance_id}\" data-safe-height=\"\{format_number(item.safe_height, config)}\" x1=\"\{format_number(item.from_x, config)}\" y1=\"\{format_number(item.from_y, config)}\" x2=\"\{format_number(item.to_x, config)}\" y2=\"\{format_number(item.to_y, config)}\" stroke=\"\{color}\" stroke-width=\"0.2\"/>\n",
    )
  }
  body.write_string("</svg>\n")
  body.to_string()
}
