# 打包说明

`packaging/` 只负责生成本地可上传的发布资产，不创建 GitHub 仓库、tag 或 Release；GitHub 元数据与发布文案见 [`releases/README.md`](../releases/README.md)。

## 目录与产物

```text
packaging/
└── build-release.sh          # 构建二进制包 / 源码包并生成 SHA256SUMS.txt
releases/
├── README.md                 # GitHub 简介、Topics、Release 标题与手动发布命令
├── v1.0.0.md                 # Release notes
└── v1.0.0.json               # 机器可读元数据
dist/                         # 生成的发布资产（.gitignore 忽略）
└── v1.0.0/
    ├── ymi-v1.0.0-macos-arm64.tar.gz
    ├── ymi-v1.0.0-macos-x64.tar.gz
    ├── ymi-v1.0.0-source.tar.gz
    └── SHA256SUMS.txt
```

每个二进制归档的顶层目录为 `ymi-v<version>-<label>/`，包含：

- `ymi`（Windows 为 `ymi.exe`）
- `README.md`
- `LICENSE`

源码包使用 `git archive HEAD` 生成，顶层目录为 `ymi-v<version>/`，包含完整的 `src/`、`docs/`、`fixtures/`、`releases/`、`packaging/`、`package.blood`、`package.lock` 等（不包含未提交改动与 `dist/`）。

## 构建命令

版本号读取自 `src/cli_output.blood` 的 `APP_VERSION`；打包前请同步 `package.blood` 的 `version`。

```sh
# 当前主机（本机 macOS arm64 -> macos-arm64）
packaging/build-release.sh

# 交叉构建 macOS Intel（本机可链接）
packaging/build-release.sh --target x86_64-apple-darwin --label macos-x64

# 单独生成 / 重新生成源码包（提交后执行）
packaging/build-release.sh --source
```

本机当前环境需要已安装 Blood 0.0.25 工具链（`~/.blood/toolchains/v0.0.25`）：

```sh
./blood --version          # 应输出 blood 0.0.25
packaging/build-release.sh
```

`build-release.sh` 通过根目录 `./blood` 护栏脚本调用编译器，始终使用 Blood 0.0.25，无需设置 `BLOOD_TOOLCHAIN=local`。

Linux / Windows 目标：

- 在 Linux 主机上运行 `packaging/build-release.sh`（自动识别 `linux-x64` 或 `linux-arm64`）。
- 交叉构建 Linux 需配置 GNU 链接器与 glibc sysroot，例如：
  `packaging/build-release.sh --target x86_64-unknown-linux-gnu --label linux-x64`。
- 在带 MSVC `link.exe` / Windows SDK 的环境或 Windows 主机上：
  `packaging/build-release.sh --target x86_64-pc-windows-msvc --label windows-x64`（生成 `.zip`，需要 `zip` 命令）。
- 当前 macOS 本机只生成了可链接的 `macos-arm64`、`macos-x64` 与源码包；Linux/Windows 目标通过代码生成但本机缺少目标链接器/SDK，未伪造二进制资产。Blood 0.0.25 的 Windows 支持为实验性。

## 校验与上传

- `build-release.sh` 每次都会根据 `dist/v<version>/ymi-v<version>-*.tar.gz|zip` 重新生成 `SHA256SUMS.txt`。
- 验证：`cd dist/v1.0.0 && shasum -a 256 -c SHA256SUMS.txt`（Linux 用 `sha256sum -c`）。
- 上传到 GitHub Release 的资产与命令见 [`releases/README.md`](../releases/README.md)；不在脚本中执行任何网络或 GitHub 操作。
- `dist/` 已被 `.gitignore` 忽略，不提交构建产物。
