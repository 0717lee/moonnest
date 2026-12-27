///|
fn rectangle(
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
fn normalize_test_union(
  paths : @moonclip.Paths64,
) -> @moonclip.Paths64 raise NestError {
  let converted : DoublePaths = paths.map(fn(path) {
    path.map(fn(point) { (point.x.to_double(), point.y.to_double()) })
  })
  normalize_double_convex_union_data(converted).contours
}

///|
fn test_engine(config : GeometryConfig, rotations : Array[Int32]) -> Engine {
  {
    config,
    sheet_contour: [],
    sheet_holes: [],
    part_gaps: [],
    pair_gaps: [],
    margin: 0L,
    sheet_margin: None,
    hole_clearance: 0L,
    join: GapJoin::Miter,
    quality: [],
    strategy: SearchStrategy::default(),
    budget: SearchBudget::default(),
    suites: [],
    cache: GeometryCache::default(),
    rotations,
    started_at: @bench.monotonic_clock_start(),
    stats: {
      iterations: 0,
      placements: 0,
      rejected: 0,
      nfps: 0,
      candidates: 0,
      nodes: 0,
      backtracks: 0,
      budget_exhausted: false,
      elapsed_ms: 0.0,
      cache_hits: 0,
      started_at: @bench.monotonic_clock_start(),
    },
  }
}

///|
test "rotation validation and deduplication" {
  assert_eq(rotation_angles({ step_degrees: 90, }), [0, 90, 180, 270])
  assert_eq(rotation_angles({ step_degrees: 0, }).length(), 72)
  assert_eq(rotation_angles({ step_degrees: 7, }).length(), 0)
  let config = geometry_config(Some({ digits: Some(3), }))
  let engine : Engine = {
    config,
    sheet_contour: [],
    sheet_holes: [],
    part_gaps: [],
    pair_gaps: [],
    margin: 0L,
    sheet_margin: None,
    hole_clearance: 0L,
    join: GapJoin::Miter,
    quality: [],
    strategy: SearchStrategy::default(),
    budget: SearchBudget::default(),
    suites: [],
    cache: GeometryCache::default(),
    rotations: [0, 90, 180, 270],
    started_at: @bench.monotonic_clock_start(),
    stats: {
      iterations: 0,
      placements: 0,
      rejected: 0,
      nfps: 0,
      candidates: 0,
      nodes: 0,
      backtracks: 0,
      budget_exhausted: false,
      elapsed_ms: 0.0,
      cache_hits: 0,
      started_at: @bench.monotonic_clock_start(),
    },
  }
  let part : Part = {
    id: "square",
    quantity: 1,
    contours: [rectangle(0L, 0L, 10_000L, 10_000L)],
    holes: [],
    gap: None,
    rules: PartRules::default(),
  }
  let orientations = engine.orientations(part, 0)
  assert_eq(orientations.length(), 1)
  assert_eq(orientations[0].degrees, 0)
}

///|
test "rectangular orientations deduplicate opposite rotations" {
  let config = geometry_config(Some({ digits: Some(0), }))
  let engine : Engine = {
    config,
    sheet_contour: [],
    sheet_holes: [],
    part_gaps: [],
    pair_gaps: [],
    margin: 0L,
    sheet_margin: None,
    hole_clearance: 0L,
    join: GapJoin::Miter,
    quality: [],
    strategy: SearchStrategy::default(),
    budget: SearchBudget::default(),
    suites: [],
    cache: GeometryCache::default(),
    rotations: [0, 90, 180, 270],
    started_at: @bench.monotonic_clock_start(),
    stats: {
      iterations: 0,
      placements: 0,
      rejected: 0,
      nfps: 0,
      candidates: 0,
      nodes: 0,
      backtracks: 0,
      budget_exhausted: false,
      elapsed_ms: 0.0,
      cache_hits: 0,
      started_at: @bench.monotonic_clock_start(),
    },
  }
  let part : Part = {
    id: "bar",
    quantity: 1,
    contours: [rectangle(0L, 0L, 10L, 20L)],
    holes: [],
    gap: None,
    rules: PartRules::default(),
  }
  let orientations = engine.orientations(part, 0)
  assert_eq(orientations.length(), 2)
  assert_eq(orientations[0].degrees, 0)
  assert_eq(orientations[1].degrees, 90)
}

///|
test "candidate search generates sheet-aligned and contact positions" {
  let config = geometry_config(Some({ digits: Some(3), }))
  let orientation : OrientedPart = {
    index: 0,
    degrees: 0,
    mirrored: false,
    priority: 0,
    material: [rectangle(0L, 0L, 10_000L, 10_000L)],
    clearance: None,
    source_x: 0L,
    source_y: 0L,
    rotated_x: 0L,
    rotated_y: 0L,
    area2: 200_000_000L,
    bounds: (0L, 0L, 10_000L, 10_000L),
    clearance_bounds: (0L, 0L, 10_000L, 10_000L),
    setup_cost: 0.0,
    edge_clearance: 0.0,
  }
  let stats : Stats = {
    iterations: 0,
    placements: 0,
    rejected: 0,
    nfps: 0,
    candidates: 0,
    nodes: 0,
    backtracks: 0,
    budget_exhausted: false,
    elapsed_ms: 0.0,
    cache_hits: 0,
    started_at: @bench.monotonic_clock_start(),
  }
  let engine = test_engine(config, [0])
  engine.part_gaps.push(0L)
  let empty = search_candidates(
    orientation,
    [],
    [rectangle(0L, 0L, 20_000L, 10_000L)],
    config,
    stats,
    engine,
  )
  assert_true(
    empty.any(fn(candidate) { candidate.x == 0L && candidate.y == 0L }),
  )
  assert_true(
    empty.any(fn(candidate) { candidate.x == 10_000L && candidate.y == 0L }),
  )
  let occupied : Array[Obstacle] = [
    { part: 0, material: [rectangle(0L, 0L, 10_000L, 10_000L)], },
  ]
  let candidates = search_candidates(
    orientation,
    occupied,
    [rectangle(0L, 0L, 20_000L, 10_000L)],
    config,
    stats,
    engine,
  )
  assert_true(
    candidates.any(fn(candidate) { candidate.x == 10_000L && candidate.y == 0L }),
  )
}

///|
test "minkowski candidate generation keeps contour pairs independent" {
  let config = geometry_config(Some({ digits: Some(3), }))
  let moving : OrientedPart = {
    index: 1,
    degrees: 0,
    mirrored: false,
    priority: 0,
    material: [
      rectangle(0L, 0L, 10_000L, 10_000L),
      rectangle(20_000L, 0L, 10_000L, 10_000L),
    ],
    clearance: None,
    source_x: 0L,
    source_y: 0L,
    rotated_x: 0L,
    rotated_y: 0L,
    area2: 400_000_000L,
    bounds: (0L, 0L, 30_000L, 10_000L),
    clearance_bounds: (0L, 0L, 30_000L, 10_000L),
    setup_cost: 0.0,
    edge_clearance: 0.0,
  }
  let stats : Stats = {
    iterations: 0,
    placements: 0,
    rejected: 0,
    nfps: 0,
    candidates: 0,
    nodes: 0,
    backtracks: 0,
    budget_exhausted: false,
    elapsed_ms: 0.0,
    cache_hits: 0,
    started_at: @bench.monotonic_clock_start(),
  }
  let engine = test_engine(config, [0])
  engine.part_gaps.push(0L)
  engine.part_gaps.push(0L)
  let candidates = search_candidates(
    moving,
    [{ part: 0, material: [rectangle(0L, 0L, 10_000L, 10_000L)], }],
    [rectangle(0L, 0L, 40_000L, 10_000L)],
    config,
    stats,
    engine,
  )
  assert_eq(stats.nfps, 1)
  assert_true(
    candidates.any(fn(candidate) { candidate.x == 10_000L && candidate.y == 0L }),
  )
}

///|
test "longest side strategy orders a long bar before a square" {
  let config = geometry_config(Some({ digits: Some(0), }))
  let engine = test_engine(config, [0])
  engine.part_gaps.push(0L)
  engine.part_gaps.push(0L)
  let square : Part = {
    id: "square",
    quantity: 1,
    contours: [rectangle(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: PartRules::default(),
  }
  let bar : Part = {
    id: "bar",
    quantity: 1,
    contours: [rectangle(0L, 0L, 6L, 15L)],
    holes: [],
    gap: None,
    rules: PartRules::default(),
  }
  let orientations = [
    engine.orientations(square, 0),
    engine.orientations(bar, 1),
  ]
  let strategy : SearchStrategy = {
    order: PartOrder::LongestSide,
    gravity: Gravity::LeftBottom,
    scoring: CandidateScoring::Distance,
  }
  let order = feasible_order([0, 1], orientations, strategy)
  assert_eq(order[0].orientation.index, 1)
}

///|
test "long bar fits a narrow tall sheet" {
  let config = geometry_config(Some({ digits: Some(0), }))
  let engine = test_engine(config, [0])
  engine.part_gaps.push(0L)
  let part : Part = {
    id: "bar",
    quantity: 1,
    contours: [rectangle(0L, 0L, 6L, 15L)],
    holes: [],
    gap: None,
    rules: PartRules::default(),
  }
  let orientation = oriented_part_at(part, 0, 0, false)
  let stats : Stats = {
    iterations: 0,
    placements: 0,
    rejected: 0,
    nfps: 0,
    candidates: 0,
    nodes: 0,
    backtracks: 0,
    budget_exhausted: false,
    elapsed_ms: 0.0,
    cache_hits: 0,
    started_at: @bench.monotonic_clock_start(),
  }
  let sheet = [rectangle(0L, 0L, 10L, 15L)]
  let candidates = search_candidates(
    orientation,
    [],
    sheet,
    config,
    stats,
    engine,
  )
  assert_true(!candidates.is_empty())
  assert_true(
    try_candidates(candidates, [], sheet, config, stats, engine) is Some(_),
  )
}

///|
test "compaction moves searched instances but preserves fixed ones" {
  let config = geometry_config(Some({ digits: Some(0), }))
  let engine = test_engine(config, [0])
  engine.part_gaps.push(0L)
  let part : Part = {
    id: "square",
    quantity: 1,
    contours: [rectangle(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: PartRules::default(),
  }
  let orientation = oriented_part_at(part, 0, 0, false)
  let fixed : Candidate = {
    orientation,
    x: 0L,
    y: 0L,
    origin: PlacementOrigin::Fixed,
    quality_cost: 0L,
    source: CandidateSource::FixedPoint,
  }
  let searched : Candidate = {
    orientation,
    x: 10L,
    y: 10L,
    origin: PlacementOrigin::Searched,
    quality_cost: 0L,
    source: CandidateSource::SheetCorner,
  }
  let (compressed, report) = compress_candidates(
    [fixed, searched],
    [],
    [rectangle(0L, 0L, 20L, 20L)],
    engine,
  )
  assert_eq(compressed[0].x, 0L)
  assert_eq(compressed[0].y, 0L)
  assert_true(compressed[1].x < 10L || compressed[1].y < 10L)
  assert_true(report.iterations > 0)
  assert_true(report.after_width <= report.before_width)
  assert_true(report.after_height <= report.before_height)
}

///|
test "local improvement reduces orthogonal bounding size" {
  let config = geometry_config(Some({ digits: Some(0), }))
  let engine = test_engine(config, [0])
  engine.part_gaps.push(0L)
  engine.part_gaps.push(0L)
  let large_part : Part = {
    id: "large",
    quantity: 1,
    contours: [rectangle(0L, 0L, 10L, 10L)],
    holes: [],
    gap: None,
    rules: PartRules::default(),
  }
  let small_part : Part = {
    id: "small",
    quantity: 1,
    contours: [rectangle(0L, 0L, 5L, 5L)],
    holes: [],
    gap: None,
    rules: PartRules::default(),
  }
  let large = oriented_part_at(large_part, 0, 0, false)
  let small = oriented_part_at(small_part, 1, 0, false)
  let placed : Array[Candidate] = [
    {
      orientation: large,
      x: 10L,
      y: 0L,
      origin: PlacementOrigin::Searched,
      quality_cost: 0L,
      source: CandidateSource::SheetCorner,
    },
    {
      orientation: small,
      x: 0L,
      y: 0L,
      origin: PlacementOrigin::Searched,
      quality_cost: 0L,
      source: CandidateSource::SheetCorner,
    },
  ]
  let improved = improve_candidates(
    placed,
    [],
    [rectangle(0L, 0L, 30L, 10L)],
    engine,
    [[large], [small]],
  )
  let (before_width, _) = placed_bounds_size(placed, 1L)
  let (after_width, _) = placed_bounds_size(improved, 1L)
  assert_true(after_width < before_width)
}

///|
test "local improvement supports sloped material and preserves fixed instances" {
  let config = geometry_config(Some({ digits: Some(0), }))
  let engine = test_engine(config, [0])
  engine.part_gaps.push(0L)
  engine.part_gaps.push(0L)
  let triangle_part : Part = {
    id: "triangle",
    quantity: 1,
    contours: [
      [
        @moonclip.Point64::new(0L, 0L),
        @moonclip.Point64::new(10L, 3L),
        @moonclip.Point64::new(-3L, 10L),
      ],
    ],
    holes: [],
    gap: None,
    rules: PartRules::default(),
  }
  let square_part : Part = {
    id: "fixed",
    quantity: 1,
    contours: [rectangle(0L, 0L, 5L, 5L)],
    holes: [],
    gap: None,
    rules: PartRules::default(),
  }
  let triangle = oriented_part_at(triangle_part, 0, 0, false)
  let square = oriented_part_at(square_part, 1, 0, false)
  let fixed : Candidate = {
    orientation: square,
    x: 0L,
    y: 0L,
    origin: PlacementOrigin::Fixed,
    quality_cost: 0L,
    source: CandidateSource::FixedPoint,
  }
  let searched : Candidate = {
    orientation: triangle,
    x: 15L,
    y: 15L,
    origin: PlacementOrigin::Searched,
    quality_cost: 0L,
    source: CandidateSource::SheetCorner,
  }
  let improved = improve_candidates(
    [fixed, searched],
    [],
    [rectangle(0L, 0L, 40L, 40L)],
    engine,
    [[triangle], [square]],
  )
  assert_eq(improved[0].x, 0L)
  assert_eq(improved[0].y, 0L)
  assert_true(improved[1].x < 15L || improved[1].y < 15L)
}

///|
test "offset rounding and area accumulation" {
  assert_eq(round_away(1.5), 2.0)
  assert_eq(round_away(-1.5), -2.0)
  assert_eq(checked_add(1L, 2L), 3L)
  assert_eq(
    exact_area2([
      @moonclip.Point64::new(-1_000_000_000L, -1_000_000_000L),
      @moonclip.Point64::new(1_000_000_000L, -1_000_000_000L),
      @moonclip.Point64::new(1_000_000_000L, 1_000_000_000L),
      @moonclip.Point64::new(-1_000_000_000L, 1_000_000_000L),
    ]),
    8_000_000_000_000_000_000L,
  )
  assert_eq(reversed(rectangle(0L, 0L, 10_000L, 10_000L)), [
    @moonclip.Point64::new(0L, 10_000L),
    @moonclip.Point64::new(10_000L, 10_000L),
    @moonclip.Point64::new(10_000L, 0L),
    @moonclip.Point64::new(0L, 0L),
  ])
  let config = geometry_config(Some({ digits: Some(3), }))
  assert_eq(
    material_area2(
      inflate_material(
        [rectangle(0L, 0L, 10_000L, 10_000L)],
        1_000L,
        config,
        GapJoin::Miter,
      ),
    ),
    288_000_000L,
  )
}

///|
test "checked area addition rejects overflow" {
  let mut positive = ""
  ignore(checked_add(8_000_000_000_000_000_000L, 8_000_000_000_000_000_000L)) catch {
    JsonError(message) => positive = message
    PlacementFailed(_) => ()
  }
  assert_eq(positive, "layout area exceeds Int64")
  let mut negative = ""
  ignore(checked_add(-8_000_000_000_000_000_000L, -8_000_000_000_000_000_000L)) catch {
    JsonError(message) => negative = message
    PlacementFailed(_) => ()
  }
  assert_eq(negative, "layout area exceeds Int64")
}

///|
test "polygon and combined areas reject overflow" {
  let square = rectangle(
    -1_000_000_000L, -1_000_000_000L, 2_000_000_000L, 2_000_000_000L,
  )
  let repeated = square.copy()
  for point in square {
    repeated.push(point)
  }
  let mut polygon = ""
  ignore(exact_area2(repeated)) catch {
    JsonError(message) => polygon = message
    PlacementFailed(_) => ()
  }
  assert_eq(polygon, "polygon area exceeds Int64")
  let mut combined = ""
  ignore(material_area2([square, square])) catch {
    JsonError(message) => combined = message
    PlacementFailed(_) => ()
  }
  assert_eq(combined, "combined polygon area exceeds Int64")
}

///|
test "double area falls back beyond the exact Int64 range" {
  let square = rectangle(
    -1_000_000_000L, -1_000_000_000L, 2_000_000_000L, 2_000_000_000L,
  )
  let repeated = square.copy()
  for point in square {
    repeated.push(point)
  }
  let path = repeated.map(fn(point) {
    (point.x.to_double(), point.y.to_double())
  })
  assert_eq(double_area2(path), 16_000_000_000_000_000_000.0)
}

///|
test "sheet inset preserves geometry resource errors" {
  let config = {
    ..geometry_config(Some({ digits: Some(3), })),
    limits: { max_input_paths: 0, max_input_vertices: 100_000, },
  }
  let mut failed = false
  ignore(
    inset_path(
      rectangle(0L, 0L, 10_000L, 10_000L),
      1_000L,
      config,
      GapJoin::Miter,
    ),
  ) catch {
    JsonError(message) => failed = message.contains("Resource limit exceeded")
    PlacementFailed(_) => ()
  }
  assert_true(failed)
}

///|
test "gap join strategies change clearance geometry deterministically" {
  let config = geometry_config(Some({ digits: Some(3), }))
  let triangle : @moonclip.Path64 = [
    @moonclip.Point64::new(0L, 0L),
    @moonclip.Point64::new(10_000L, 0L),
    @moonclip.Point64::new(0L, 10_000L),
  ]
  let miter = material_area2(
    inflate_material([triangle], 1_000L, config, GapJoin::Miter),
  )
  let round = material_area2(
    inflate_material([triangle], 1_000L, config, GapJoin::Round),
  )
  let bevel = material_area2(
    inflate_material([triangle], 1_000L, config, GapJoin::Bevel),
  )
  let square = material_area2(
    inflate_material([triangle], 1_000L, config, GapJoin::Square),
  )
  assert_true(round < miter)
  assert_true(bevel < miter)
  assert_true(square >= bevel)
}

///|
test "clearance reports a hole closed by expansion" {
  let config = geometry_config(Some({ digits: Some(0), }))
  let frame : @moonclip.Paths64 = [
    rectangle(0L, 0L, 10L, 10L),
    reversed(rectangle(4L, 4L, 2L, 2L)),
  ]
  let mut failed = false
  ignore(inflate_material(frame, 2L, config, GapJoin::Miter)) catch {
    JsonError(message) => failed = message.contains("hole")
    PlacementFailed(_) => ()
  }
  assert_true(failed)
}

///|
fn region_location(
  region : @moonclip.Paths64,
  point : @moonclip.Point64,
) -> @moonclip.PointLocation {
  let mut inside = false
  for path in region {
    match @moonclip.point_in_polygon(point, path, limits=Default::default()) {
      Ok(@moonclip.OnBoundary) => return @moonclip.OnBoundary
      Ok(@moonclip.Inside) => inside = !inside
      Ok(@moonclip.Outside) => ()
      Err(error) => abort(error.message())
    }
  }
  if inside {
    @moonclip.Inside
  } else {
    @moonclip.Outside
  }
}

///|
fn assert_region_matches_overlap(
  moving : @moonclip.Paths64,
  stationary : @moonclip.Paths64,
  region : @moonclip.Paths64,
  config : GeometryConfig,
  lower : Int64,
  upper : Int64,
) -> Unit raise NestError {
  for y in lower..<=upper {
    for x in lower..<=upper {
      let point = @moonclip.Point64::new(x, y)
      let overlap = paths_overlap(
        translate_paths(moving, x, y),
        stationary,
        config,
      )
      let forbidden = region_location(region, point) == @moonclip.Inside
      if forbidden != overlap {
        abort(
          "NFP membership differs from exact overlap at (\{x}, \{y}): forbidden=\{forbidden} overlap=\{overlap}",
        )
      }
    }
  }
}

///|
fn debug_region(
  moving : @moonclip.Paths64,
  stationary : @moonclip.Paths64,
  config : GeometryConfig,
) -> @moonclip.Paths64 {
  no_fit_region_paths(moving, stationary, config) catch {
    JsonError(message) => abort(message)
    PlacementFailed(message) => abort(message)
  }
}

///|
test "convex decomposition preserves L material" {
  let config = geometry_config(Some({ digits: Some(0), }))
  let region : @moonclip.Paths64 = [
    [
      @moonclip.Point64::new(0L, 0L),
      @moonclip.Point64::new(20L, 0L),
      @moonclip.Point64::new(20L, 5L),
      @moonclip.Point64::new(5L, 5L),
      @moonclip.Point64::new(5L, 20L),
      @moonclip.Point64::new(0L, 20L),
    ],
  ]
  let pieces = convex_decomposition(region, config)
  for y in -1L..<=21L {
    for x in -1L..<=21L {
      let point = @moonclip.Point64::new(x, y)
      let original = region_location(region, point) != @moonclip.Outside
      let mut decomposed = false
      for piece in pieces {
        if region_location([piece], point) != @moonclip.Outside {
          decomposed = true
          break
        }
      }
      if original != decomposed {
        abort(
          "decomposition mismatch at (\{x}, \{y}): original=\{original} decomposed=\{decomposed} pieces=\{pieces.length()}",
        )
      }
    }
  }
}

///|
test "complete NFP matches rectangle overlap and boundary contact" {
  let config = geometry_config(Some({ digits: Some(0), }))
  let moving = [rectangle(0L, 0L, 10L, 10L)]
  let stationary = [rectangle(0L, 0L, 10L, 10L)]
  let region = debug_region(moving, stationary, config)
  assert_eq(region.length(), 1)
  assert_eq(paths_bounds(region), (-10L, -10L, 10L, 10L))
  assert_region_matches_overlap(moving, stationary, region, config, -12L, 12L)
}

///|
fn raw_nfp_contains(
  moving : @moonclip.Paths64,
  stationary : @moonclip.Paths64,
  point : @moonclip.Point64,
  _config : GeometryConfig,
) -> Bool raise NestError {
  let moving_pieces = double_vertical_decompose_region(moving)
  let stationary_pieces = double_vertical_decompose_region(stationary)
  for moving_piece in moving_pieces {
    for stationary_piece in stationary_pieces {
      let sums : DoublePath = []
      for a in moving_piece {
        for b in stationary_piece {
          sums.push((b.0 - a.0, b.1 - a.1))
        }
      }
      let hull = double_convex_hull(sums).map(fn(vertex) {
        @moonclip.Point64::new(
          @double.round(vertex.0).to_int64(),
          @double.round(vertex.1).to_int64(),
        )
      })
      if region_location([hull], point) != @moonclip.Outside {
        return true
      }
    }
  }
  false
}

///|
test "complete NFP preserves concave L geometry" {
  let config = geometry_config(Some({ digits: Some(0), }))
  let moving : @moonclip.Paths64 = [
    [
      @moonclip.Point64::new(0L, 0L),
      @moonclip.Point64::new(20L, 0L),
      @moonclip.Point64::new(20L, 5L),
      @moonclip.Point64::new(5L, 5L),
      @moonclip.Point64::new(5L, 20L),
      @moonclip.Point64::new(0L, 20L),
    ],
  ]
  let stationary = [rectangle(0L, 0L, 10L, 10L)]
  let region = debug_region(moving, stationary, config)
  for y in -22L..<=22L {
    for x in -22L..<=22L {
      let point = @moonclip.Point64::new(x, y)
      let normalized = region_location(region, point) != @moonclip.Outside
      let raw = raw_nfp_contains(moving, stationary, point, config) catch {
        JsonError(message) => abort(message)
        PlacementFailed(message) => abort(message)
      }
      if normalized != raw {
        abort(
          "normalized NFP differs from convex pieces at (\{x}, \{y}): normalized=\{normalized} raw=\{raw}",
        )
      }
    }
  }
  assert_region_matches_overlap(moving, stationary, region, config, -22L, 22L)
}

///|
test "complete NFP keeps holes open for nested placement" {
  let config = geometry_config(Some({ digits: Some(0), }))
  let moving = [rectangle(0L, 0L, 2L, 2L)]
  let stationary : @moonclip.Paths64 = [
    rectangle(0L, 0L, 10L, 10L),
    reversed(rectangle(3L, 3L, 4L, 4L)),
  ]
  let region = debug_region(moving, stationary, config)
  assert_eq(
    region_location(region, @moonclip.Point64::new(4L, 4L)),
    @moonclip.Outside,
  )
  assert_eq(
    region_location(region, @moonclip.Point64::new(2L, 4L)),
    @moonclip.Inside,
  )
  assert_eq(
    region_location(region, @moonclip.Point64::new(3L, 3L)),
    @moonclip.OnBoundary,
  )
  assert_region_matches_overlap(moving, stationary, region, config, -2L, 12L)
}

///|
test "complete NFP handles multiple moving islands" {
  let config = geometry_config(Some({ digits: Some(0), }))
  let moving : @moonclip.Paths64 = [
    rectangle(0L, 0L, 3L, 3L),
    rectangle(10L, 0L, 3L, 3L),
  ]
  let stationary = [rectangle(0L, 0L, 5L, 5L)]
  let region = debug_region(moving, stationary, config)
  assert_region_matches_overlap(moving, stationary, region, config, -14L, 14L)
}

///|
test "complete NFP obeys moving and stationary exchange symmetry" {
  let config = geometry_config(Some({ digits: Some(0), }))
  let moving : @moonclip.Paths64 = [
    [
      @moonclip.Point64::new(0L, 0L),
      @moonclip.Point64::new(12L, 0L),
      @moonclip.Point64::new(12L, 4L),
      @moonclip.Point64::new(4L, 4L),
      @moonclip.Point64::new(4L, 12L),
      @moonclip.Point64::new(0L, 12L),
    ],
  ]
  let stationary : @moonclip.Paths64 = [
    rectangle(0L, 0L, 10L, 10L),
    reversed(rectangle(3L, 3L, 4L, 4L)),
  ]
  let forward = debug_region(moving, stationary, config)
  let backward = debug_region(stationary, moving, config)
  for y in -14L..<=14L {
    for x in -14L..<=14L {
      let point = @moonclip.Point64::new(x, y)
      let reflected = @moonclip.Point64::new(-x, -y)
      assert_eq(
        region_location(forward, point),
        region_location(backward, reflected),
      )
    }
  }
}

///|
test "convex union normalization removes overlapping internal seams" {
  let union = normalize_test_union([
    rectangle(0L, 0L, 10L, 10L),
    rectangle(5L, 0L, 10L, 10L),
  ])
  assert_eq(union.length(), 1)
  assert_eq(exact_area2(union[0]), 300L)
  assert_eq(
    region_location(union, @moonclip.Point64::new(2L, 2L)),
    @moonclip.Inside,
  )
  assert_eq(
    region_location(union, @moonclip.Point64::new(12L, 8L)),
    @moonclip.Inside,
  )
  assert_eq(
    region_location(union, @moonclip.Point64::new(16L, 8L)),
    @moonclip.Outside,
  )
}

///|
test "convex union normalization preserves holes and disconnected islands" {
  let frame = normalize_test_union([
    rectangle(0L, 0L, 10L, 2L),
    rectangle(0L, 8L, 10L, 2L),
    rectangle(0L, 2L, 2L, 6L),
    rectangle(8L, 2L, 2L, 6L),
  ])
  assert_eq(frame.length(), 2)
  assert_eq(material_area2(frame), 128L)
  assert_eq(
    frame.filter(fn(path) raise NestError { exact_area2(path) > 0L }).length(),
    1,
  )
  assert_eq(
    frame.filter(fn(path) raise NestError { exact_area2(path) < 0L }).length(),
    1,
  )
  assert_eq(
    region_location(frame, @moonclip.Point64::new(5L, 5L)),
    @moonclip.Outside,
  )
  assert_eq(
    region_location(frame, @moonclip.Point64::new(1L, 5L)),
    @moonclip.Inside,
  )
  let islands = normalize_test_union([
    rectangle(0L, 0L, 3L, 3L),
    rectangle(10L, 0L, 3L, 3L),
  ])
  assert_eq(islands.length(), 2)
  assert_eq(material_area2(islands), 36L)
}

///|
test "double convex hull keeps every Minkowski extreme point" {
  let moving : DoublePath = [(0.0, 0.0), (10.0, 3.0), (-3.0, 10.0)]
  let stationary : DoublePath = [
    (0.0, 0.0),
    (10.0, 0.0),
    (10.0, 10.0),
    (0.0, 10.0),
  ]
  let sums : DoublePath = []
  for a in moving {
    for b in stationary {
      sums.push((b.0 - a.0, b.1 - a.1))
    }
  }
  let hull = double_convex_hull(sums)
  assert_eq(hull, [
    (-10.0, -3.0),
    (3.0, -10.0),
    (13.0, -10.0),
    (13.0, 0.0),
    (10.0, 10.0),
    (0.0, 10.0),
    (-10.0, 7.0),
  ])
}

///|
test "exact union topology preserves sub-grid holes" {
  let normalized = normalize_double_convex_union_data([
    [(-1.0, -1.0), (1.0, -1.0), (1.0, -0.25), (-1.0, -0.25)],
    [(-1.0, 0.25), (1.0, 0.25), (1.0, 1.0), (-1.0, 1.0)],
    [(-1.0, -0.25), (-0.25, -0.25), (-0.25, 0.25), (-1.0, 0.25)],
    [(0.25, -0.25), (1.0, -0.25), (1.0, 0.25), (0.25, 0.25)],
  ])
  assert_eq(normalized.exact_contours.length(), 2)
  assert_eq(normalized.contours.length(), 1)
  let region : NoFitRegion = {
    moving: 0,
    stationary: 1,
    moving_degrees: 0,
    stationary_degrees: 0,
    moving_mirrored: false,
    stationary_mirrored: false,
    contours: normalized.contours,
    exact_contours: normalized.exact_contours,
    precision: { digits: Some(3), },
  }
  assert_eq(region.contains(@moonclip.Point64::new(0L, 0L)), false)
  let region_json = region.to_json()
  assert_true(region_json.stringify().contains("-0.001"))
  match region_json {
    Object(fields) =>
      match fields.get("exact_contours").unwrap() {
        Array(rings) => assert_eq(rings.length(), 2)
        _ => fail("exact_contours missing from no-fit JSON")
      }
    _ => fail("no-fit JSON must be an object")
  }
  let mut winding = 0
  for contour in normalized.exact_contours {
    winding += double_path_winding((0.5, 0.0), contour)
  }
  assert_eq(winding != 0, true)
}

///|
test "double area and union normalization are translation invariant" {
  let unit : DoublePath = [(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0)]
  let far : DoublePath = [
    (999999999.0, 999999999.0),
    (1000000000.0, 999999999.0),
    (1000000000.0, 1000000000.0),
    (999999999.0, 1000000000.0),
  ]
  assert_eq(double_area2(unit), 2.0)
  assert_eq(double_area2(far), 2.0)
  let normalized = normalize_double_convex_union_data([far])
  assert_eq(normalized.contours.length(), 1)
  assert_eq(exact_area2(normalized.contours[0]), 2L)
  assert_eq(normalized.exact_contours.length(), 1)
}

///|
test "candidate budget check tracks threshold and zero-disabled budget" {
  let config = geometry_config(Some({ digits: Some(3), }))
  let base = test_engine(config, [0])
  let disabled : Engine = {
    ..base,
    budget: { ..base.budget, max_candidates: 0, },
  }
  assert_true(!disabled.candidate_budget_exhausted())
  assert_true(!disabled.stats.budget_exhausted)
  let limited : Engine = {
    ..base,
    budget: { ..base.budget, max_candidates: 10, },
  }
  assert_true(!limited.candidate_budget_exhausted())
  limited.stats.candidates = 9
  assert_true(!limited.candidate_budget_exhausted())
  limited.stats.candidates = 10
  assert_true(limited.candidate_budget_exhausted())
  assert_true(limited.stats.budget_exhausted)
}

///|
test "time budget marks exhaustion only once elapsed deadline is reached" {
  let config = geometry_config(Some({ digits: Some(3), }))
  let base = test_engine(config, [0])
  let disabled : Engine = {
    ..base,
    budget: { ..base.budget, max_milliseconds: 0L, },
  }
  assert_true(!disabled.time_exhausted())
  let limited : Engine = {
    ..base,
    budget: { ..base.budget, max_milliseconds: 10L, },
  }
  assert_true(!limited.time_exhausted())
  while @bench.monotonic_clock_end(limited.stats.started_at) < 12_000.0 {

  }
  assert_true(limited.time_exhausted())
  assert_true(limited.stats.budget_exhausted)
}
