///|
#derive(Eq, @debug.Debug)
pub(all) enum ValidationSeverity {
  Error
  Warning
}

///|
#derive(Eq, @debug.Debug)
pub(all) struct ValidationIssue {
  severity : ValidationSeverity
  code : String
  message : String
  instance_id : Int32?
}

///|
#derive(Eq, @debug.Debug)
pub(all) struct ValidationReport {
  issues : Array[ValidationIssue]
  checked_instances : Int32
  checked_pairs : Int32
}

///|
pub fn validate_layout(
  problem : Problem,
  result : NestingResult,
) -> ValidationReport raise NestError {
  let config = geometry_config(problem.precision)
  let normalized = normalize_problem(problem, config)
  let instances = result.layout.instances.copy()
  instances.sort_by(fn(a, b) {
    if a.instance_id < b.instance_id {
      -1
    } else if a.instance_id > b.instance_id {
      1
    } else {
      0
    }
  })
  let stocks : Array[Stock] = match normalized.sheets {
    Some(specs) => {
      let result : Array[Stock] = []
      for spec in specs {
        for _ in 0..<spec.quantity {
          result.push(spec.stock)
        }
      }
      result
    }
    None => [normalized.sheet]
  }
  let usable = stocks.map(fn(stock) raise NestError {
    prepare_sheet(
      stock.contour,
      stock.holes,
      round_away(normalized.margin * config.scale.to_double()).to_int64(),
      normalized.sheet_margin,
      round_away(normalized.hole_clearance * config.scale.to_double()).to_int64(),
      config,
      normalized.join,
    )
  })
  let issues : Array[ValidationIssue] = []
  let placed : Array[(Instance, @moonclip.Paths64)] = []
  let mut total_area2 = 0L
  let mut checked_pairs = 0
  for instance in instances {
    if instance.part < 0 || instance.part >= normalized.parts.length() {
      issues.push({
        severity: ValidationSeverity::Error,
        code: "invalid_part",
        message: "instance {instance.instance_id} references unknown part {instance.part}",
        instance_id: Some(instance.instance_id),
      })
      continue
    }
    if instance.sheet < 0 || instance.sheet >= usable.length() {
      issues.push({
        severity: ValidationSeverity::Error,
        code: "invalid_sheet",
        message: "instance {instance.instance_id} references unknown sheet {instance.sheet}",
        instance_id: Some(instance.instance_id),
      })
      continue
    }
    let oriented = oriented_part_at(
      normalized.parts[instance.part],
      instance.part,
      instance.rotation_degrees,
      instance.mirrored,
    )
    let material = translate_paths(
      oriented.material,
      instance.translation_x,
      instance.translation_y,
    )
    let intersection = match
      @moonclip.boolean_op(
        material,
        usable[instance.sheet],
        @moonclip.Intersection,
        fill_rule=@moonclip.NonZero,
        limits=config.limits,
      ) {
      Ok(paths) => paths
      Err(error) => raise JsonError(error.message())
    }
    if material_area2(intersection) != material_area2(material) {
      issues.push({
        severity: ValidationSeverity::Error,
        code: "outside_sheet",
        message: "instance {instance.instance_id} is outside the usable sheet area",
        instance_id: Some(instance.instance_id),
      })
    }
    total_area2 = checked_add(total_area2, material_area2(material))
    placed.push((instance, material))
  }
  for i in 0..<placed.length() {
    let first = placed[i].0
    for j in (i + 1)..<placed.length() {
      let second = placed[j].0
      if first.sheet != second.sheet {
        continue
      }
      checked_pairs += 1
      let intersection = match
        @moonclip.boolean_op(
          placed[i].1,
          placed[j].1,
          @moonclip.Intersection,
          fill_rule=@moonclip.NonZero,
          limits=config.limits,
        ) {
        Ok(paths) => paths
        Err(error) => raise JsonError(error.message())
      }
      if material_area2(intersection) != 0L {
        issues.push({
          severity: ValidationSeverity::Error,
          code: "overlap",
          message: "instances {first.instance_id} and {second.instance_id} overlap on sheet {first.sheet}",
          instance_id: Some(first.instance_id),
        })
      }
    }
  }
  let expected_fixed = normalized.fixed.copy()
  expected_fixed.sort_by(fn(a, b) {
    if a.sheet < b.sheet {
      -1
    } else if a.sheet > b.sheet {
      1
    } else {
      0
    }
  })
  let fixed_instances = instances.filter(fn(instance) {
    instance.origin is PlacementOrigin::Fixed
  })
  for i in 0..<expected_fixed.length() {
    if i >= fixed_instances.length() {
      issues.push({
        severity: ValidationSeverity::Error,
        code: "fixed_count",
        message: "layout is missing a fixed instance",
        instance_id: None,
      })
      break
    }
    let expected = expected_fixed[i]
    let actual = fixed_instances[i]
    if actual.part != expected.part ||
      actual.sheet != expected.sheet ||
      actual.rotation_degrees != expected.rotation_degrees ||
      actual.mirrored != expected.mirrored ||
      actual.translation_x != expected.translation_x ||
      actual.translation_y != expected.translation_y {
      issues.push({
        severity: ValidationSeverity::Error,
        code: "fixed_mismatch",
        message: "fixed instance {actual.instance_id} does not match problem.fixed[{i}]",
        instance_id: Some(actual.instance_id),
      })
    }
  }
  if fixed_instances.length() > expected_fixed.length() {
    let actual = fixed_instances[expected_fixed.length()]
    issues.push({
      severity: ValidationSeverity::Error,
      code: "fixed_count",
      message: "layout contains an unexpected fixed instance {actual.instance_id}",
      instance_id: Some(actual.instance_id),
    })
  }
  if total_area2 != result.layout.area2 {
    issues.push({
      severity: ValidationSeverity::Error,
      code: "area_mismatch",
      message: "instance material area {total_area2} does not match layout area {result.layout.area2}",
      instance_id: None,
    })
  }
  let ordered_issues = issues.mapi(fn(index, issue) { (index, issue) })
  ordered_issues.sort_by(fn(a, b) {
    let by_instance = match (a.1.instance_id, b.1.instance_id) {
      (Some(first), Some(second)) =>
        if first < second {
          -1
        } else if first > second {
          1
        } else {
          0
        }
      (Some(_), None) => -1
      (None, Some(_)) => 1
      (None, None) => 0
    }
    if by_instance != 0 {
      by_instance
    } else if a.0 < b.0 {
      -1
    } else if a.0 > b.0 {
      1
    } else {
      0
    }
  })
  let sorted_issues = ordered_issues.map(fn(item) { item.1 })
  {
    issues: sorted_issues,
    checked_instances: instances.length(),
    checked_pairs,
  }
}

///|
pub fn ValidationReport::to_json(self : ValidationReport) -> Json {
  let issues = self.issues.map(fn(issue) {
    {
      "severity": Json(
        match issue.severity {
          ValidationSeverity::Error => "error"
          ValidationSeverity::Warning => "warning"
        },
      ),
      "code": Json(issue.code),
      "message": Json(issue.message),
      "instance_id": match issue.instance_id {
        Some(instance_id) => Json(instance_id)
        None => Json::null()
      },
    }
  })
  {
    "issues": Json(issues),
    "checked_instances": Json(self.checked_instances),
    "checked_pairs": Json(self.checked_pairs),
  }
}

///|
pub fn ValidationReport::has_errors(self : ValidationReport) -> Bool {
  self.issues.any(fn(issue) { issue.severity is ValidationSeverity::Error })
}
