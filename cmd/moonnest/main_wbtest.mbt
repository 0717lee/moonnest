///|
test "cli parses nest defaults and output options" {
  let options = parse_options([
    "moonnest", "nest", "input.json", "--format", "csv", "--pretty", "--stats",
  ])
  assert_eq(options.command, "nest")
  assert_eq(options.input, "input.json")
  assert_eq(options.output, "layout.csv")
  assert_eq(options.format, "csv")
  assert_eq(options.pretty, true)
  assert_eq(options.show_stats, true)
}

///|
test "cli parses complete nfp mode" {
  let options = parse_options([
    "moonnest", "nfp", "-", "--all-regions", "--output", "-",
  ])
  assert_eq(options.command, "nfp")
  assert_eq(options.input, "-")
  assert_eq(options.output, "-")
  assert_eq(options.all_regions, true)
}

///|
test "cli parses nfp worker and chunk options" {
  let options = parse_options([
    "moonnest", "nfp-chunk", "input.json", "--chunk-start", "4", "--chunk-end", "9",
    "--workers", "3",
  ])
  assert_eq(options.command, "nfp-chunk")
  assert_eq(options.chunk_start, 4)
  assert_eq(options.chunk_end, 9)
  assert_eq(options.workers, 3)
}

///|
test "nfp tasks follow serial moving orientation order" {
  let value : Json = {
    "sheet": {
      "contour": [
        { "x": 0, "y": 0 },
        { "x": 100, "y": 0 },
        { "x": 100, "y": 100 },
        { "x": 0, "y": 100 },
      ],
      "holes": [],
    },
    "parts": [
      {
        "id": "a",
        "quantity": 1,
        "contours": [
          [{ "x": 0, "y": 0 }, { "x": 10, "y": 0 }, { "x": 0, "y": 6 }],
        ],
        "holes": [],
      },
      {
        "id": "b",
        "quantity": 1,
        "contours": [
          [{ "x": 0, "y": 0 }, { "x": 8, "y": 0 }, { "x": 0, "y": 5 }],
        ],
        "holes": [],
      },
    ],
    "gap": 0,
    "margin": 0,
    "rotations": { "step_degrees": 90 },
  }
  let problem = @nest.Problem::from_json(value, precision={ digits: Some(0), })
  let tasks = nfp_tasks(problem)
  assert_eq(tasks.length(), 32)
  assert_eq(tasks[0], (0, 1, 0, 0, false, false))
  assert_eq(tasks[1], (0, 1, 0, 90, false, false))
  assert_eq(tasks[4], (0, 1, 90, 0, false, false))
}

///|
test "cli serializes contours with selected precision" {
  let contour : @moonclip.Path64 = [
    @moonclip.Point64::new(1_234L, 5_678L),
    @moonclip.Point64::new(2_000L, 5_678L),
    @moonclip.Point64::new(2_000L, 6_000L),
  ]
  let json = contour_json(contour, 3)
  assert_eq(
    json.stringify(),
    "[{\"x\":1.234,\"y\":5.678},{\"x\":2,\"y\":5.678},{\"x\":2,\"y\":6}]",
  )
}

///|
fn nfp_test_problem(part_count : Int32) -> @nest.Problem raise @nest.NestError {
  let all_parts : Array[Json] = [
    {
      "id": "a",
      "quantity": 1,
      "contours": [
        [{ "x": 0, "y": 0 }, { "x": 10, "y": 0 }, { "x": 0, "y": 6 }],
      ],
      "holes": [],
    },
    {
      "id": "b",
      "quantity": 1,
      "contours": [[{ "x": 0, "y": 0 }, { "x": 8, "y": 0 }, { "x": 0, "y": 5 }]],
      "holes": [],
    },
    {
      "id": "c",
      "quantity": 1,
      "contours": [[{ "x": 0, "y": 0 }, { "x": 6, "y": 0 }, { "x": 6, "y": 6 }]],
      "holes": [],
    },
  ]
  let parts : Array[Json] = []
  for index in 0..<part_count {
    parts.push(all_parts[index])
  }
  @nest.Problem::from_json({
    "sheet": {
      "contour": [
        { "x": 0, "y": 0 },
        { "x": 100, "y": 0 },
        { "x": 100, "y": 100 },
        { "x": 0, "y": 100 },
      ],
      "holes": [],
    },
    "parts": parts,
    "gap": 0,
    "margin": 0,
    "rotations": { "step_degrees": 90 },
  })
}

///|
fn nfp_chunk_options(start : Int32, end : Int32) -> CliOptions {
  parse_options([
    "moonnest",
    "nfp-chunk",
    "-",
    "--chunk-start",
    start.to_string(),
    "--chunk-end",
    end.to_string(),
  ])
}

///|
test "nfp chunks partition all tasks without gaps or duplicates" {
  let problem = nfp_test_problem(3)
  let total = nfp_tasks(problem).length()
  assert_true(total > 4)
  let mid = total / 2
  let first = nfp_chunk(nfp_chunk_options(0, mid), problem)
  let second = nfp_chunk(nfp_chunk_options(mid, total + 10), problem)
  let whole = nfp_chunk(nfp_chunk_options(0, total), problem)
  assert_true(!first.is_empty() && !second.is_empty())
  assert_eq(first + "," + second, whole)
  assert_eq(nfp_chunk(nfp_chunk_options(mid, mid), problem), "")
  assert_eq(nfp_chunk(nfp_chunk_options(total + 1, total + 5), problem), "")
}

///|
async test "nfp_parallel returns empty JSON array when no pair tasks exist" {
  let problem = nfp_test_problem(1)
  assert_true(nfp_tasks(problem).is_empty())
  let options = parse_options([
    "moonnest", "nfp", "-", "--all-regions", "--workers", "4",
  ])
  assert_eq(nfp_parallel(options, problem), "[]")
}
