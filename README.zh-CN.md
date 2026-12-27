# MoonNest

[English](README.md)

MoonNest 是一个确定性的多边形嵌套排样库和命令行工具，适用于 MoonBit。它会把十进制 JSON 几何数据量化到整数网格，生成旋转和平移候选，并用精确的多边形谓词验证放置结果。

## 快速开始

```sh
moon run cmd/moonnest -- nest examples/demo.json -o layout.json --svg layout.svg --stats
moon run cmd/moonnest -- nfp examples/demo.json --all-regions --workers 4 -o nfp.json
moon run cmd/moonnest -- version
```

## 安装

要求 `moonc` `1.0.0-rc3` 或更高版本。CI 固定使用 `1.0.0-rc3+59b6157b9`。

```sh
moon add 0717lee/moonnest@0.3.3
```

Mooncakes：<https://mooncakes.io/docs/0717lee/moonnest>

## 文档

- [完整指南](README.zh-CN.mbt.md)
- [架构设计](docs/architecture.md)
- [制造场景指南](docs/manufacturing.md)
- [基准测试](docs/benchmarks.md)
- [示例](examples/)
- [发布版本](https://github.com/0717lee/moonnest/releases)

## 许可证

基于 Apache-2.0 许可证。详见 `LICENSE` 和 `THIRD_PARTY_NOTICES.txt`。
