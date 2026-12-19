# rattle-docker — the Rattle compiler in one `docker run`

**English** | [中文](#中文)

An unofficial Docker image of the [Rattle](https://github.com/anthropics/rattle) compiler (Anthropic's verified, Rust-like language). Skip the 4–6 hour, 32 GB bootstrap, and compile Rattle on **any OS that runs Docker** (Linux, Windows, macOS on Intel).

```sh
printf 'fn main() {\n    println!("Hello from Rattle!");\n}\n' > hello.rs
docker run --rm -v "$PWD":/src ghcr.io/nwnuyhs/rattle rattle-run hello.rs
# Hello from Rattle!
```

## Tags

| Tag | Size | What it does |
|---|---|---|
| `latest`, `slim`, `3237c1496` | ~200 MB | Compiler + prebuilt standard library. `rattle-run` builds without proofs (`--unproved`), in about 0.1 s for a small program |
| `full`, `3237c1496-full` | ~4 GB | The whole toolchain, so `rattle-run --proved` checks proofs too |

## Use it

```sh
# Build a single file or a crate folder (src/main.rt or src/main.rs) into ./app and run it
docker run --rm -v "$PWD":/src ghcr.io/nwnuyhs/rattle rattle-run --release -o app .

# Just build
docker run --rm -v "$PWD":/src ghcr.io/nwnuyhs/rattle rattle-run --build-only --release -o app src/main.rs

# Check proofs (full image)
docker run --rm -v "$PWD":/src ghcr.io/nwnuyhs/rattle:full rattle-run --proved main.rt

# A shell with rattle and rattle-run on PATH
docker run --rm -it -v "$PWD":/src ghcr.io/nwnuyhs/rattle bash
```

The executables it makes are static x86-64 Linux binaries, so they run on any x86-64 Linux server. On Apple Silicon, Docker has to emulate x86-64 with AVX2, which is untested.

**In GitHub Actions**

```yaml
jobs:
  build:
    runs-on: ubuntu-latest
    container: ghcr.io/nwnuyhs/rattle
    steps:
      - uses: actions/checkout@v4
      - run: rattle-run --build-only --release -o app .
```

## What's inside, and why you can trust it

- The toolchain is [rattleup](https://github.com/mikamika06/rattleup)'s prebuilt build of anthropics/rattle commit [`3237c1496`](https://github.com/anthropics/rattle/commit/3237c1496bb7566637d2bacf51c67d8c984d4e56), downloaded and checked **inside the [public build](.github/workflows/docker.yml)**:
  - the archive's SHA-256 must be `71fce15c…d78f`;
  - `bin/rattle`'s SHA-256 must be `f33002fbf311d44a0c1d4df229dbcbed5bdb06e401a992fb12f615fdc35747e0`. Rattle's bootstrap is reproducible, and several people report this same hash from their own independent bootstraps in [anthropics/rattle#13](https://github.com/anthropics/rattle/issues/13);
  - every file is checked against the archive's `SHA256SUMS`.
- The build runs Hello World (and, for `full`, a proved build) before it publishes.
- Read the [Dockerfile](Dockerfile): it is short.

## Notes

- **Unofficial.** Not made or endorsed by Anthropic. Rattle is a research preview and is not security audited.
- `rattle-run` without `--proved` skips proofs. Rattle makes no guarantees for such builds.
- Only x86-64 (with AVX2) is supported, like Rattle itself.

## Built with it

- [ranotion](https://github.com/nwnuyhs/ranotion): a Notion clone with a Rattle backend ([demo](https://ranotion.blog.do)), compiled with this toolchain.
- Learn Rattle in Chinese: [Rattle 中文教程](https://www.kehan.cc/8019.html).

---

## 中文

**一条 `docker run` 就能编译 Rattle。** 这是 [Rattle](https://github.com/anthropics/rattle) 编译器的非官方 Docker 镜像（Rattle 是 Anthropic 推出的可验证、类 Rust 编程语言）。不用自举 4–6 小时、不用 32 GB 内存，**任何能跑 Docker 的系统**（Linux、Windows、Intel Mac）都能编译 Rattle。

```sh
printf 'fn main() {\n    println!("Hello from Rattle!");\n}\n' > hello.rs
docker run --rm -v "$PWD":/src ghcr.io/nwnuyhs/rattle rattle-run hello.rs
```

| 标签 | 大小 | 用途 |
|---|---|---|
| `latest`、`slim` | 约 200 MB | 编译器 + 预编译标准库，`rattle-run` 不做证明的快速编译，小程序约 0.1 秒 |
| `full` | 约 4 GB | 完整工具链，支持 `rattle-run --proved` 检查证明 |

常用命令：

```sh
docker run --rm -v "$PWD":/src ghcr.io/nwnuyhs/rattle rattle-run --release -o app .          # 编译并运行
docker run --rm -v "$PWD":/src ghcr.io/nwnuyhs/rattle rattle-run --build-only -o app main.rs   # 只编译
docker run --rm -v "$PWD":/src ghcr.io/nwnuyhs/rattle:full rattle-run --proved main.rt       # 检查证明
```

**可信度：** 工具链来自 [rattleup](https://github.com/mikamika06/rattleup) 基于官方 commit `3237c1496` 的预编译版。镜像在 GitHub Actions 公开构建，构建时校验压缩包哈希、每个文件的 `SHA256SUMS`，以及编译器 `bin/rattle` 的 SHA-256（`f33002fb…47e0`）。这个哈希与多位开发者在 [anthropics/rattle#13](https://github.com/anthropics/rattle/issues/13) 中各自从源码自举的结果完全一致（Rattle 的自举可复现）。

**说明：** 非官方，与 Anthropic 无关。Rattle 是研究预览版，未经安全审计。不加 `--proved` 时跳过证明，Rattle 对这种构建不做保证。只支持 x86-64（需 AVX2）。

入门教程：[Rattle 中文教程](https://www.kehan.cc/8019.html)。

## License

Apache-2.0. Rattle is © Anthropic PBC under Apache-2.0, and the toolchain's third-party notices are in `/opt/rattle/notices` in the image.
