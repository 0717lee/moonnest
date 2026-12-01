# MoonNest 制造场景使用指南

本文介绍如何用 MoonNest 表达板材与零件、执行排样与验收、生成切割路径和排产计划。所有命令都在 `moonnest` 仓库根目录运行；示例输入使用 `examples/production.json`。坐标、间隙、边距和切割距离使用同一输入单位。

## 1. 输入 JSON

### 1.1 板材、零件与间距

- `sheet.contour` 是板材外轮廓，`sheet.holes` 是不可用孔洞；两者都是至少三个点的闭合环。
- `parts` 至少包含一个零件。每项需要 `id`、正整数 `quantity`、`contours` 和可选的 `holes`；`contours` 可表达多个填充岛。
- `gap` 是零件间默认间隙。排样会在容纳和碰撞检查前扩展已放置材料；`parts[].gap` 可覆盖单个零件的间隙。
- `margin` 是板材边缘内缩量，也接受 `{ "top": 0, "right": 0, "bottom": 0, "left": 0 }`。
- 多库存板材可用 `sheets` 替代 `sheet`；每项包含 `id`、`quantity`、`cost`、`contour` 和 `holes`。
- `hole_clearance` 可进一步扩大板材孔洞的安全区，`pair_gaps` 可覆盖两个零件索引之间的对称间隙。

### 1.2 旋转、纹理与边带

`rotations.step_degrees` 为 `0` 时每 5° 生成一个候选角度；否则必须整除 90。零件 `rules.rotations` 可显式限定允许角度，`rules.mirror` 可启用镜像候选。

| 字段 | 含义 |
| --- | --- |
| `rules.grain_degrees` | 要求纹理方向，范围 0–359；会过滤候选旋转角度。 |
| `rules.grain_tolerance_degrees` | 候选角度与纹理方向的最大环形夹角，范围 0–180。 |
| `rules.rotation_setup_cost` | 非负旋转换型成本，按网格缩放后加入候选评分；不会输出为时间或金额。 |
| `rules.edge_clearance` | 非负零件边带：材料边界到可用板材边界的最小距离，独立于 `margin` 和 `gap`。 |

### 1.3 机床、切割与排产

`machine` 只校验原板材外框是否超出设备幅面，不自动旋转板材，也不把排样结果转换成机床程序。超过幅面时命令会以 `sheet exceeds machine envelope <id>` 失败。

`cutting` 的字段均可为非负数：`rapid_weight`、`cut_weight`、`pierce_weight`、`pierce_cost`、`safe_height`、`lead_in`、`lead_out`。省略整个 `cutting` 时使用默认值。

`production.machines` 定义 `id` 和 `available_minute`；`production.jobs` 定义 `id`、`part`、`quantity`、`due_minute`、`priority`、`setup_group`、`duration_minutes`、`setup_minutes`。`due_weight` 和 `setup_weight` 控制排产目标权重。

`examples/production.json` 已包含上述制造字段。关键结构如下，完整输入直接使用该文件：

```json
{
  "sheet": {
    "contour": [{ "x": 0, "y": 0 }, { "x": 160, "y": 0 }, { "x": 160, "y": 100 }, { "x": 0, "y": 100 }],
    "holes": []
  },
  "parts": [
    {
      "id": "plate",
      "quantity": 6,
      "contours": [[{ "x": 0, "y": 0 }, { "x": 30, "y": 0 }, { "x": 30, "y": 18 }, { "x": 0, "y": 18 }]],
      "holes": [],
      "rules": { "grain_degrees": 0, "grain_tolerance_degrees": 0, "rotation_setup_cost": 2, "edge_clearance": 1 }
    }
  ],
  "gap": 0.75,
  "margin": 1,
  "rotations": { "step_degrees": 90 },
  "machine": { "id": "laser-1", "max_width": 200, "max_height": 120 }
}
```

## 2. 命令与输出

### 2.1 输入检查与排样

`validate` 输出几何诊断数组；无问题时为 `[]`，有问题时退出码为 1。`inspect` 可输出解析后的问题摘要。`nest` 默认写 JSON，也支持 `--format json|svg|csv|text`、`--svg`、`--debug-svg`、`--config`、`--explain`、`--stats` 和 `--pretty`。

```sh
moon run cmd/moonnest -- validate examples/production.json -o - --pretty
moon run cmd/moonnest -- inspect examples/production.json --pretty
moon run cmd/moonnest -- nest examples/production.json -o layout.json --svg layout.svg --stats
```

`--stats` 写入标准错误，包含 `placed`、`iterations`、`candidates`、`rejected`、`nfps`、`nodes`、`backtracks`、`cache_hits` 和 `elapsed_ms`。`--explain` 也向标准错误输出文本摘要。

### 2.2 验收

`verify` 接收问题 JSON，内部重新执行排样，再验收该次结果；它不接收现成的 `layout.json`。输出 `issues`、`checked_instances` 和 `checked_pairs`；存在 `severity: "error"` 时退出码为 1。

```sh
moon run cmd/moonnest -- verify examples/production.json -o verification.json --pretty
```

### 2.3 切割路径

`cut` 同样重新排样，输出 `moves`、`rapid_distance`、`cut_distance`、`pierces` 和 `cost`；`--svg` 可同时生成路径图。

```sh
moon run cmd/moonnest -- cut examples/production.json -o cutting.json --svg cutting.svg --pretty
```

### 2.4 排产

`schedule` 只读取 `production`，不执行排样或切割。JSON 是默认格式，也支持 `--format csv`；缺少 `production` 时会报错。

```sh
moon run cmd/moonnest -- schedule examples/production.json -o schedule.json --format json --pretty
moon run cmd/moonnest -- schedule examples/production.json -o schedule.csv --format csv
```

## 3. 可运行的端到端示例

在仓库根目录依次执行以下命令。输入文件已经存在，无需复制或修改：

```sh
moon run cmd/moonnest -- validate examples/production.json -o - --pretty
moon run cmd/moonnest -- nest examples/production.json -o layout.json --svg layout.svg --stats
moon run cmd/moonnest -- verify examples/production.json -o verification.json --pretty
moon run cmd/moonnest -- cut examples/production.json -o cutting.json --svg cutting.svg --pretty
moon run cmd/moonnest -- schedule examples/production.json -o schedule.json --format json --pretty
```

预期得到 `layout.json`、`layout.svg`、`verification.json`、`cutting.json`、`cutting.svg` 和 `schedule.json`。排样、验收和切割各自重新运行确定性搜索，应得到一致的布局；若修改输入或预算，需要重新生成全部相关结果。

## 4. 如何解释结果

### 4.1 布局与利用率

`instances` 是稳定的实例记录，包含 `part`、`sheet`、`rotation_degrees`、`mirrored`、平移与锚点、轮廓索引和 `origin`。`sheets` 给出每张板材的 `used_area2`、`material_area2`、`hole_area2`、`gap_area2`、`unused_area2`、`utilization` 和 `unused` 轮廓。

`utilization = used_area2 / material_area2`，其中 `material_area2` 是内缩边距并处理孔洞后的可用面积。`area2` 系列字段是整数网格上的二倍面积，不是输入单位面积；输入面积需除以 `2 × 10^precision`。`report` 汇总所有板材，`strategy_summaries` 和 `winning_strategy` 用于比较策略。

### 4.2 未放置原因

`unplaced_details` 按零件给出 `part`、`part_instance_index` 和 `reason`。当前搜索路径主要产生：

| 原因 | 解释 |
| --- | --- |
| `too_large` | 按板材外框尺寸判断，没有允许方向可容纳。 |
| `no_allowed_sheet` | `rules.sheets` 中没有有效板材索引。 |
| `no_allowed_rotation` | 允许旋转列表为空。 |
| `occupied` | 至少一个方向按外框尺寸可容纳，但最终未放入。 |
| `budget_exhausted` | 节点、候选数或时间预算耗尽后仍有剩余实例。 |

`fixed_conflict` 和 `invalid_geometry` 是已序列化的枚举值，但当前 `unplaced_reason` 路径不会生成它们。看到未放置时，还应同时检查 `budget_exhausted`、`nodes`、`backtracks` 和 `unplaced`，不要只凭利用率判断任务完成。

### 4.3 验收报告

`verification.json` 的 `issues` 每项包含 `severity`、`code`、`message` 和可空 `instance_id`。当前检查包括未知零件/板材、越出可用区、实例重叠、固定实例数量或变换不一致，以及实例面积与布局面积不一致。

空 `issues` 只表示这些几何一致性检查通过，不代表所有需求数量已放置，也不代表间隙、纹理、零件边带、切割工艺或排产交期已经验收；这些项目要分别检查输入约束和对应输出。

### 4.4 切割序列

`moves` 按执行顺序包含 `rapid`、`pierce`、`lead_in`、`cut`、`lead_out`，每项带 `contour_index`、`instance_id`、起止坐标和 `safe_height`。`cut_distance` 包含切入/切出长度；成本公式为：

`cost = rapid_weight × rapid_distance + cut_weight × cut_distance + (pierce_weight + pierce_cost) × pierces`

该序列是确定性的几何路径计划，不是控制器 G-code；不包含 kerf 补偿、支撑、微连接或机床安全验证，不能直接视为可执行的生产程序。

### 4.5 排产结果

`entries` 每项包含 `job_id`、`machine_id`、`start_minute`、`end_minute`、`setup_minutes` 和 `tardiness_minutes`。`start_minute` 是换型开始时间，`end_minute = start_minute + setup_minutes + duration_minutes`；同一设备连续使用相同 `setup_group` 时换型时间为 0。

作业按交期升序、优先级降序、ID 字典序排列；每项选择增量加权成本最小的设备，同成本按设备 ID 决胜。`cost = setup_weight × total_setup_minutes + due_weight × total_tardiness_minutes`。`quantity` 不参与时长计算，`duration_minutes` 是整项作业时长；排产也不会自动读取切割成本或布局结果。

## 5. 确定性预算与生产使用边界

`budget` 支持 `max_nodes`、`max_backtracks`、`beam_width`、`workers`、`max_milliseconds` 和 `max_candidates`。前两类节点/回溯限制、束宽和 `max_candidates` 是确定性工作量控制；`max_candidates` 覆盖搜索、局部改进和压缩的候选评估。`max_milliseconds` 是所有策略共享的协作式墙钟截止时间，不是硬实时保证。

可复现生产运行应固定输入、精度、策略、节点/回溯/候选预算和 `workers`，并检查 `budget_exhausted`、`nodes`、`backtracks`、`trials` 与 `cache_hits`。`--timeout-ms` 可覆盖 `nest`、`verify`、`cut` 的时间预算，但依赖时间的截止点可能改变放置结果。

MoonNest 是确定性启发式排样器，不证明全局最优或最优利用率。非正交几何会量化到配置网格，`exact_contours` 仍是浮点边界而非精确有理数。生产上线前应保留输入、布局、验收、切割和排产产物，并由工艺人员核对材料、设备、刀具、余料、交期和安全约束。
