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
