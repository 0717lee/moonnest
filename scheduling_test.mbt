///|
fn production_job(
  id : String,
  due_minute : Int32,
  priority : Int32,
  setup_group : String,
  duration_minutes : Int32,
  setup_minutes : Int32,
) -> @nest.ProductionJob {
  {
    id,
    part: 0,
    quantity: 1,
    due_minute,
    priority,
    setup_group,
    duration_minutes,
    setup_minutes,
  }
}

///|
fn production_machine(
  id : String,
  available_minute : Int32,
) -> @nest.ProductionMachine {
  { id, available_minute, }
}

///|
fn production_config(
  machines : Array[@nest.ProductionMachine],
  jobs : Array[@nest.ProductionJob],
  due_weight : Double,
  setup_weight : Double,
) -> @nest.ProductionConfig {
  { machines, jobs, due_weight, setup_weight, }
}

///|
test "production scheduling orders jobs by due date priority and id" {
  let jobs = [
    production_job("late", 50, 100, "group", 5, 0),
    production_job("low", 10, 0, "group", 5, 0),
    production_job("high", 10, 2, "group", 5, 0),
    production_job("alpha", 10, 2, "group", 5, 0),
  ]
  let plan = @nest.schedule_production(
    production_config([production_machine("machine", 0)], jobs, 1.0, 1.0),
  )
  assert_eq(plan.entries.map(fn(entry) { entry.job_id }), [
    "alpha", "high", "low", "late",
  ])
}

///|
test "setup savings can outweigh a later machine start" {
  let jobs = [
    production_job("seed", 1, 0, "shared", 10, 5),
    production_job("save", 100, 0, "shared", 5, 20),
  ]
  let plan = @nest.schedule_production(
    production_config(
      [production_machine("a", 0), production_machine("b", 0)],
      jobs,
      1.0,
      1.0,
    ),
  )
  assert_eq(plan.entries[1].machine_id, "a")
  assert_eq(plan.entries[1].start_minute, 15)
  assert_eq(plan.entries[1].end_minute, 20)
  assert_eq(plan.entries[1].setup_minutes, 0)
  assert_eq(plan.total_setup_minutes, 5)
  assert_eq(plan.cost, 19.0)
}

///|
test "consecutive jobs in the same setup group do not repeat setup" {
  let jobs = [
    production_job("first", 100, 0, "shared", 10, 8),
    production_job("second", 100, 0, "shared", 5, 8),
  ]
  let plan = @nest.schedule_production(
    production_config([production_machine("machine", 7)], jobs, 1.0, 1.0),
  )
  assert_eq(plan.entries[0].setup_minutes, 8)
  assert_eq(plan.entries[1].start_minute, 25)
  assert_eq(plan.entries[1].end_minute, 30)
  assert_eq(plan.entries[1].setup_minutes, 0)
  assert_eq(plan.total_setup_minutes, 8)
}

///|
test "machine id breaks equal cost ties deterministically" {
  let job = production_job("job", 10, 0, "group", 5, 0)
  let first = @nest.schedule_production(
    production_config(
      [production_machine("z", 0), production_machine("a", 0)],
      [job],
      1.0,
      1.0,
    ),
  )
  let second = @nest.schedule_production(
    production_config(
      [production_machine("a", 0), production_machine("z", 0)],
      [job],
      1.0,
      1.0,
    ),
  )
  assert_eq(first.entries[0].machine_id, "a")
  assert_eq(first, second)
}

///|
test "missing machines or jobs produce an empty plan" {
  let job = production_job("job", 10, 0, "group", 5, 2)
  let no_machines = @nest.schedule_production(
    production_config([], [job], 1.0, 1.0),
  )
  let no_jobs = @nest.schedule_production(
    production_config([production_machine("machine", 0)], [], 1.0, 1.0),
  )
  assert_eq(no_machines.entries, [])
  assert_eq(no_machines.total_setup_minutes, 0)
  assert_eq(no_machines.total_tardiness_minutes, 0)
  assert_eq(no_machines.cost, 0.0)
  assert_eq(no_jobs, no_machines)
  assert_eq(
    no_jobs.to_csv(),
    "job_id,machine_id,start_minute,end_minute,setup_minutes,tardiness_minutes\n",
  )
}

///|
test "schedule plans serialize to JSON and CSV" {
  let job = production_job("job-1", 4, 0, "group", 4, 2)
  let plan = @nest.schedule_production(
    production_config([production_machine("machine-1", 3)], [job], 3.0, 2.0),
  )
  assert_eq(plan.to_json(), {
    "entries": Json::array([
      {
        "job_id": Json("job-1"),
        "machine_id": Json("machine-1"),
        "start_minute": Json(3),
        "end_minute": Json(9),
        "setup_minutes": Json(2),
        "tardiness_minutes": Json(5),
      },
    ]),
    "total_setup_minutes": Json(2),
    "total_tardiness_minutes": Json(5),
    "cost": Json(19.0),
  })
  assert_eq(
    plan.to_csv(),
    "job_id,machine_id,start_minute,end_minute,setup_minutes,tardiness_minutes\njob-1,machine-1,3,9,2,5\n",
  )
}
