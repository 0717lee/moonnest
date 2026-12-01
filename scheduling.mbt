///|
#derive(Eq, @debug.Debug)
pub(all) struct ScheduledJob {
  job_id : String
  machine_id : String
  start_minute : Int32
  end_minute : Int32
  setup_minutes : Int32
  tardiness_minutes : Int32
}

///|
#derive(Eq, @debug.Debug)
pub(all) struct SchedulePlan {
  entries : Array[ScheduledJob]
  total_setup_minutes : Int32
  total_tardiness_minutes : Int32
  cost : Double
}

///|
fn schedule_add(left : Int32, right : Int32) -> Int32 raise NestError {
  let result = left + right
  if (right > 0 && result < left) || (right < 0 && result > left) {
    raise PlacementFailed("schedule minute calculation exceeds Int32")
  }
  result
}

///|
fn lexicographic_compare(first : String, second : String) -> Int32 {
  let mut index = 0
  let mut comparison = 0
  while index < first.length() && index < second.length() {
    let left = first.get(index)
    let right = second.get(index)
    if left != right {
      comparison = if left < right { -1 } else { 1 }
      break
    }
    index += 1
  }
  if comparison == 0 && first.length() != second.length() {
    comparison = if first.length() < second.length() { -1 } else { 1 }
  }
  comparison
}

///|
/// Schedules jobs by due date, priority, and id using minimum incremental
/// weighted setup and tardiness cost.
pub fn schedule_production(
  config : ProductionConfig,
) -> SchedulePlan raise NestError {
  if config.machines.is_empty() || config.jobs.is_empty() {
    return {
      entries: [],
      total_setup_minutes: 0,
      total_tardiness_minutes: 0,
      cost: 0.0,
    }
  }
  let indexed_jobs : Array[(Int32, ProductionJob)] = []
  for index in 0..<config.jobs.length() {
    indexed_jobs.push((index, config.jobs[index]))
  }
  indexed_jobs.sort_by(fn(a, b) {
    let first = a.1
    let second = b.1
    if first.due_minute != second.due_minute {
      if first.due_minute < second.due_minute {
        -1
      } else {
        1
      }
    } else if first.priority != second.priority {
      if first.priority > second.priority {
        -1
      } else {
        1
      }
    } else if first.id != second.id {
      lexicographic_compare(first.id, second.id)
    } else if a.0 != b.0 {
      if a.0 < b.0 {
        -1
      } else {
        1
      }
    } else {
      0
    }
  })
  let machine_end = config.machines.map(fn(machine) { machine.available_minute })
  let machine_setup_group : Array[String?] = Array::make(
    config.machines.length(),
    None,
  )
  let entries : Array[ScheduledJob] = []
  let mut total_setup_minutes = 0
  let mut total_tardiness_minutes = 0
  for (_, job) in indexed_jobs {
    let mut selected_index = -1
    let mut selected_start = 0
    let mut selected_end = 0
    let mut selected_setup = 0
    let mut selected_tardiness = 0
    let mut selected_cost = 0.0
    for machine_index in 0..<config.machines.length() {
      let machine = config.machines[machine_index]
      let setup_minutes = match machine_setup_group[machine_index] {
        Some(group) =>
          if group == job.setup_group {
            0
          } else {
            job.setup_minutes
          }
        None => job.setup_minutes
      }
      let start_minute = if machine_end[machine_index] >
        machine.available_minute {
        machine_end[machine_index]
      } else {
        machine.available_minute
      }
      let end_minute = schedule_add(
        schedule_add(start_minute, setup_minutes),
        job.duration_minutes,
      )
      let tardiness_minutes = if end_minute > job.due_minute {
        end_minute - job.due_minute
      } else {
        0
      }
      let incremental_cost = config.setup_weight * setup_minutes.to_double() +
        config.due_weight * tardiness_minutes.to_double()
      if selected_index < 0 ||
        incremental_cost < selected_cost ||
        (
          incremental_cost == selected_cost &&
          lexicographic_compare(machine.id, config.machines[selected_index].id) <
          0
        ) {
        selected_index = machine_index
        selected_start = start_minute
        selected_end = end_minute
        selected_setup = setup_minutes
        selected_tardiness = tardiness_minutes
        selected_cost = incremental_cost
      }
    }
    let machine = config.machines[selected_index]
    machine_end[selected_index] = selected_end
    machine_setup_group[selected_index] = Some(job.setup_group)
    total_setup_minutes = schedule_add(total_setup_minutes, selected_setup)
    total_tardiness_minutes = schedule_add(
      total_tardiness_minutes, selected_tardiness,
    )
    entries.push({
      job_id: job.id,
      machine_id: machine.id,
      start_minute: selected_start,
      end_minute: selected_end,
      setup_minutes: selected_setup,
      tardiness_minutes: selected_tardiness,
    })
  }
  {
    entries,
    total_setup_minutes,
    total_tardiness_minutes,
    cost: config.setup_weight * total_setup_minutes.to_double() +
    config.due_weight * total_tardiness_minutes.to_double(),
  }
}

///|
pub fn SchedulePlan::to_json(self : SchedulePlan) -> Json {
  let entries = self.entries.map(fn(entry) {
    Json({
      "job_id": Json(entry.job_id),
      "machine_id": Json(entry.machine_id),
      "start_minute": Json(entry.start_minute),
      "end_minute": Json(entry.end_minute),
      "setup_minutes": Json(entry.setup_minutes),
      "tardiness_minutes": Json(entry.tardiness_minutes),
    })
  })
  {
    "entries": Json::array(entries),
    "total_setup_minutes": Json(self.total_setup_minutes),
    "total_tardiness_minutes": Json(self.total_tardiness_minutes),
    "cost": Json(self.cost),
  }
}

///|
pub fn SchedulePlan::to_csv(self : SchedulePlan) -> String {
  let text = StringBuilder()
  text.write_string(
    "job_id,machine_id,start_minute,end_minute,setup_minutes,tardiness_minutes\n",
  )
  for entry in self.entries {
    text.write_string(
      "\{entry.job_id},\{entry.machine_id},\{entry.start_minute},\{entry.end_minute},\{entry.setup_minutes},\{entry.tardiness_minutes}\n",
    )
  }
  text.to_string()
}
