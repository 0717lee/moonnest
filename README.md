# MoonNest

[English](README.md) | [中文](README.zh-CN.md)

MoonNest is a deterministic polygon nesting library and command-line tool for
MoonBit. It quantizes decimal JSON geometry to an integer grid, generates
rotation and translation candidates, and verifies placements with exact polygon
predicates.

## Quick start

```sh
moon run cmd/moonnest -- nest examples/demo.json -o layout.json --svg layout.svg --stats
moon run cmd/moonnest -- nfp examples/demo.json --all-regions --workers 4 -o nfp.json
moon run cmd/moonnest -- version
```

## Install

Requires `moonc` `1.0.0-rc3` or newer. CI pins `1.0.0-rc3+59b6157b9`.

```sh
moon add 0717lee/moonnest@0.3.3
```

Mooncakes: <https://mooncakes.io/docs/0717lee/moonnest>

## Documentation

- [Full guide](README.mbt.md)
- [中文完整指南](README.zh-CN.mbt.md)
- [Architecture](docs/architecture.md)
- [Manufacturing guide](docs/manufacturing.md)
- [Benchmarks](docs/benchmarks.md)
- [Examples](examples/)
- [Releases](https://github.com/0717lee/moonnest/releases)

## License

Apache-2.0. See [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.txt](THIRD_PARTY_NOTICES.txt).
