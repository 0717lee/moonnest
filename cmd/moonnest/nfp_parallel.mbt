///|
fn nfp_tasks(
  problem : @nest.Problem,
) -> Array[(Int32, Int32, Int32, Int32, Bool, Bool)] raise @nest.NestError {
  let orientations = problem.parts.mapi(fn(index, _) raise @nest.NestError {
    @nest.no_fit_orientations(problem, index)
  })
  let tasks : Array[(Int32, Int32, Int32, Int32, Bool, Bool)] = []
  for moving in 0..<problem.parts.length() {
    for (moving_degrees, moving_mirrored) in orientations[moving] {
      for stationary in 0..<problem.parts.length() {
        if moving == stationary {
          continue
        }
        for
          (stationary_degrees, stationary_mirrored) in orientations[stationary] {
          tasks.push(
            (
              moving, stationary, moving_degrees, stationary_degrees, moving_mirrored,
              stationary_mirrored,
            ),
          )
        }
      }
    }
  }
  tasks
}

///|
fn nfp_task_json(
  options : CliOptions,
  problem : @nest.Problem,
  task : (Int32, Int32, Int32, Int32, Bool, Bool),
) -> Json raise @nest.NestError {
  let (
    moving,
    stationary,
    moving_degrees,
    stationary_degrees,
    moving_mirrored,
    stationary_mirrored,
  ) = task
  let region = @nest.no_fit_region_for(
    problem,
    moving,
    stationary,
    moving_degrees,
    stationary_degrees,
    moving_mirrored~,
    stationary_mirrored~,
  )
  match region {
    Some(region) =>
      region.to_json(precision={ digits: Some(options.precision), })
    None => Json::null()
  }
}

///|
fn nfp_chunk(
  options : CliOptions,
  problem : @nest.Problem,
) -> String raise @nest.NestError {
  let tasks = nfp_tasks(problem)
  let finish = if options.chunk_end < tasks.length() {
    options.chunk_end
  } else {
    tasks.length()
  }
  let text = StringBuilder()
  let mut first = true
  for index in options.chunk_start..<finish {
    if !first {
      text.write_char(',')
    }
    text.write_string(nfp_task_json(options, problem, tasks[index]).stringify())
    first = false
  }
  text.to_string()
}

///|
async fn nfp_parallel(options : CliOptions, problem : @nest.Problem) -> String {
  let tasks = nfp_tasks(problem)
  if tasks.is_empty() {
    return "[]"
  }
  let worker_count = if options.workers < tasks.length() {
    options.workers
  } else {
    tasks.length()
  }
  let outputs : Array[String?] = Array::make(worker_count, None)
  let mut start = 0
  try
    @async.with_task_group() <| group => {
      for worker in 0..<worker_count {
        let finish = if worker + 1 == worker_count {
          tasks.length()
        } else {
          start + (tasks.length() - start) / (worker_count - worker)
        }
        let chunk_start = start
        let chunk_end = finish
        group.spawn_bg() <| () => {
          let child_args = [
            "nfp-chunk",
            options.input,
            "--precision",
            options.precision.to_string(),
            "--chunk-start",
            chunk_start.to_string(),
            "--chunk-end",
            chunk_end.to_string(),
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
            fail_with(child.stderr_text())
          }
          outputs[worker] = Some(child.stdout_text())
        }
        start = finish
      }
    }
  catch {
    error => fail_with(error.to_string())
  }
  let text = StringBuilder()
  text.write_char('[')
  let mut first = true
  for output in outputs {
    let value = match output {
      Some(value) => value
      None => {
        fail_with("NFP worker did not return a result")
        ""
      }
    }
    if value.is_empty() {
      continue
    }
    if !first {
      text.write_char(',')
    }
    text.write_string(value)
    first = false
  }
  text.write_char(']')
  text.to_string()
}
