# MoonNest

[English](README.mbt.md)

MoonNest 是一个确定性的多边形嵌套排样库和命令行工具，适用于 MoonBit。它会把十进制 JSON 几何数据量化到整数网格，生成旋转和平移候选，并用精确的多边形谓词验证放置结果。

## 安装

在另一个 MoonBit 模块中添加库依赖（要求 `moonc` `1.0.0-rc3` 或更高版本）：

```sh
moon add 0717lee/moonnest@0.3.3
```

从源码仓库直接运行时，请在仓库根目录执行下方命令。

## 运行

```sh
moon run cmd/moonnest -- nest examples/demo.json -o layout.json --svg layout.svg --stats
moon run cmd/moonnest -- nfp examples/demo.json --all-regions --workers 4 -o nfp.json
moon run cmd/moonnest -- validate examples/demo.json
moon run cmd/moonnest -- inspect examples/demo.json --pretty
moon run cmd/moonnest -- benchmark examples --workers 4 -o benchmark.json
moon run cmd/moonnest -- verify examples/demo.json -o verification.json
moon run cmd/moonnest -- cut examples/demo.json -o cutting.json --svg cutting.svg
moon run cmd/moonnest -- schedule examples/production.json --format json
moon run cmd/moonnest -- version
```

`nest` 和 `nfp` 都接受 `--precision 0..6`；默认保留三位小数。使用 `-` 表示标准输入或标准输出。`nest` 支持 JSON、SVG、CSV 和文本输出，并支持 `--config`、`--explain`、`--debug-svg` 和 `--pretty`。

## 输入格式

```json
{
  "sheet": {
    "contour": [
      { "x": 0, "y": 0 },
      { "x": 100, "y": 0 },
      { "x": 100, "y": 60 },
      { "x": 0, "y": 60 }
    ],
    "holes": []
  },
  "parts": [
    {
      "id": "bracket",
      "quantity": 4,
      "contours": [
        [
          { "x": 0, "y": 0 },
          { "x": 20, "y": 0 },
          { "x": 20, "y": 10 },
          { "x": 0, "y": 10 }
        ]
      ],
      "holes": [
        [
          { "x": 4, "y": 2 },
          { "x": 8, "y": 2 },
          { "x": 8, "y": 8 },
          { "x": 4, "y": 8 }
        ]
      ]
    }
  ],
  "gap": 0.75,
  "margin": 1,
  "rotations": { "step_degrees": 15 }
}
```

轮廓是至少包含三个点的闭合环。`sheet.holes` 和 `parts[].holes` 默认为空。`contours` 中可以提供多个填充岛。坐标、`gap` 和 `margin` 会在几何运算前进行量化。每个轴支持的坐标范围为 ±1,000,000,000 个网格单位。

`rotations.step_degrees` 必须为零或能整除 90。为零时每五度旋转一次；为 90 时启用直角旋转。旋转后完全相同的几何体会去重。

### 库存、固定实例与质量区域

可以使用 `sheets` 数组替代单个 `sheet` 字段：

```json
{
  "sheets": [
    {
      "id": "small",
      "quantity": 1,
      "cost": 1,
      "contour": [{ "x": 0, "y": 0 }, { "x": 10, "y": 0 }, { "x": 10, "y": 10 }, { "x": 0, "y": 10 }],
      "holes": []
    }
  ],
  "parts": []
}
```

固定实例和预先占用的材料使用板材坐标表示：

```json
{
  "fixed": [
    { "part": 0, "sheet": 0, "rotation_degrees": 0, "x": 0, "y": 0 }
  ],
  "preoccupied": [
    { "sheet": 0, "contours": [[{ "x": 20, "y": 0 }, { "x": 30, "y": 0 }, { "x": 30, "y": 10 }, { "x": 20, "y": 10 }]] }
  ]
}
```

质量区域使用 `kind` 值 `forbidden`、`restricted`、`high_value` 和 `defect`。受限区域在 `parts` 中列出符合条件的零件索引；加权区域会影响确定性的候选评分。

### 零件规则与套件

每个零件可以定义：

```json
{
  "rules": {
    "rotations": [0, 90],
    "mirror": true,
    "priority": 10,
    "sheets": [0],
    "min_quantity": 1,
    "group": "kit",
    "label": "bracket",
    "metadata": { "material": "steel" }
  }
}
```

套件会将内部零件放入外部零件的孔洞中：

```json
{
  "suites": [{ "id": "assembly", "outer": 0, "inner": [1] }]
}
```

### 制造约束

`machine` 会根据设备加工范围校验板材。零件规则支持 `grain_degrees`、`grain_tolerance_degrees`、`rotation_setup_cost` 和 `edge_clearance`。`cutting` 配置带权的空行程/穿孔目标、安全高度、切入和切出。`production` 定义设备和带日期的作业，用于确定性的交期/换型成本调度。

```json
{
  "machine": { "id": "laser-1", "max_width": 500, "max_height": 400 },
  "cutting": {
    "rapid_weight": 1,
    "cut_weight": 0.1,
    "pierce_weight": 1,
    "pierce_cost": 1,
    "safe_height": 5,
    "lead_in": 2,
    "lead_out": 2
  },
  "production": {
    "machines": [{ "id": "laser-1", "available_minute": 0 }],
    "jobs": [
      {
        "id": "job-1",
        "part": 0,
        "quantity": 10,
        "due_minute": 480,
        "priority": 10,
        "setup_group": "steel",
        "duration_minutes": 120,
        "setup_minutes": 15
      }
    ],
    "due_weight": 1,
    "setup_weight": 1
  }
}
```

### 间距与搜索

`gap` 和 `margin` 仍作为统一默认值。`margin` 还接受
`{ "top": 0, "right": 0, "bottom": 0, "left": 0 }`。其他控制项包括：

- `parts[].gap`：零件级别的对称间距覆盖值。

- `pair_gaps`：两个零件索引之间的对称间距覆盖值。

- `hole_clearance`：板材孔洞周围的安全间距。

- `join`：`miter`、`bevel`、`square` 或 `round`。

- `strategies`：相互独立的 `order`、`gravity` 和 `scoring` 组合。

- `budget`：`max_nodes`、`max_backtracks`、`beam_width`、`workers`、`max_milliseconds` 和 `max_candidates`。

```json
{
  "strategies": [
    { "order": "area", "gravity": "left_bottom", "scoring": "distance" },
    { "order": "longest_side", "gravity": "right_bottom", "scoring": "composite" }
  ],
  "budget": { "max_nodes": 1000, "max_backtracks": 4, "beam_width": 2, "workers": 4, "max_candidates": 500000 }
}
```

## 几何与搜索

- 零件会被规范化为逆时针外轮廓和顺时针孔洞。板材孔洞不计入可用区域。

- `margin` 会内缩板材轮廓。在进行板材容纳检查和两两碰撞检查之前，`gap` 会扩展已放置材料。

- 候选位置来源包括板材角点、顶点接触、NFP 边、孔洞内部和固定点。

- 正交几何使用精确网格分解来处理无拟合区域、碰撞谓词和未使用材料报告。

- 非正交无拟合查询使用凸分解、闵可夫斯基和，以及带顺时针孔洞的归一化并集边界。`NoFitRegion::contains` 对显示量化前的浮点边界应用非零环绕规则，并允许轮廓接触。JSON、CLI 和 Web 输出同时提供整数 `contours` 和浮点 `exact_contours`。库字段使用网格单位；JSON 会将其除以排样比例，以输出输入单位。

- 搜索支持优先级排序、多种确定性策略、有界回溯、真正的束搜索、左下角或交替角点压紧、局部重插、旋转重放、实例交换和套件嵌套。

- 局部改进支持非正交材料，并且绝不会移动固定实例。

- 固定实例会参与碰撞和质量检查，但搜索或压紧过程绝不会移动它们。

- 在 `budget.workers` 限制下，`nest_with_transforms_async` 可以并发运行相互独立的策略；为保持兼容性，同步 API 仍按串行方式运行。

- `budget.max_milliseconds` 是所有策略共享的全局截止时间，用于限制搜索和后处理。布局 JSON 会报告确定性的 `cache_hits`；CLI `--stats` 会报告耗时，`--timeout-ms` 会覆盖输入预算。

- CLI `benchmark --workers N` 会在独立的原生进程中运行相互独立的输入，按输入索引合并结果，并报告 `peak_memory_bytes`。

- CLI `nfp --all-regions --workers N` 会将有序的零件/旋转任务划分到原生子进程中，并按串行任务顺序合并原始 JSON 数据块。

- `max_candidates` 会限制搜索、局部改进和压缩过程中的候选评估总数，而不依赖墙钟计时。

## 输出格式

`Layout::to_json` 输出：

- `width`、`height`、`precision`、`area2` 和 `quality_cost`。

- `contours` 和旧版轮廓级 `placements`。

- 稳定的 `instances`，包含零件序号、板材、变换、锚点、轮廓和孔洞索引，以及固定/搜索来源。

- 每张板材的 `sheets`，包含库存标识、利用率、孔洞面积、间距面积、未使用面积和未使用轮廓。

- 结构化的 `unplaced_details`、材料 `report`、压紧统计、策略摘要、获胜策略、搜索预算、节点数和回溯次数。

- 解析后的 `suites` 层级结构。

- `cache_hits` 和完整搜索预算，包括 `max_milliseconds`。CLI `--stats` 和基准测试报告包含耗时。

`Layout::to_svg` 生成独立 SVG。`NestingResult::to_debug_svg` 添加源锚点、局部锚点和平移向量。

## 库 API

完整可运行示例已收录在 [`examples/library_api`](examples/library_api/)。在仓库根目录执行 `moon run examples/library_api` 即可运行。要在自己的模块中使用，请创建一个包目录并放入以下两个文件：

`moon.pkg`：

```moon.pkg
import {
  "0717lee/moonnest",
}

pkgtype(kind: "executable")
```

`main.mbt`：

```moonbit nocheck
///|
async fn main {
  let input_json : Json = {
    "sheet": {
      "contour": [
        { "x": 0, "y": 0 },
        { "x": 40, "y": 0 },
        { "x": 40, "y": 30 },
        { "x": 0, "y": 30 },
      ],
      "holes": [],
    },
    "parts": [
      {
        "id": "bracket",
        "quantity": 2,
        "contours": [
          [
            { "x": 0, "y": 0 },
            { "x": 12, "y": 0 },
            { "x": 12, "y": 8 },
            { "x": 0, "y": 8 },
          ],
        ],
        "holes": [],
      },
      {
        "id": "plate",
        "quantity": 1,
        "contours": [
          [
            { "x": 0, "y": 0 },
            { "x": 10, "y": 0 },
            { "x": 10, "y": 6 },
            { "x": 0, "y": 6 },
          ],
        ],
        "holes": [],
      },
    ],
    "gap": 0.5,
    "margin": 1,
    "rotations": { "step_degrees": 90 },
  }
  let problem = @moonnest.Problem::from_json(input_json, precision={
    digits: Some(3),
  })
  let result = @moonnest.nest_with_transforms(problem)
  let parallel_result = @moonnest.nest_with_transforms_async(problem)
  let layout_json = result.layout.to_json()
  let svg = result.layout.to_svg()
  let debug_svg = result.to_debug_svg()
  let regions = @moonnest.no_fit_regions(problem)
  let orientations = @moonnest.no_fit_orientations(problem, 0)
  let region = @moonnest.no_fit_region_for(problem, 0, 1, 0, 0)
  let diagnostics = @moonnest.diagnose_geometry(problem)
  let has_region = match region {
    Some(_) => true
    None => false
  }
  println("placed=\{result.layout.instances.length()}")
  println("parallel_placed=\{parallel_result.layout.instances.length()}")
  println("layout_json_chars=\{layout_json.stringify().length()}")
  println("svg_chars=\{svg.length()} debug_svg_chars=\{debug_svg.length()}")
  println(
    "regions=\{regions.length()} orientations=\{orientations.length()} has_region=\{has_region} diagnostics=\{diagnostics.length()}",
  )
}
```

`PlacementTransform::to_sheet`、`to_output` 和 `to_source` 共用同一个锚点模型。直角变换可以精确往返转换；任意角度变换使用与放置相同的确定性网格取整规则。

## Web 包

`web` 包是原生引擎的一层轻量 JSON 包装：

```sh
moon build web --target wasm
moon build web/demo --target js
```

它导出 `nest_json`、`nfp_regions_json` 和 `inspect_json`。构建 JS 演示后，在浏览器中打开 `web/demo/index.html`，即可编辑 JSON、运行排样、查看完整 NFP 区域并渲染生成的布局。

## 示例

`examples/` 包含矩形排样、凹形零件、孔洞套件、多板材库存、固定/预占用布局、间距控制、多策略搜索，以及可直接运行的 `examples/library_api` 程序。

## 测试与构建

CI 固定 MoonBit 编译器版本为 `1.0.0-rc3+59b6157b9`。已发布的包为
[`0717lee/moonnest@0.3.3`](https://mooncakes.io/docs/0717lee/moonnest)。

```sh
moon fmt
moon check --target all --deny-warn
moon test --target all
moon test --target all --release
moon build --target native
moon build web --target wasm
moon build web/demo --target js
moon build cmd/moonnest --target native --release
python scripts/generate_benchmarks.py
```

测试覆盖公共 API、几何诊断、精确 NFP 成员关系、锚点、间距、库存、固定实例、质量区域、策略、预算、压紧、局部改进、套件、JSON/SVG 序列化、确定性，以及 CLI 解析、制造约束、切割路径、调度、布局验证、时间预算和遥测。

`bench/` 包含分级的 10/50/100/300 实例用例，以及多板材和多旋转工作负载。基准测试使用确定性的节点和候选预算，因此并行执行只会改变耗时，不会改变放置结果或工作计数器。`benchmark --repeat N` 报告均值、p50、p95、最小值、最大值和峰值内存。`--check` 会强制执行 `--max-ms`、`--max-memory-mb`、`--min-utilization-pct` 和 `--max-unplaced` 门槛。

```sh
moon run cmd/moonnest -- benchmark bench --workers 4 --repeat 3 --check \
  --max-ms 120000 --max-memory-mb 4096 --max-unplaced 10000
python scripts/verify_performance.py
python scripts/benchmark_nfp.py
```

当前 Windows 发布版本在使用生成预算时的基线：

| 用例 | 已放置 | 未放置 | 耗时 |
| --- | ---: | ---: | ---: |
| 10 个矩形 | 10 | 0 | 0.29s |
| 50 个混合零件实例 | 50 | 0 | 2.96s |
| 100 个带孔洞零件 | 71 | 29 | 3.77s |
| 300 实例压力测试 | 79 | 221 | 5.66s |
| 多板材 | 60 | 0 | 3.36s |
| 多旋转 | 30 | 0 | 34.68s |

六用例串行基准测试耗时 `51.32s`；四个基准测试进程耗时 `35.98s`（`1.43x`），确定性记录完全相同。24,960 区域 NFP 基准测试串行耗时 `1.37s`，使用四个工作进程时耗时 `1.02s`（`1.35x`），JSON 字节完全一致。这些用例建立了可复现的基线，但不构成生产排样质量保证。

## 局限性

MoonNest 是确定性的启发式排样器，不是全局优化器，也不证明最优利用率。非正交 NFP `contours` 会量化到配置的整数网格；`exact_contours` 是显示量化前的浮点边界，并非数学上精确的有理数环。库策略并发遵循 MoonBit 运行时调度；CLI 基准测试和 NFP 子进程并行是经过验证的 CPU 扩展路径。墙钟截止时间是协作式的；`max_candidates` 是确定性的工作量限制。
