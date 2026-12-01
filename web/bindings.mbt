///|
fn parse_input(input : String) -> Json raise @nest.NestError {
  @json.parse(input, preserve_number_repr=true) catch {
    error => raise @nest.JsonError(error.to_string())
  }
}

///|
/// Nests a JSON document and returns the public layout JSON.
pub fn nest_json(input : String) -> String raise @nest.NestError {
  let value = parse_input(input)
  let problem = @nest.Problem::from_json(value)
  @nest.nest(problem).to_json().stringify()
}

///|
/// Returns complete no-fit regions for a JSON document.
pub fn nfp_regions_json(input : String) -> String raise @nest.NestError {
  let value = parse_input(input)
  let problem = @nest.Problem::from_json(value)
  Json(
    @nest.no_fit_regions(problem).map(fn(region) raise @nest.NestError {
      region.to_json()
    }),
  ).stringify()
}

///|
/// Returns a normalized geometry summary for a JSON document.
pub fn inspect_json(input : String) -> String raise @nest.NestError {
  let value = parse_input(input)
  let problem = @nest.Problem::from_json(value)
  @nest.inspect_problem(problem).stringify()
}
