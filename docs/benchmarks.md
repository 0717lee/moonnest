# MoonNest 基准测试

MoonNest 的基准用于比较固定输入下的排样质量、工作量和原生并行收益。本文依据 [benchmark 生成脚本](../scripts/generate_benchmarks.py)、[性能验证脚本](../scripts/verify_performance.py)、[NFP 基准脚本](../scripts/benchmark_nfp.py)、[bench 输入](../bench/) 和 [README](../README.mbt.md)。

## 分级基准与案例用途

| 输入 | 规模与特征 | 用途 |
| --- | --- | --- |
| `bench/10_rect.json` | 10 个矩形实例 | 小规模正确性冒烟和性能回归 |
| `bench/50_mixed.json` | 50 个矩形与 L 形实例 | 日常混合零件的中等规模基准 |
| `bench/100_holes.json` | 100 个实例，含 25 个带孔框件 | 孔洞几何、未放置报告和预算耗尽观察 |
| `bench/300_stress.json` | 300 个矩形实例 | 大规模搜索压力测试 |
| `bench/multi_sheet.json` | 60 个实例、两张不同成本板材 | 多板材库存与分配路径 |
| `bench/rotations.json` | 30 个实例，旋转步长 45° | 多旋转候选和几何计算 |
| `bench/nfp/many.json` | 密集三角形零件的全区域 NFP 输入 | NFP 子进程并行与输出一致性 |

前六个输入由 `scripts/generate_benchmarks.py` 生成，统一使用 `gap=0.5`、`margin=1` 和默认三位精度。除 `rotations.json` 使用 45° 步长外，其余输入使用 90° 步长。NFP 脚本单独使用 `--precision 0`，不参与六案例排样汇总。

## 确定性预算为何重要

墙钟时间会受 CPU 调度、系统负载和运行时影响。若用固定毫秒预算决定搜索深度，同一输入在串行和并行运行中可能走出不同路径，从而改变放置结果和工作计数。

生成脚本为排样案例固定了以下预算：

- `max_nodes=100`，`300_stress.json` 为 `80`：限制搜索节点，避免大规模案例无限扩展。
- `max_candidates=500000`：限制搜索、局部改进和压缩中的候选评估总数。
- `max_backtracks=0`、`beam_width=1`、`workers=1`：固定搜索形态，隔离输入并行变量。
- `max_milliseconds=0`：禁用墙钟截止时间；该值为零表示不启用对应限制。

因此，基准比较的是确定性工作量下的结果。`max_candidates` 是跨机器可重复的工作量边界，`max_milliseconds` 只是协作式截止时间，不能替代前者。修改输入、精度或预算会使结果失去与现有基线的直接可比性。

## 指标口径

| 指标 | 含义 |
| --- | --- |
| `instances` / `unplaced` | 已放置实例数 / 未放置实例数 |
| 放置率 | 由 `instances / (instances + unplaced)` 计算，不是基准 JSON 的直接字段 |
| `utilization` | 布局首张板材的利用率，范围为 0 到 1 |
| `candidates` | 候选评估计数，用于观察确定性搜索工作量 |
| `nfps` | 排样过程中无拟合区域计算的计数，不是输出区域数 |
| `elapsed_ms` | 单次或重复运行的平均耗时，单位毫秒 |
| `elapsed_p50_ms` / `elapsed_p95_ms` | 耗时分位数，用于观察波动和尾延迟 |
| `elapsed_min_ms` / `elapsed_max_ms` | 重复运行中的最小 / 最大耗时 |
| `peak_memory_bytes` | 基准子进程峰值工作集字节数，汇总时取重复运行最大值 |
| `stable` | 重复运行的放置、面积、候选数、NFP 数、利用率等稳定字段是否一致 |

`benchmark --repeat N` 输出均值、p50、p95、最小值和最大值。当前基准行的 `utilization` 只读取 `layout.sheets[0]`，多板材案例应另外检查布局 JSON 中各板材的利用率，不能把该字段当作全板材汇总值。

NFP 基准输出的 `regions` 是区域对象数量，与排样统计中的 `nfps` 计算次数不是同一指标。峰值内存也不是所有并行子进程的内存总和，不能据此推断整机峰值。

## 串行、并行与输出一致性

`benchmark --workers N` 为不同输入启动独立原生子进程，并按输入索引合并结果。`nfp --all-regions --workers N` 将有序零件/旋转任务分配给子进程，再按原任务顺序合并 JSON。两者都不依赖任务完成顺序。

`scripts/verify_performance.py` 执行三项检查：

- 以 `--repeat 1` 分别运行 `--workers 1` 和 `--workers 4`，比较去除耗时与内存字段后的全部记录。
- 对 `examples/production.json` 连续运行两次 `nest`，逐字节比较布局文件。
- 计算整个六案例集合的串行 / 并行加速比，并要求稳定记录和布局均一致。

`scripts/benchmark_nfp.py` 分别用 1 和 4 个工作进程运行全区域 NFP，比较两份解析后的 JSON。README 的基线进一步记录了字节完全一致的结果。

验证脚本写入 `_build/`：

```text
perf_serial.json
perf_parallel.json
perf_layout_0.json
perf_layout_1.json
nfp_serial.json
nfp_parallel.json
```

## 停止门禁

性能改动必须同时保持正确性、放置结果和布局不变。脚本以 `1.03x` 作为约 3% 收益门槛；加速比低于 `1.03x`、串并行稳定记录不同或重复布局不一致时，`verify_performance.py` 以非零状态退出。

算法改动还应另存改动前基线：与其相比，若放置率下降或布局字节发生变化，则回退该改动，不用耗时收益交换排样质量。脚本中的重复布局检查证明同版本确定性，不等于已经完成改动前后布局对比。

`benchmark --check` 还可按输入强制执行 `--max-ms`（p95 耗时）、`--max-memory-mb`、`--min-utilization-pct` 和 `--max-unplaced`。这些阈值是项目门禁，不是所有生产输入都能达到的承诺；基准也不能替代正确性测试。

## 完整复现命令

在仓库根目录执行。两个 Python 脚本直接调用 release 可执行文件，因此必须先构建。以下以 Windows 为例，其他平台去掉可执行文件名的 `.exe` 后缀。

```sh
python scripts/generate_benchmarks.py
moon build cmd/moonnest --target native --release
_build/native/release/build/cmd/moonnest/moonnest.exe benchmark bench --workers 4 --repeat 3 --check --max-ms 120000 --max-memory-mb 4096 --max-unplaced 10000 -o _build/benchmark_parallel.json
python scripts/verify_performance.py
python scripts/benchmark_nfp.py
```

`generate_benchmarks.py` 会重写 `bench/*.json`，运行前应确认没有需要保留的本地修改。脚本定位的可执行文件为 `_build/native/release/build/cmd/moonnest/moonnest`（Windows 自动追加 `.exe`）。对比性能时应在同一台机器、同一构建配置和同一组预算下重复运行。

## 当前基线

以下数据摘自 README 的“当前 Windows 发布版本”基线，对应生成脚本中的确定性预算。放置率由已放置数除以总实例数计算，耗时保留 README 的三位小数。

| 案例 | 已放置 | 未放置 | 放置率 | 耗时 |
| --- | ---: | ---: | ---: | ---: |
| 10 个矩形 | 10 | 0 | 100% | 0.29s |
| 50 个混合零件 | 50 | 0 | 100% | 2.96s |
| 100 个带孔零件 | 71 | 29 | 71% | 3.77s |
| 300 实例压力测试 | 79 | 221 | 26.33% | 5.66s |
| 多板材 | 60 | 0 | 100% | 3.36s |
| 多旋转 | 30 | 0 | 100% | 34.68s |

六案例串行总耗时为 `51.32s`，四个基准进程总耗时为 `35.98s`，加速比 `1.43x`，确定性记录一致。24,960 区域的 NFP 基准串行耗时 `1.37s`，四个工作进程耗时 `1.02s`，加速比 `1.35x`，README 记录 JSON 字节完全一致。

README 未给出各案例的利用率、候选数、NFP 计数或峰值内存基线，本文不补造这些数值；复现命令生成的 JSON 可用于补齐同机记录。100 和 300 实例案例存在未放置项，说明固定预算会限制启发式搜索的放置结果，不应把这两个案例解读为生产放置率承诺。

## 基准不是生产放置率保证

这些案例是固定的合成工作负载，用于发现回归和比较算法，不覆盖所有零件形状、间隙、材料、设备约束或生产库存。MoonNest 是确定性启发式排样器，不是全局优化器，也不证明最优利用率。

耗时和内存还受操作系统、CPU、运行时版本、构建方式和系统负载影响。现有数字只代表 README 所记录的 Windows 环境，不能外推为其他机器或生产环境的性能保证。评估生产放置率应使用真实输入、实际约束和独立验收标准。
