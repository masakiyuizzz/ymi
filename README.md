<div align="center">

<img src="docs/assets/blood.svg" alt="Blood" width="320">

# ymi

**用 Blood 0.0.25 编写的终端图片查看器。**

[宣传片](#宣传片) · [快速开始](#快速开始) · [文档](docs/README.md) · [配置与缓存](docs/configuration.md) · [跨平台](docs/cross-platform.md)

</div>

**ymi**（包名 `ymi_blood`）既能像 chafa 一样把图片直接流式输出到终端，也能进入全屏 TUI，用 yazi 风格的三栏弹窗选择图片，在页面内高清预览、旋转、镜像、缩放和平移。

主显示协议是 **Kitty 图形协议**，同时提供 iTerm2、Sixel、真彩半块、256 色半块、16 色半块与 ASCII 回退；界面、帮助、错误提示和设置支持**中文 / English 双语**。默认配置目录为 `~/.config/ym/ymi/`（内含 `config.toml`），默认渲染缓存目录为 `~/Pictures/ymi/`；两者都可在设置中通过同一套 yazi 目录弹窗自定义，并**整体移动整个 `ymi/` 目录**（包含其中的全部文件与子目录），而不是只移动单个文件。

## 宣传片

64.5 秒、1920×1080、30fps。画面由 HTML/CSS/GSAP 逐帧渲染，配乐与音效由代码合成，覆盖 Blood、ymi 的构建、TUI、七种协议与 66 项测试。

https://github.com/user-attachments/assets/e3de1c86-34fb-4177-99f6-40ebae544415

[<img src="docs/assets/ymi-code-video-poster.jpg" alt="ymi 代码宣传片封面" width="640">](https://github.com/user-attachments/assets/e3de1c86-34fb-4177-99f6-40ebae544415)

点击封面同样可以播放宣传片。

## 亮点

- **Kitty 高清与无屏闪**：直接发送原始 RGBA，主图和选图预览使用双缓冲编号（`42001`/`42011`、`42003`/`42013`），先完整发送新图层再删除旧图层；打开弹窗不重传底层主图，切换图片与预览不再出现空白帧。
- **七种显示协议与 chafa 兼容**：`kitty → iterm → sixel → half → c256 → c16 → ascii` 自动回退；支持 `-f kitty -c full --fit-width --align center` 等 chafa 风格参数。
- **完整 TUI 查看器**：平移、缩放（0.25×–16×）、90°/15° 旋转、水平/垂直镜像、适应窗口、重置、上一张/下一张；支持鼠标滚轮、拖动与双击。
- **中英双语与设置**：查看器中按 `s`（选图弹窗中 `Ctrl+S`）打开设置，即时切换中文/English，调整缓存保存时间、上限、自动清理周期，并可选择配置目录和缓存目录。
- **配置与缓存目录可整体迁移**：配置 `ymi/`（含 `config.toml` 及其他内容）与缓存 `ymi/`（含所有缓存与其他内容）都可通过 yazi 目录弹窗移动到新的父目录；位置由目录外的 `ymi.path` 引导文件记录，目标已有 `ymi/` 时拒绝覆盖。旧版 `~/.config/ym/ymi` 单文件自动迁移并保留数值，旧 ymp 配置不受影响。
- **纯 Blood 0.0.25 实现**：仅依赖 v0.0.25 官方包；源码集中在 `src/`，文档按主题拆分在 `docs/`，跨平台路径处理已改用宿主规则。

## 界面预览

| 查看器（100×30） | 查看器中按 `o` 打开选图弹窗（120×36） |
|---|---|
| ![Kitty 图形查看器](docs/assets/screenshots/viewer-kitty.png) | ![查看器上打开弹窗](docs/assets/screenshots/picker-over-viewer.png) |
| **设置弹窗（中文，含配置/缓存目录行）** | **目录选择（yazi 弹窗；配置/缓存共用）** |
| ![设置弹窗](docs/assets/screenshots/settings.png) | ![目录选择弹窗](docs/assets/screenshots/config-dir.png) |

更多截图（选图、变换、半块回退、按键说明、80×24 布局、English 设置）见 [docs/README.md](docs/README.md) 与 [docs/tui.md](docs/tui.md)。截图由 PTY 实机输出经终端仿真脚本转绘；真实终端以本机字体和单元格像素为准。

## 快速开始

要求：macOS 15+ Apple Silicon 或 Linux x86-64/arm64，Blood **0.0.25**，Clang 16+。跨平台现状见 [docs/cross-platform.md](docs/cross-platform.md)。

```sh
./blood pkg fetch               # 首次或缓存缺失时拉取锁定依赖
./blood build ymi_blood.main -o ymi

./ymi                             # 打开 TUI，在当前目录弹出选图弹窗
./ymi fixtures                    # 在指定目录打开选图弹窗
./ymi fixtures/sunset.png         # 流式输出（类似 chafa）
./ymi -f kitty -c full --fit-width --align center fixtures/sunset.png
./ymi view fixtures/sunset.png    # TUI 查看器（按 s 打开设置）
./ymi info fixtures/photo.jpg     # 图片信息卡片
./ymi language                    # 查看当前语言与配置文件路径
./ymi language en                 # 切换为 English 并写入配置
./ymi --help                      # 当前语言下的帮助
```

根目录的 [`blood`](blood) 是环境护栏脚本，固定 `BLOOD_TOOLCHAIN=0.0.25` 并直接调用 `~/.blood/toolchains/v0.0.25/blood`；请用它（或等价的 `BLOOD_TOOLCHAIN=0.0.25 blood ...`）执行所有 Blood 命令。安装 direnv 后，[`.envrc`](.envrc) 也会在本目录自动导出该变量。

### 版本锁定

- `package.blood` 写入 `toolchain: "0.0.25"` 与 `src: "src"`。
- `package.lock` 将 `terminal`、`image`、`ui.tokens` 锁定到 `v0.0.25`（提交 `427981f4d5a53da52eaa1f70b75170bd23c2de46`），传递依赖 `ansi` 同样来自该提交。
- 根目录 `./blood` 包装脚本与 `.envrc` 固定 `BLOOD_TOOLCHAIN=0.0.25`：即使本机默认工具链切到 0.0.26+，在 `ymi_blood` 内仍使用 0.0.25（0.0.26 的调度器不会自动降级执行更老的 `toolchain:` pin，必须由护栏或环境变量显式指定）。
- 锁定期间不要执行 `blood toolchain use`、`blood pkg update`、`blood rewrite --to` 或 `BLOOD_TOOLCHAIN=local`；不要修改 `package.blood` 的 `toolchain` 与 `package.lock` 的 `v0.0.25` 引用。
- 不引用 `blood-dev` 中 0.0.26 预发布 API；只参考其文档目录与文件组织方式。

## 文档

文档索引见 [docs/README.md](docs/README.md)：

| 页面 | 内容 |
| --- | --- |
| [usage.md](docs/usage.md) | 命令行、chafa 兼容、环境变量、协议与自动回退 |
| [configuration.md](docs/configuration.md) | `config.toml`、设置界面、配置/缓存目录迁移、磁盘渲染缓存 |
| [tui.md](docs/tui.md) | 查看器、选图弹窗、设置/目录弹窗、终端尺寸与防屏闪 |
| [architecture.md](docs/architecture.md) | `src/` 结构、渲染与缓存、双缓冲、路径与迁移实现 |
| [testing.md](docs/testing.md) | 66 项测试、PTY 实测与交叉构建检查 |
| [cross-platform.md](docs/cross-platform.md) | 跨平台兼容处理与交叉编译结果 |
| [limitations.md](docs/limitations.md) | 已知限制 |
| [history.md](docs/history.md) | Git 提交记录 |
| [releases/README.md](releases/README.md) | GitHub 简介、Topics、v1.0.0 Release Tag/Title、发布文案与手动发布命令 |
| [packaging/README.md](packaging/README.md) | 打包脚本、归档结构、校验与各平台构建说明 |

## 目录结构

```text
ymi_blood/
├── blood                        # 环境护栏：固定 Blood 0.0.25 运行命令
├── .envrc                       # direnv：导出 BLOOD_TOOLCHAIN=0.0.25
├── package.blood / package.lock
├── src/                         # Blood 源码与测试
├── fixtures/                    # 演示与测试图片
├── docs/
│   ├── README.md                # 文档索引
│   ├── assets/blood.svg         # Blood 标志图
│   ├── assets/ymi-code-video-poster.jpg # 宣传片封面
│   ├── assets/screenshots/      # 界面截图
│   └── *.md                     # 专题文档
├── releases/                    # GitHub 发布元数据与 v1.0.0 Release notes
├── packaging/                   # build-release.sh 打包脚本与说明
├── dist/                        # 本地生成的发布资产（.gitignore 忽略）
├── README.md
├── AGENTS.md
└── LICENSE
```

## 发布

当前版本 **v1.0.0（稳定版）**。GitHub 简介、Topics、Release Tag / Title、Release notes 与手动发布命令见 [releases/README.md](releases/README.md)；本地打包脚本、归档结构与校验说明见 [packaging/README.md](packaging/README.md)。

## License

MIT（见 [LICENSE](LICENSE)）。Blood 0.0.25 及其官方包遵循各自仓库中的 MIT 许可。
