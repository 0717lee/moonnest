///|
async fn main {
  let args = @env.args()
  if args.length() > 1 && args[1] == "version" {
    println("moonnest 0.3.2")
    return
  }
  try {
    let options = parse_options(args)
    run(options)
  } catch {
    @nest.JsonError(message) => fail_with_code(message, 1)
    @nest.PlacementFailed(message) => fail_with_code(message, 2)
    error => fail_with_code(error.to_string(), 3)
  }
}

///|
fn usage() -> Unit {
  println(
    "moonnest version\n" +
    "moonnest validate INPUT [--precision 0..6] [--pretty]\n" +
    "moonnest inspect INPUT [--precision 0..6] [--pretty]\n" +
    "moonnest nest INPUT [-o OUTPUT] [--format json|svg|csv|text] [--svg FILE] [--debug-svg FILE] [--config FILE] [--explain] [--stats] [--pretty]\n" +
    "moonnest nfp INPUT [-o OUTPUT] [--all-regions] [--workers N] [--pretty]\n" +
    "moonnest verify INPUT [-o OUTPUT] [--timeout-ms N] [--pretty]\n" +
    "moonnest cut INPUT [-o OUTPUT] [--svg FILE] [--timeout-ms N] [--pretty]\n" +
    "moonnest schedule INPUT [-o OUTPUT] [--format json|csv] [--pretty]\n" +
    "moonnest benchmark DIR [-o OUTPUT] [--workers N] [--repeat N] [--check] [--max-ms N] [--max-memory-mb N] [--min-utilization-pct N] [--max-unplaced N] [--pretty]",
  )
}

///|
fn fail_with_code(message : String, code : Int32) -> Unit {
  eprintln(message)
  @env.exit(code)
}

///|
fn fail_with(message : String) -> Unit {
  fail_with_code(message, 1)
}

///|
priv struct CliOptions {
  command : String
  input : String
  output : String
  format : String
  svg : String?
  debug_svg : String?
  config : String?
  precision : Int32
  pretty : Bool
  show_stats : Bool
  explain : Bool
  all_regions : Bool
  workers : Int32
  repeat : Int32
  check : Bool
  max_ms : Int64
  max_memory_mb : Int64
  min_utilization_pct : Int32
  max_unplaced : Int32
  timeout_ms : Int64
  moving : Int32
  stationary : Int32
  moving_degrees : Int32
  stationary_degrees : Int32
  moving_mirrored : Bool
  stationary_mirrored : Bool
  chunk_start : Int32
  chunk_end : Int32
}

///|
fn default_output(command : String, format : String) -> String {
  let extension = match format {
    "svg" => "svg"
    "csv" => "csv"
    "text" => "txt"
    _ => "json"
  }
  let stem = match command {
    "validate" => "diagnostics"
    "inspect" => "inspect"
    "nfp" => "nfp"
    "benchmark" => "benchmark"
    _ => "layout"
  }
  "\{stem}.\{extension}"
}

///|
fn parse_options(args : Array[String]) -> CliOptions {
  if args.length() < 2 {
    usage()
    @env.exit(2)
  }
  let command = args[1]
  if command != "validate" &&
    command != "inspect" &&
    command != "nest" &&
    command != "nfp" &&
    command != "nfp-one" &&
    command != "nfp-chunk" &&
    command != "benchmark" &&
    command != "benchmark-one" &&
    command != "verify" &&
    command != "cut" &&
    command != "schedule" {
    usage()
    @env.exit(2)
  }
  if args.length() < 3 {
    fail_with("missing input path")
  }
  let mut output = default_output(command, "json")
  let mut format = "json"
  let mut svg : String? = None
  let mut debug_svg : String? = None
  let mut config : String? = None
  let mut precision = 3
  let mut pretty = false
  let mut show_stats = false
  let mut explain = false
  let mut all_regions = false
  let mut workers = 1
  let mut repeat = 1
  let mut check = false
  let mut max_ms = 0L
  let mut max_memory_mb = 0L
  let mut min_utilization_pct = 0
  let mut max_unplaced = -1
  let mut timeout_ms = 0L
  let mut moving = 0
  let mut stationary = 0
  let mut moving_degrees = 0
  let mut stationary_degrees = 0
  let mut moving_mirrored = false
  let mut stationary_mirrored = false
  let mut chunk_start = 0
  let mut chunk_end = 0
  let mut i = 3
  while i < args.length() {
    match args[i] {
      "-o" | "--output" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for \{args[i - 1]}")
        }
        output = args[i]
      }
      "--format" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --format")
        }
        format = args[i]
        if output == default_output(command, "json") {
          output = default_output(command, format)
        }
      }
      "--svg" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --svg")
        }
        svg = Some(args[i])
      }
      "--debug-svg" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --debug-svg")
        }
        debug_svg = Some(args[i])
      }
      "--config" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --config")
        }
        config = Some(args[i])
      }
      "--precision" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --precision")
        }
        precision = @string.parse_int(args[i]) catch {
          _ => {
            fail_with("--precision requires an integer from 0 to 6")
            0
          }
        }
        if precision < 0 || precision > 6 {
          fail_with("--precision requires an integer from 0 to 6")
        }
      }
      "--pretty" => pretty = true
      "--stats" => show_stats = true
      "--explain" => explain = true
      "--all-regions" => all_regions = true
      "--workers" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --workers")
        }
        workers = @string.parse_int(args[i]) catch {
          _ => {
            fail_with("--workers requires an integer of at least one")
            0
          }
        }
        if workers < 1 {
          fail_with("--workers requires an integer of at least one")
        }
      }
      "--repeat" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --repeat")
        }
        repeat = @string.parse_int(args[i]) catch {
          _ => {
            fail_with("--repeat requires an integer of at least one")
            0
          }
        }
        if repeat < 1 {
          fail_with("--repeat requires an integer of at least one")
        }
      }
      "--check" => check = true
      "--max-ms" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --max-ms")
        }
        max_ms = (@string.parse_int(args[i]) catch {
          _ => {
            fail_with("--max-ms requires a nonnegative integer")
            0
          }
        }).to_int64()
        if max_ms < 0L {
          fail_with("--max-ms requires a nonnegative integer")
        }
      }
      "--max-memory-mb" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --max-memory-mb")
        }
        max_memory_mb = (@string.parse_int(args[i]) catch {
          _ => {
            fail_with("--max-memory-mb requires a nonnegative integer")
            0
          }
        }).to_int64()
        if max_memory_mb < 0L {
          fail_with("--max-memory-mb requires a nonnegative integer")
        }
      }
      "--min-utilization-pct" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --min-utilization-pct")
        }
        min_utilization_pct = @string.parse_int(args[i]) catch {
          _ => {
            fail_with("--min-utilization-pct requires an integer from 0 to 100")
            0
          }
        }
        if min_utilization_pct < 0 || min_utilization_pct > 100 {
          fail_with("--min-utilization-pct requires an integer from 0 to 100")
        }
      }
      "--max-unplaced" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --max-unplaced")
        }
        max_unplaced = @string.parse_int(args[i]) catch {
          _ => {
            fail_with("--max-unplaced requires a nonnegative integer")
            0
          }
        }
        if max_unplaced < 0 {
          fail_with("--max-unplaced requires a nonnegative integer")
        }
      }
      "--timeout-ms" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --timeout-ms")
        }
        timeout_ms = (@string.parse_int(args[i]) catch {
          _ => {
            fail_with("--timeout-ms requires a nonnegative integer")
            0
          }
        }).to_int64()
        if timeout_ms < 0L {
          fail_with("--timeout-ms requires a nonnegative integer")
        }
      }
      "--moving" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --moving")
        }
        moving = @string.parse_int(args[i]) catch {
          _ => {
            fail_with("--moving requires an integer")
            0
          }
        }
      }
      "--stationary" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --stationary")
        }
        stationary = @string.parse_int(args[i]) catch {
          _ => {
            fail_with("--stationary requires an integer")
            0
          }
        }
      }
      "--moving-degrees" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --moving-degrees")
        }
        moving_degrees = @string.parse_int(args[i]) catch {
          _ => {
            fail_with("--moving-degrees requires an integer")
            0
          }
        }
      }
      "--stationary-degrees" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --stationary-degrees")
        }
        stationary_degrees = @string.parse_int(args[i]) catch {
          _ => {
            fail_with("--stationary-degrees requires an integer")
            0
          }
        }
      }
      "--moving-mirrored" => moving_mirrored = true
      "--stationary-mirrored" => stationary_mirrored = true
      "--chunk-start" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --chunk-start")
        }
        chunk_start = @string.parse_int(args[i]) catch {
          _ => {
            fail_with("--chunk-start requires a nonnegative integer")
            0
          }
        }
        if chunk_start < 0 {
          fail_with("--chunk-start requires a nonnegative integer")
        }
      }
      "--chunk-end" => {
        i += 1
        if i >= args.length() {
          fail_with("missing value for --chunk-end")
        }
        chunk_end = @string.parse_int(args[i]) catch {
          _ => {
            fail_with("--chunk-end requires a nonnegative integer")
            0
          }
        }
        if chunk_end < chunk_start {
          fail_with("--chunk-end must not be less than --chunk-start")
        }
      }
      "-h" | "--help" => {
        usage()
        @env.exit(0)
      }
      option => fail_with("unknown option: \{option}")
    }
    i += 1
  }
  if format != "json" && format != "svg" && format != "csv" && format != "text" {
    fail_with("--format must be json, svg, csv, or text")
  }
  if command != "nest" && command != "cut" && svg is Some(_) {
    fail_with("--svg is only valid with nest or cut")
  }
  if command != "nest" && debug_svg is Some(_) {
    fail_with("--debug-svg is only valid with nest")
  }
  if command != "nfp" && all_regions {
    fail_with("--all-regions is only valid with nfp")
  }
  {
    command,
    input: args[2],
    output,
    format,
    svg,
    debug_svg,
    config,
    precision,
    pretty,
    show_stats,
    explain,
    all_regions,
    workers,
    repeat,
    check,
    max_ms,
    max_memory_mb,
    min_utilization_pct,
    max_unplaced,
    timeout_ms,
    moving,
    stationary,
    moving_degrees,
    stationary_degrees,
    moving_mirrored,
    stationary_mirrored,
    chunk_start,
    chunk_end,
  }
}

///|
async fn read_input(path : String) -> String {
  if path == "-" {
    @utf8.decode(stdin.read_all())
  } else {
    @fs.read_file_to_string(path)
  }
}

///|
fn write_output(path : String, content : String) -> Unit raise {
  if path == "-" {
    println(content)
  } else {
    @fs.write_string_to_file(path, content)
  }
}

///|
fn json_text(value : Json, pretty : Bool) -> String {
  value.stringify(indent=if pretty { 2 } else { 0 })
}

///|
fn merge_config(value : Json, config : Json) -> Json raise {
  match (value, config) {
    (Object(fields), Object(overrides)) => {
      let merged : Map[String, Json] = Map([])
      for (key, field) in fields {
        merged[key] = field
      }
      for (key, field) in overrides {
        merged[key] = field
      }
      Json(merged)
    }
    _ => raise @nest.JsonError("input and config must be JSON objects")
  }
}

///|
async fn load_problem(
  path : String,
  config_path : String?,
  precision : Int32,
) -> @nest.Problem {
  let source = read_input(path)
  let value = @json.parse(source, preserve_number_repr=true)
  let value = match config_path {
    Some(path) => {
      let config_source = @fs.read_file_to_string(path)
      merge_config(value, @json.parse(config_source, preserve_number_repr=true))
    }
    None => value
  }
  @nest.Problem::from_json(value, precision={ digits: Some(precision), })
}

///|
fn apply_timeout(problem : @nest.Problem, timeout_ms : Int64) -> @nest.Problem {
  if timeout_ms <= 0L {
    return problem
  }
  { ..problem, budget: { ..problem.budget, max_milliseconds: timeout_ms, }, }
}

///|
fn diagnostic_json(diagnostic : @nest.GeometryDiagnostic) -> Json {
  {
    "subject": Json(diagnostic.subject),
    "ring": Json(diagnostic.ring),
    "contour_index": Json(diagnostic.contour_index),
    "issue": Json(
      match diagnostic.issue {
        @nest.GeometryIssue::CoordinateRange => "coordinate_range"
        @nest.GeometryIssue::DuplicatePoint => "duplicate_point"
        @nest.GeometryIssue::ZeroArea => "zero_area"
        @nest.GeometryIssue::SelfIntersection => "self_intersection"
        @nest.GeometryIssue::HoleOutside => "hole_outside"
        @nest.GeometryIssue::HoleIntersection => "hole_intersection"
        @nest.GeometryIssue::IslandOverlap => "island_overlap"
        @nest.GeometryIssue::QuantizedCollapse => "quantized_collapse"
      },
    ),
    "message": Json(diagnostic.message),
  }
}

///|
fn instance_csv(layout : @nest.Layout) -> String {
  let text = StringBuilder()
  text.write_string(
    "instance_id,sheet,part,part_instance_index,rotation_degrees,mirrored,translation_x,translation_y,origin\n",
  )
  for instance in layout.instances {
    let origin = match instance.origin {
      @nest.PlacementOrigin::Fixed => "fixed"
      @nest.PlacementOrigin::Searched => "searched"
    }
    text.write_string(
      "\{instance.instance_id},\{instance.sheet},\{instance.part},\{instance.part_instance_index},\{instance.rotation_degrees},\{instance.mirrored},\{instance.translation_x},\{instance.translation_y},\{origin}\n",
    )
  }
  text.to_string()
}

///|
fn layout_text(layout : @nest.Layout) -> String {
  let text = StringBuilder()
  text.write_string("width=\{layout.width} height=\{layout.height}\n")
  text.write_string(
    "instances=\{layout.instances.length()} unplaced=\{layout.unplaced.length()}\n",
  )
  text.write_string(
    "area2=\{layout.area2} quality_cost=\{layout.quality_cost}\n",
  )
  text.write_string("winning_strategy=\{layout.winning_strategy}\n")
  for sheet in layout.sheets {
    text.write_string(
      "sheet=\{sheet.sheet} id=\{sheet.sheet_id} used=\{sheet.used_area2} material=\{sheet.material_area2} utilization=\{sheet.utilization}\n",
    )
  }
  for item in layout.unplaced_details {
    let reason = match item.reason {
      @nest.UnplacedReason::TooLarge => "too_large"
      @nest.UnplacedReason::NoAllowedRotation => "no_allowed_rotation"
      @nest.UnplacedReason::NoAllowedSheet => "no_allowed_sheet"
      @nest.UnplacedReason::FixedConflict => "fixed_conflict"
      @nest.UnplacedReason::BudgetExhausted => "budget_exhausted"
      @nest.UnplacedReason::InvalidGeometry => "invalid_geometry"
      @nest.UnplacedReason::Occupied => "occupied"
    }
    text.write_string(
      "unplaced part=\{item.part} instance=\{item.part_instance_index} reason=\{reason}\n",
    )
  }
  text.to_string()
}

///|
fn coordinate_json(value : Int64, precision : Int32) -> Json {
  let scale = [1L, 10L, 100L, 1000L, 10000L, 100000L, 1000000L][precision]
  Json::number(value.to_double() / scale.to_double())
}

///|
fn contour_json(contour : @moonclip.Path64, precision : Int32) -> Json {
  Json(
    contour.map(fn(point) {
      {
        "x": coordinate_json(point.x, precision),
        "y": coordinate_json(point.y, precision),
      }
    }),
  )
}

///|
async fn run(options : CliOptions) -> Unit {
  match options.command {
    "benchmark" => benchmark(options)
    "benchmark-one" => benchmark_one(options)
    "validate" => {
      let problem = load_problem(
        options.input,
        options.config,
        options.precision,
      )
      let diagnostics = @nest.diagnose_geometry(problem)
      write_output(
        options.output,
        json_text(Json(diagnostics.map(diagnostic_json)), options.pretty),
      )
      if !diagnostics.is_empty() {
        @env.exit(1)
      }
    }
    "inspect" => {
      let problem = load_problem(
        options.input,
        options.config,
        options.precision,
      )
      write_output(
        options.output,
        json_text(@nest.inspect_problem(problem), options.pretty),
      )
    }
    "nest" => {
      let problem = apply_timeout(
        load_problem(options.input, options.config, options.precision),
        options.timeout_ms,
      )
      let stats : Array[@nest.Stats] = []
      let result = @nest.nest_with_transforms_async(problem, stats~)
      let layout = result.layout
      let content = match options.format {
        "svg" => layout.to_svg(precision={ digits: Some(options.precision), })
        "csv" => instance_csv(layout)
        "text" => layout_text(layout)
        _ =>
          json_text(
            layout.to_json(precision={ digits: Some(options.precision), }),
            options.pretty,
          )
      }
      write_output(options.output, content)
      if options.svg is Some(path) {
        @fs.write_string_to_file(
          path,
          layout.to_svg(precision={ digits: Some(options.precision), }),
        )
      }
      if options.debug_svg is Some(path) {
        @fs.write_string_to_file(
          path,
          result.to_debug_svg(precision={ digits: Some(options.precision), }),
        )
      }
      if options.explain {
        eprintln(layout_text(layout))
      }
      if options.show_stats {
        eprintln(
          "placed=\{stats[0].placements} iterations=\{stats[0].iterations} candidates=\{stats[0].candidates} rejected=\{stats[0].rejected} nfps=\{stats[0].nfps} nodes=\{stats[0].nodes} backtracks=\{stats[0].backtracks} cache_hits=\{stats[0].cache_hits} elapsed_ms=\{stats[0].elapsed_ms}",
        )
      }
    }
    "verify" => {
      let problem = apply_timeout(
        load_problem(options.input, options.config, options.precision),
        options.timeout_ms,
      )
      let result = @nest.nest_with_transforms_async(problem)
      let report = @nest.validate_layout(problem, result)
      write_output(options.output, json_text(report.to_json(), options.pretty))
      if report.has_errors() {
        @env.exit(1)
      }
    }
    "cut" => {
      let problem = apply_timeout(
        load_problem(options.input, options.config, options.precision),
        options.timeout_ms,
      )
      let result = @nest.nest_with_transforms_async(problem)
      let plan = @nest.plan_cutting(problem, result)
      let content = if options.format == "svg" {
        plan.to_svg(precision={ digits: Some(options.precision), })
      } else {
        json_text(
          plan.to_json(precision={ digits: Some(options.precision), }),
          options.pretty,
        )
      }
      write_output(options.output, content)
      if options.svg is Some(path) {
        @fs.write_string_to_file(
          path,
          plan.to_svg(precision={ digits: Some(options.precision), }),
        )
      }
    }
    "nfp-chunk" => {
      let problem = load_problem(
        options.input,
        options.config,
        options.precision,
      )
      let output = nfp_chunk(options, problem)
      write_output(options.output, output)
    }
    "nfp-one" => {
      let problem = load_problem(
        options.input,
        options.config,
        options.precision,
      )
      let region = @nest.no_fit_region_for(
        problem,
        options.moving,
        options.stationary,
        options.moving_degrees,
        options.stationary_degrees,
        moving_mirrored=options.moving_mirrored,
        stationary_mirrored=options.stationary_mirrored,
      )
      let output = match region {
        Some(region) =>
          region.to_json(precision={ digits: Some(options.precision), })
        None => Json::null()
      }
      write_output(options.output, json_text(output, options.pretty))
    }
    "schedule" => {
      let problem = load_problem(
        options.input,
        options.config,
        options.precision,
      )
      let production = match problem.production {
        Some(config) => config
        None =>
          raise @nest.PlacementFailed(
            "input does not define a production schedule",
          )
      }
      let plan = @nest.schedule_production(production)
      let content = if options.format == "csv" {
        plan.to_csv()
      } else {
        json_text(plan.to_json(), options.pretty)
      }
      write_output(options.output, content)
    }
    _ => {
      let problem = load_problem(
        options.input,
        options.config,
        options.precision,
      )
      let content = if options.all_regions {
        if options.workers > 1 {
          nfp_parallel(options, problem)
        } else {
          json_text(
            Json(
              @nest.no_fit_regions(problem).map(fn(
                region,
              ) raise @nest.NestError {
                region.to_json(precision={ digits: Some(options.precision), })
              }),
            ),
            options.pretty,
          )
        }
      } else {
        json_text(
          Json(
            @nest.no_fit_polygons(problem).map(fn(polygon) {
              {
                "moving": Json(polygon.moving),
                "stationary": Json(polygon.stationary),
                "moving_degrees": Json(polygon.moving_degrees),
                "stationary_degrees": Json(polygon.stationary_degrees),
                "moving_mirrored": Json(polygon.moving_mirrored),
                "stationary_mirrored": Json(polygon.stationary_mirrored),
                "contour": contour_json(polygon.contour, options.precision),
              }
            }),
          ),
          options.pretty,
        )
      }
      write_output(options.output, content)
    }
  }
}

///|
async fn benchmark_one(options : CliOptions) -> Unit {
  let problem = load_problem(options.input, options.config, options.precision)
  let start = @bench.monotonic_clock_start()
  let stats : Array[@nest.Stats] = []
  let result = @nest.nest_with_transforms_async(problem, stats~)
  let layout = result.layout
  let elapsed = @bench.monotonic_clock_end(start) / 1000.0
  let peak_memory = peak_working_set()
  write_output(
    options.output,
    json_text(
      {
        "input": Json(options.input),
        "elapsed_ms": Json(elapsed),
        "peak_memory_bytes": Json(peak_memory),
        "instances": Json(layout.instances.length()),
        "unplaced": Json(layout.unplaced.length()),
        "area2": Json(layout.area2),
        "candidates": Json(stats[0].candidates),
        "nfps": Json(stats[0].nfps),
        "utilization": Json(
          if layout.sheets.is_empty() {
            0.0
          } else {
            layout.sheets[0].utilization
          },
        ),
      },
      options.pretty,
    ),
  )
}

///|
fn benchmark_field(row : Json, name : String) -> Json {
  match row {
    Object(fields) => fields.get(name).unwrap()
    _ => {
      fail_with("benchmark row must be an object")
      Json::null()
    }
  }
}

///|
fn benchmark_double(row : Json, name : String) -> Double {
  guard benchmark_field(row, name) is Number(value, ..) else {
    fail_with("benchmark field \{name} must be numeric")
    0.0
  }
  value
}

///|
fn benchmark_int(row : Json, name : String) -> Int64 {
  match benchmark_field(row, name) {
    Number(value, ..) => value.to_int64()
    String(text) =>
      (@string.parse_int(text) catch {
        _ => {
          fail_with("benchmark field \{name} must be numeric")
          0
        }
      }).to_int64()
    _ => {
      fail_with("benchmark field \{name} must be numeric")
      0L
    }
  }
}

///|
fn benchmark_summary(runs : Array[Json], repeat : Int32) -> Json {
  let first = runs[0]
  let stable_fields = [
    "input", "instances", "unplaced", "area2", "candidates", "nfps", "utilization",
  ]
  let mut stable = true
  let times : Array[Double] = []
  let mut peak_memory = 0L
  for run in runs {
    for name in stable_fields {
      if benchmark_field(run, name).stringify() !=
        benchmark_field(first, name).stringify() {
        stable = false
      }
    }
    times.push(benchmark_double(run, "elapsed_ms"))
    let memory = benchmark_int(run, "peak_memory_bytes")
    if memory > peak_memory {
      peak_memory = memory
    }
  }
  times.sort()
  let p50 = times[repeat / 2]
  let p95_index = (repeat * 95 + 99) / 100 - 1
  let p95 = times[p95_index]
  let mut total = 0.0
  for time in times {
    total += time
  }
  {
    "input": benchmark_field(first, "input"),
    "repeat": Json(repeat),
    "stable": Json(stable),
    "elapsed_ms": Json(total / repeat.to_double()),
    "elapsed_p50_ms": Json(p50),
    "elapsed_p95_ms": Json(p95),
    "elapsed_min_ms": Json(times[0]),
    "elapsed_max_ms": Json(times[times.length() - 1]),
    "peak_memory_bytes": Json(peak_memory),
    "instances": benchmark_field(first, "instances"),
    "unplaced": benchmark_field(first, "unplaced"),
    "area2": benchmark_field(first, "area2"),
    "candidates": benchmark_field(first, "candidates"),
    "nfps": benchmark_field(first, "nfps"),
    "utilization": benchmark_field(first, "utilization"),
  }
}

///|
async fn benchmark_once(
  options : CliOptions,
  names : Array[String],
) -> Array[Json] {
  let results : Array[Result[Json, String]?] = Array::make(names.length(), None)
  let mut offset = 0
  while offset < names.length() {
    let finish = if offset + options.workers < names.length() {
      offset + options.workers
    } else {
      names.length()
    }
    try
      @async.with_task_group() <| group => {
        for i in offset..<finish {
          group.spawn_bg() <| () => {
            let path = "\{options.input}/\{names[i]}"
            let child_args = [
              "benchmark-one",
              path,
              "--precision",
              options.precision.to_string(),
              "--output",
              "-",
            ]
            let child_args = match options.config {
              Some(config) => child_args.add(["--config", config])
              None => child_args
            }
            let child = @process.Cmd::Cmd(@env.args()[0], child_args).run(
              stdout=Collect,
              stderr=Collect,
            )
            if child.exit_code != 0 {
              results[i] = Some(Err(child.stderr_text()))
            } else {
              results[i] = Some(
                Ok(@json.parse(child.stdout_text(), preserve_number_repr=true)) catch {
                  error => Err(error.to_string())
                },
              )
            }
          }
        }
      }
    catch {
      error => fail_with(error.to_string())
    }
    offset = finish
  }
  let output : Array[Json] = []
  for result in results {
    match result {
      Some(Ok(value)) => output.push(value)
      Some(Err(message)) => fail_with(message)
      None => fail_with("benchmark worker did not return a result")
    }
  }
  output
}

///|
async fn benchmark(options : CliOptions) -> Unit {
  let names : Array[String] = []
  for name in @fs.read_dir(options.input) {
    if name.has_suffix(".json") {
      names.push(name)
    }
  }
  names.sort()
  let runs : Array[Array[Json]] = []
  for _ in 0..<options.repeat {
    runs.push(benchmark_once(options, names))
  }
  let output = names.mapi(fn(index, _) {
    benchmark_summary(runs.map(fn(run) { run[index] }), options.repeat)
  })
  write_output(options.output, json_text(Json(output), options.pretty))
  if options.check {
    for row in output {
      let input = benchmark_field(row, "input").stringify()
      if options.max_ms > 0L &&
        benchmark_int(row, "elapsed_p95_ms") > options.max_ms {
        fail_with("benchmark p95 latency gate failed for \{input}")
      }
      if options.max_memory_mb > 0L &&
        benchmark_int(row, "peak_memory_bytes") >
        options.max_memory_mb * 1024L * 1024L {
        fail_with("benchmark memory gate failed for \{input}")
      }
      if options.min_utilization_pct > 0 &&
        benchmark_double(row, "utilization") * 100.0 <
        options.min_utilization_pct.to_double() {
        fail_with("benchmark utilization gate failed for \{input}")
      }
      if options.max_unplaced >= 0 &&
        benchmark_int(row, "unplaced") > options.max_unplaced.to_int64() {
        fail_with("benchmark unplaced gate failed for \{input}")
      }
    }
  }
}
