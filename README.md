# ymi_blood

**ymi** 是一个用 [Blood](https://blood-lang.org) **0.0.25** 编写的终端图片查看器：既能像 chafa 一样把图片直接流式输出到终端，也能进入全屏 TUI，用 yazi 风格的三栏弹窗选择图片，再在页面内预览和编辑视图。

主显示协议是 **Kitty 图形协议**，同时实现了 iTerm2 内联图片、Sixel、真彩半块字符、256 色半块、16 色半块和 ASCII 字符七种回退；界面、帮助、信息与错误提示支持**中文 / English 双语**。配置保存在 `~/.config/ym/ymi/config.toml`（旧版单文件会自动迁移），渲染缓存保存在 `~/Pictures/ymi`。

![Kitty 图形查看器](docs/screenshots/viewer-kitty.png)

## 亮点

- **Kitty 图形协议**：直接发送原始 RGBA（`f=32`）并按 4096 字符分块；使用双缓冲图像编号（主图 `42001` / `42011`，选图预览 `42003` / `42013`），**先完整发送新图层，再删除旧图层**，切换图片和移动选图预览时不再出现“先删后发”的空白屏闪。
- **高清渲染**：主预览按终端真实像素尺寸渲染并做最高 3× 超采样盒式降采样；选图弹窗的缩略图通过第二个 Kitty 图层（最高 4× 超采样）绘制原生像素缩略图。按 `o` 打开弹窗时底层主图**保持全分辨率、原样保留且不重传**，只发送选图预览层；字符回退也统一超采样取色。
- **完整回退链**：`kitty → iterm → sixel → half → c256 → c16 → ascii`，由终端能力探测、环境提示和色深自动决定；可用 `--protocol` / `-p`、`-f/--format`、`YMI_PROTOCOL` 强制指定。
- **流式输出与 chafa 别名兼容**：`ymi <图片>` 直接输出适配终端像素尺寸的图片并退出；支持 `-f kitty`、`-c full|256|16|none`、`--fit-width`、`--align center|left|right`、`-s 60x24`、`--left`，可直接替代 `chafa -f kitty -c full --fit-width --align center`。
- **交互式 TUI**：全屏查看器 + 三栏选图弹窗；弹窗带上级目录、当前目录、高清缩略图与元数据预览；支持实时筛选、翻页、滚动条与鼠标单击/双击打开；弹窗切换不重传主图，方向键切换图片与选图预览均采用双缓冲无闪更新。
- **图片查看器功能**：水平/垂直镜像、90° 步进与 15° 步进旋转（可绕满 360°）、缩放（0.25×–16×，相对适应窗口）、水平与垂直平移、适应窗口、重置全部、上一张/下一张。鼠标支持滚轮缩放、拖动平移、弹窗点击与双击打开。
- **中英双语与设置界面**：查看器按 `s` 打开设置（帮助弹窗内也可按 `s`；选图弹窗因字母用于筛选，使用 `Ctrl+S`），即时切换中文 / English，并配置缓存保存时间、缓存上限、自动清理周期与**配置目录**；改动立即保存。命令行可用 `ymi language [zh|en]`（别名 `ymi lang`）查看或切换语言。
- **配置目录与 yazi 目录弹窗**：默认配置为 `~/.config/ym/ymi/config.toml`；设置中的“配置目录”一行按 `Enter` 打开与选图相同的 yazi 三栏目录弹窗，导航到目标目录后按 `Space` 即可把现有 `config.toml` 连同全部配置迁移过去，并在 `~/.config/ym/ymi/.config_dir` 记录自定义目录。目标已有其他 `config.toml` 时会拒绝覆盖（保护旧 ymp 等配置）。旧版 `~/.config/ym/ymi` 单文件会在首次运行时自动迁移为目录中的 `config.toml`，保留原值。
- **磁盘渲染缓存**：把超采样后的最终 RGBA 像素帧写入 `~/Pictures/ymi/*.ymc`，按源图身份、变换、目标像素尺寸与渲染参数生成缓存键；默认保存 7 天、总量上限 256 MB、每 24 小时自动清理，均可在设置中调整。缓存命中时跳过重采样与超采样并刷新最近使用时间。
- **纯 Blood 0.0.25 实现**：只依赖 v0.0.25 官方包（`terminal`、`image`、`ui.tokens`，以及传递依赖 `ansi`），不引入其他语言运行时库。路径处理改用 `std.path` 的宿主平台规则，HOME 解析兼容 `HOME`、`USERPROFILE` 与 `HOMEDRIVE+HOMEPATH`。
- **双语样式化输出**：`-v` 为两行小型版本说明，`--version` 为带大字徽标的详细卡片；颜色、粗细、层级与符号（`◆ ▸ ▌ │ ·`）区分明确。

## 界面预览

| 三栏选图弹窗（输入即筛选，Kitty 高清缩略图） | 查看器中按 `o`（120×36：底层主图保持全分辨率与亮度，预览窗格为独立图层） |
|---|---|
| ![选图弹窗](docs/screenshots/picker.png) | ![查看器上打开弹窗](docs/screenshots/picker-over-viewer.png) |
| **旋转 + 水平镜像 + 缩放 + 平移** | **半块真彩回退（透明棋盘格）** |
| ![变换后的查看器](docs/screenshots/viewer-transform.png) | ![半块回退](docs/screenshots/fallback-half.png) |
| **设置弹窗（中文，含配置目录行）** | **Settings（English）** |
| ![设置](docs/screenshots/settings.png) | ![English settings](docs/screenshots/settings-en.png) |
| **配置目录选择（与选图相同的 yazi 弹窗）** | **按键说明弹窗** |
| ![配置目录选择](docs/screenshots/config-dir.png) | ![按键说明](docs/screenshots/help.png) |
| **80×24 两栏弹窗** | |
| ![80x24 选图弹窗](docs/screenshots/picker-80x24.png) | |

> 截图由仓库内测试夹具经 PTY 实机输出，再由独立的终端仿真渲染脚本转绘（Menlo + Hiragino Sans GB 字体）；该渲染脚本模拟了 Kitty `z-index`、透明默认背景单元格、多图层叠加与文本滚动区域。真实终端以本机字体和单元格像素为准。

## 快速开始

要求：macOS 15+ Apple Silicon 或 Linux x86-64/arm64，Blood **0.0.25**，Clang 16+。以下命令假设 `blood` 在 `PATH` 中（本工作区可用 `~/.blood/bin/blood` 或 `blood-0.0.25-macos-arm64/blood`）。跨平台现状见[跨平台与交叉编译](#跨平台与交叉编译)。

```sh
# 构建（产物在项目根目录 ./ymi，已被 .gitignore 忽略）
blood pkg fetch                 # 首次或缓存缺失时拉取锁定依赖
blood build ymi_blood.main -o ymi

# 直接运行
./ymi                             # 打开 TUI，在当前目录弹出选图弹窗
./ymi fixtures                    # 在指定目录打开选图弹窗
./ymi fixtures/sunset.png         # 流式输出（类似 chafa）
./ymi -f kitty -c full --fit-width --align center fixtures/sunset.png   # chafa 别名兼容写法
./ymi fixtures/sunset.png -i      # 直接在 TUI 查看器中打开图片（按 s 打开设置）
./ymi view fixtures/sunset.png    # 同上
./ymi info fixtures/photo.jpg     # 图片信息卡片
./ymi language                    # 查看当前语言与配置文件路径
./ymi language en                 # 切换为 English 并写入配置
./ymi --help                      # 当前语言下的帮助
```

### 版本锁定

- `package.blood` 写入 `toolchain: "0.0.25"`。
- `package.lock` 将 `terminal`、`image`、`ui.tokens` 锁定到 `v0.0.25`（提交 `427981f4d5a53da52eaa1f70b75170bd23c2de46`），传递依赖 `ansi` 同样来自该提交。
- 实现与验证只使用 0.0.25 编译器及 v0.0.25 包源码；没有使用工作区 `blood-dev` 中面向 0.0.26 预发布的文档或 API（例如 `tui.Color`、新的 `tui` 能力要求等）。
- 编译器与官方包需要网络的部分仅在 `blood pkg fetch` / 首次构建时发生；锁定后的依赖缓存在 `~/.cache/blood` 或 `$BLOOD_PKG_CACHE`。

## 命令行

```text
ymi [选项] <图片>          流式输出图片（类似 chafa）
ymi -f kitty -c full --fit-width --align center <图片>   chafa 风格调用
ymi                      打开交互式 TUI 选图弹窗
ymi <目录>                在指定目录打开选图弹窗
ymi view [选项] [路径]    进入 TUI 查看器（图片或目录）
ymi info <图片>           查看图片信息
ymi language [zh|en]     查看或切换界面语言（写入配置；别名 lang）
ymi lang [zh|en]         同上
ymi -v | --version       简短 / 详细版本信息
ymi -h | --help          显示本帮助
```

| 选项 | 说明 |
|---|---|
| `-p, --protocol <协议>` | `auto`（默认）、`kitty`、`iterm`、`sixel`、`half`、`c256`、`c16`、`ascii` |
| `-f, --format <格式>` | chafa 兼容：`auto`、`kitty`、`iterm`、`sixels`/`sixel`、`symbols`（字符画）、`half`、`c256`、`c16`、`ascii` |
| `-c, --colors <模式>` | chafa 兼容：`full`（24 位真彩）、`256`/`240`、`16`/`16/8`/`8`、`none`/`2`、`auto`；配合 `-f symbols` 或单独使用决定字符协议 |
| `-s, --size <宽x高>` | 流式输出最大单元格尺寸，如 `60x24`、`80`、`x30` |
| `--fit-width` | 流式输出按终端宽度铺满，高度按比例计算并允许超出窗口（chafa 兼容） |
| `--align <对齐>` | `center`（默认）、`left`、`right`，或 `top,left`、`mid,mid`、`bottom,right` 等组合（chafa 兼容） |
| `--left` | 等同 `--align left`（兼容旧用法） |
| `-i, --tui` | 对图片文件直接进入 TUI 查看器 |
| `--plain` / `--no-color` | 版本、帮助、信息与错误输出使用纯文本；不改变图片本身协议 |
| `--` | 结束选项解析（用于以 `-` 开头的文件名） |

短选项也接受 `-f=kitty`、`-c=full`、`-p=kitty` 这类写法。环境变量：`YMI_PROTOCOL` 指定默认协议（命令行显式给出协议/格式或非 `full` 的字符模式时优先，不再读取）；`YMI_PLAIN=1` 等同 `--plain`。交互/流式显示仍读取 `NO_COLOR`、`TERM`、`COLORTERM`、`TERM_PROGRAM` 等终端能力环境。语言按配置读取，不会读取 `LANG` 作为界面语言。

常用组合：

```sh
./ymi -f kitty -c full --fit-width --align center 图片.png   # 全宽 Kitty 高清图
./ymi -f sixels -c 256 --fit-width --align center 图片.png   # Sixel 字符终端
./ymi -f symbols -c 256 图片.png                            # 256 色半块字符画
./ymi -f symbols -c none 图片.png                           # 纯 ASCII 色阶
./ymi -c 16 图片.png                                        # 直接推导为 16 色半块
./ymi language en && ./ymi --help                           # 切换语言后查看英文帮助
```

## 语言、配置与设置

### 配置目录、文件名与自动迁移

- 默认配置目录：`~/.config/ym/ymi/`（按宿主平台路径规则拼接；`$HOME` 为空时退化为相对路径）。
- 默认配置文件：`~/.config/ym/ymi/config.toml`（与旧 Rust 项目的 `~/.config/ym/ymp/config.toml` 布局一致；旧 ymp 文件不会被读取或改动）。
- **旧版单文件迁移**：如果仍存在上一版 ymi 创建的 `~/.config/ym/ymi` **普通文件**，首次运行会在读取配置前把内容迁移为 `~/.config/ym/ymi/config.toml`，删除旧单文件并保留全部已有数值；写入失败时会尝试恢复旧文件。
- **自定义配置目录**：在设置中按 `Enter` 选择新的目录后，现有 `config.toml` 会迁移到 `<新目录>/config.toml`，旧文件删除，引导文件 `~/.config/ym/ymi/.config_dir` 记录自定义目录；之后所有命令和 TUI 都从该目录读写。迁回默认目录时删除引导文件。
- **覆盖保护**：若目标目录已存在另一个 `config.toml`（例如误选 `~/.config/ym/ymp`），迁移会拒绝覆盖并留在目录选择弹窗中提示，当前配置不变。
- 文件采用简洁的 TOML 子集（`key = value`，支持字符串引号与注释）；不存在或非法字段回退到默认值，不阻止启动。首次切换语言或在设置中修改选项时会自动创建父目录并原子写入。

```toml
# ymi preferences
version = 1
language = "zh"
cache_ttl_hours = 168
cache_max_mb = 256
cache_cleanup_hours = 24
```

| 字段 | 含义 | 默认 | 0 的含义 |
|---|---|---|---|
| `language` | `zh` 中文 / `en` English | `zh` | - |
| `cache_ttl_hours` | 缓存文件保存时间，超时由清理任务删除 | `168`（7 天） | 永久保留 |
| `cache_max_mb` | `.ymc` 缓存总大小上限（单位 MiB） | `256` | 不限制 |
| `cache_cleanup_hours` | 自动清理周期（小时） | `24` | 关闭自动清理（仍可手动清理） |

### 设置界面

在查看器中按 `s`（帮助弹窗中也可按 `s`）打开设置；在选图弹窗中因为字母键用于筛选，使用 `Ctrl+S`。修改立即生效并写入当前配置文件：

- `↑ ↓` 选择设置项，`← →` 或 `Enter` / 空格切换当前项。
- **语言 / Language**：`中文` / `English`，切换后当前界面、设置弹窗、协议徽标、错误信息和底部提示立即更新。
- **缓存保存时间 / Cache retention**：1 小时、1 天、7 天、30 天、90 天、永久。
- **缓存上限 / Cache limit**：64 MB、128 MB、256 MB、512 MB、1 GB、不限制。
- **自动清理周期 / Auto cleanup**：1 小时、6 小时、12 小时、24 小时、7 天、关闭。
- **配置目录 / Config dir**：显示当前配置目录；选中该行按 `Enter` / `←` / `→` / 空格打开 yazi 目录弹窗。
- `c` 立即清空 `.ymc` 缓存（不删除目录中的其他文件），并在面板显示清理数量。
- `Esc` / `q` 关闭设置；若从选图弹窗进入设置，关闭后回到原选图弹窗，原目录、筛选与选中项保持不变。

面板同时显示当前生效的配置文件路径、缓存目录路径、缓存文件数量和总占用。

#### 配置目录选择弹窗（复用 yazi 风格选图弹窗）

从设置的“配置目录”一行进入后，复用同一套三栏 yazi 风格弹窗，只列出目录：

- `↑ ↓` 选择目录；`Enter` / `→` 进入选中的子目录；`←` / `Backspace` 返回上级；直接输入可筛选目录名。
- `Space` 选定**路径栏显示的当前目录**作为新的配置目录。
- `Esc`（筛选为空时）或 `Tab` 取消并返回设置。
- 迁移成功后返回设置并显示“配置已迁移到 …”；若写入失败或目标已有 `config.toml`，留在目录弹窗并显示错误提示。

命令行切换语言的输出示例如下：

```text
$ ./ymi language en
◆ UI language switched to English
  Saved to /Users/<name>/.config/ym/ymi/config.toml
$ ./ymi language
◆ Language  English
  Config  /Users/<name>/.config/ym/ymi/config.toml
```

### 磁盘渲染缓存

- 目录：`~/Pictures/ymi`（按 `$HOME` 与宿主路径规则拼接；`$HOME` 为空时为 `Pictures/ymi`）。ymi 只管理其中的 `*.ymc` 文件与 `.last_cleanup` 清理标记，不触碰其他文件。此位置不随配置目录迁移而改变。
- 内容：超采样降采样后的 **RGBA8 像素帧**。文件头为 16 字节（`YMIC` 魔数、格式版本、保留字节、宽、高），后接 `宽 × 高 × 4` 字节像素；不压缩，读写直接，适合频繁复用。
- 缓存键：格式版本、用途（`tui-main` / `tui-picker` / `tui-sixel` / `tui-iterm` / `stream`）、源文件路径、大小、纳秒修改时间、inode、源尺寸、`ViewTransform`、输出像素尺寸及背景/棋盘格/压暗/超采样参数，经 SHA-256 生成文件名。源图变化或视图参数变化会命中新的键。
- 覆盖范围：TUI 的 Kitty 主图与选图预览、iTerm2/Sixel 覆盖层，以及流式输出各协议的像素渲染（含字符回退缓冲）。TUI 的半块/ASCII 预览仍直接绘制到字符网格，不经磁盘缓存。
- 写入与命中：未命中时渲染并原子写入；命中时直接读取校验头部与尺寸，刷新修改时间后返回，跳过双线性重采样与超采样。单个缓存条目大于上限时不写入。
- 清理：`cache_max_mb` 在每次写入后按修改时间从旧到新淘汰；`cache_ttl_hours` 在启动、流式命令开始及 TUI 运行期间（约每分钟检查一次 marker）按周期执行，删除过期文件后再压到大小上限。`.last_cleanup` 记录上次清理的 Unix 秒时间，用于控制 `cache_cleanup_hours`；`0` 关闭自动清理。
- 设置中的 `c` 可随时手动清空；高像素密度终端或频繁旋转缩放会产生较大的 `.ymc`，请按磁盘空间调整保存时间与上限。

## 显示协议与自动回退

| 协议 | 方式 | 说明 |
|---|---|---|
| `kitty` | Kitty graphics APC，`a=T,f=32,t=d,q=2,C=1`（覆盖层带 `z`） | 主协议；TUI 中主图使用 `42001` / `42011` 双编号，选图预览使用 `42003` / `42013` 双编号，先发送新图层再删除旧图层；用 `DECSC`/`DECRC` 保护光标 |
| `iterm` | OSC 1337 `File=inline=1` | PNG 经 `std.enc` 的 base64 内联；TUI 中同样定位覆盖 |
| `sixel` | DCS Sixel | 6×6×6 色立方（216 色）+ 24 级灰阶，自动 RLE（单段上限 255） |
| `half` | 上半块 `▀` + 24 位前景/背景 | 真彩终端回退；透明区域显示棋盘格；对单元格缓冲超采样取色 |
| `c256` | 上半块 + `38;5;n` / `48;5;n` | 256 色终端回退；TUI 中由 `terminal` 编码器量化 |
| `c16` | 上半块 + ANSI 16 色 | 基础彩色终端回退 |
| `ascii` | 亮度色阶 ` .:-=+*#%@` | 单色终端兜底；也用于 `NO_COLOR` / Mono 终端 |

自动选择流程（0.0.25 `terminal.Caps` + 本项目扩展探测）：

1. 通过 `terminal.Host` 进入 raw 模式并获得终端尺寸；TUI 常驻宿主、流式模式短暂探测后恢复。
2. 额外发送 Kitty 图形查询（`i=31337,a=q`）和 Sixel/XTSMGRAPHICS 查询，并用 `Caps.apply_decoded` 处理 APC/DA1/DECRQM/XTVERSION 等应答。
3. 若 `resolve_image_protocol()` 给出 Kitty/Sixel 则采用；否则结合 `TERM` / `TERM_PROGRAM` / `KITTY_*` / `WEZTERM_*` / `GHOSTTY_*` / `LC_TERMINAL` 等提示，再按终端色深回退到 `half` / `c256` / `c16` / `ascii`。
4. 在 TUI 中如果能力应答较晚到达，主循环会重新评估协议并重新发送覆盖层，不会停留在临时回退。

`screen` / `zellij` 下 0.0.25 `terminal.Caps` 的自动策略会回退到字符块；tmux 自动策略同样回退到字符块。强制协议时不改写转义序列，需终端（或多路复用器）本身支持对应协议。

## TUI 操作

### 查看器

| 按键 / 鼠标 | 作用 |
|---|---|
| `↑ ↓ ← →`（`Shift` 加速）/ 鼠标拖动 | 平移图片；图片在对应方向超出视口时生效（放大或旋转使宽/高超过窗口即可左右/上下移动） |
| `+` `=` / `-` `_` / 滚轮 | 缩放（相对适应窗口 0.25×–16×） |
| `0` | 适应窗口（保留旋转与镜像） |
| `x` | 重置缩放、平移、旋转与镜像 |
| `r` / `R` | 顺时针 / 逆时针旋转 90° |
| `.` 或 `>` / `,` 或 `<` | 顺时针 / 逆时针旋转 15° |
| `m` / `M` | 水平镜像 / 垂直镜像 |
| `n` / `p` | 当前目录下一张 / 上一张图片（含错误图片，便于跳过损坏文件）；新图层发送完成后再移除旧图层 |
| `o` / `O` / `Tab` | 打开选图弹窗（定位到当前图片）；底层主图保持全分辨率高精度且不重传 |
| `s` | 打开设置弹窗（语言、缓存保存时间、上限、自动清理周期、配置目录） |
| `?` / `F1` | 按键说明弹窗（其中按 `s` 也可进入设置） |
| `q` / `Esc` / `Ctrl+C` | 退出 |

### 选图弹窗（yazi 风格）

- 列：`上级`（`..` 与同级目录，可点击跳转）、`当前目录`（文件夹 + 受支持图片，带格式徽标）、`预览`（Kitty 下为原生像素高清图层 + 透明棋盘格；回退协议下为超采样半块缩略图；下方显示名称/尺寸/格式/体积/修改时间）。窄屏自动收起上级或预览窗格：宽度 ≥ 86 列显示三栏，≥ 52 列显示两栏，否则仅显示列表。
- 导航：`↑ ↓`、`Home`、`End`、`PageUp`、`PageDown`；`→` / `Enter` 进入目录或打开图片；`←` / `Backspace` 在筛选为空时返回上级；`Esc` 清空筛选，再按关闭弹窗；`Ctrl+U` 清空筛选；`Ctrl+S` 打开设置（关闭设置后返回选图弹窗）。
- 筛选：直接输入任意字符实时筛选（忽略 ASCII 大小写，最多 48 字节）；顶边右侧显示筛选摘要，路径行右侧显示 `匹配数 / 总数 项`（英文界面为 `items`）。
- 鼠标：单击选中，再次单击（或 600 ms 内双击）打开；单击上级窗格中的目录跳转；单击预览窗格打开选中项；滚轮逐项浏览；点击弹窗外部关闭。
- 覆盖层与防屏闪：**Kitty 模式**下打开弹窗不删除也不重发主图层，底层主图保持原样全分辨率，弹窗与外框单元格覆盖其上；选图预览使用独立编号层（`42003` / `42013` 交替）。移动选中项时先向备用编号完整发送新缩略图，再删除旧缩略图；切到文件夹、损坏图片或无有效预览时仅删除旧预览层。主图切换（`n` / `p` / 选图打开）同样采用 `42001` / `42011` 交替的先发后删顺序。**Sixel/iTerm2/半块**等回退模式在弹窗打开时仍使用底层半块预览单元格。

### 设置弹窗与配置目录选择

- 入口：查看器 / 帮助中按 `s`，选图弹窗中按 `Ctrl+S`。可切换界面语言、缓存保存时间、缓存上限、自动清理周期，并选择配置目录。
- 操作：`↑ ↓` 选择，`← →` / `Enter` / 空格切换；`c` 立即清空 `.ymc` 缓存；`Esc` / `q` 关闭。在“配置目录”一行按 `Enter` 进入目录弹窗。
- 目录弹窗：与选图弹窗相同的三栏 yazi 布局，只显示目录；`↑ ↓` 选择、`Enter` 进入、`←` 返回上级、输入筛选；`Space` 选定路径栏当前目录并迁移配置，`Esc` / `Tab` 取消。
- 保存与迁移：每次改动立即原子写入当前配置文件；选择新目录会迁移 `config.toml`、更新 `.config_dir` 引导文件并显示迁移结果；目标已有 `config.toml` 时拒绝覆盖并留在目录弹窗。

### 终端尺寸

- 正常界面最低 `36 × 10`；更小时显示“终端窗口过小 / 请放大到至少 36 × 10”（英文界面显示对应英文）。
- 预览可用区随窗口缩放实时重算，旋转/缩放/平移状态保留，两个 Kitty 覆盖层在 `Event.Resize` 后自动按新尺寸重传。
- 字符单元格的像素尺寸优先取终端 `ws_xpixel/ws_ypixel`，未知时按 `10 × 20` 近似。

## 跨平台与交叉编译

Blood 0.0.25 与官方 `terminal` 包已经提供多平台宿主实现（macOS / Linux 走 POSIX，Windows 走 `kernel32` Console 后端）。本次对源码做了以下兼容处理：

- 路径拆分与拼接改用 `std.path` 的宿主规则（`std.path.file_name` / `parent` / `join` / `extension` / `is_abs` / `normalize`），不再假设 `/` 分隔符。
- 主目录检测顺序：`HOME` → `USERPROFILE` → `HOMEDRIVE + HOMEPATH`；`~` 展开同时接受 `~/` 与 `~\`，`home_short` 同时识别 `/` 与 `\`。
- 配置/缓存路径均由路径片段逐级拼接：默认配置 `<home>/.config/ym/ymi/config.toml`，缓存 `<home>/Pictures/ymi`；在 Unix 上分别是 `~/.config/ym/ymi/config.toml` 与 `~/Pictures/ymi`。
- 文件操作使用 `std.sys.Fs` 的跨平台 API（`lstat`、`read_text`、`write_atomic`、`rename`/`remove`、`make_dir_all`、`set_times`），时间使用 `std.sys.Clock.wall`。
- 终端显示仍依赖 ANSI/VT 与 Kitty/Sixel/iTerm2 协议；Windows 上需使用支持 VT 的终端（如 Windows Terminal）。

本机（macOS arm64）验证结果：

| 目标 | 结果 | 说明 |
|---|---|---|
| 原生 `arm64-apple-macosx` | 构建并运行验证 | 64 项测试、PTY 实测、`./ymi` 构建全部通过 |
| `x86_64-apple-darwin` | 构建成功 | `blood build ymi_blood.main --target x86_64-apple-darwin -o ...` 生成可执行文件（未做运行时测试） |
| `x86_64-unknown-linux-gnu` | 代码生成通过，链接失败 | 本机 macOS `ld` 无法识别 GNU 选项；缺少 Linux 交叉链接器/sysroot，非源码编译错误 |
| `x86_64-pc-windows-msvc` | 代码生成通过，链接失败 | 本机缺少 MSVC `link.exe` / Windows SDK；非源码编译错误 |
| `aarch64-unknown-linux-gnu`、Windows arm64 | 未验证 | Blood 编译器声明了对应目标，需相应交叉工具链；Blood 0.0.25 的 Windows 支持本身标记为实验性 |

因此 Blood 编译器支持 `blood build --target TRIPLE`，但**跨平台实际发行仍需在目标平台或配置对应交叉链接器/SDK 后完成最终链接与运行验证**；源码层面已避免 POSIX 路径假设，Windows/Linux 运行时兼容性仍以目标平台实测为准。

## 实现结构

| 文件 | 职责 |
|---|---|
| `main.blood` | 提供宿主服务并调用 CLI 主流程 |
| `cli.blood` | 参数解析（含 chafa 兼容参数）、`info` 卡片、路径与修改时间、语言命令、入口分发 |
| `cli_output.blood` | 中英错误/提示、`-v`/`--version` 卡片、双语帮助文本 |
| `i18n.blood` | `Lang` 枚举、语言解析与选择、加载/选图错误文本、协议徽标、配置目录/文件名/引导文件与缓存默认路径、时长文本 |
| `config.blood` | `Config` 结构、TOML 子集解析/原子保存、旧单文件自动迁移、自定义配置目录记忆与迁移（含覆盖保护）、设置预设与循环切换 |
| `cache.blood` | `.ymc` RGBA 缓存读写、缓存键、带缓存渲染、体积上限/过期清理、自动清理 marker |
| `text_util.blood` | 宿主路径拆分/拼接、`home_dir` 与 `~` 展开、显示宽度截断、扩展名、体积、大小写与工具函数 |
| `theme.blood` | 24 位调色板、压暗、终端单元格样式与 CLI ANSI 着色 |
| `image_ops.blood` | `ViewTransform`；旋转包围盒、适应比例、像素坐标系平移约束、双线性重采样、`render_pixels_hq` 超采样/盒式降采样、棋盘格/透明合成 |
| `protocols.blood` | 协议枚举与自动选择；Kitty（`z-index`、双缓冲图层编号）、iTerm2、Sixel 编码器；半块/ASCII 网格与流式输出 |
| `stream.blood` | 图片加载、终端尺寸探测、`--fit-width`/对齐排版、流式高清输出与缓存复用 |
| `picker.blood` | 目录枚举、筛选视图、选中项、滚动窗口、缩略图与元数据加载、仅目录模式（`only_dirs`） |
| `tui_draw.blood` | 查看器页面、页脚、三栏选图弹窗、设置弹窗、配置目录弹窗、按键说明的内存光栅绘制；`picker_thumb_rect` / `settings_layout` 几何定义 |
| `tui_app.blood` | `App` 状态、按键/鼠标状态机、设置调整与保存、配置目录选择与迁移、`Host` + `Screen` 事件循环、双缓冲 Kitty 覆盖层同步、定期自动清理 |
| `image_ops_tests.blood` `protocols_tests.blood` `cli_tests.blood` `tui_tests.blood` `feature_tests.blood` | 64 个单元/内存帧测试 |
| `fixtures/` | 演示与测试图片（PNG/JPEG/GIF/WebP/BMP/QOI/PPM、透明图与损坏文件） |
| `docs/screenshots/` | 由 PTY 输出渲染的演示截图 |

### 关键设计

- **视图模型**：`ViewTransform { zoom, rotation(0..359), mirror_h, mirror_v, pan_x, pan_y }`；`zoom` 相对“适应窗口”为 1；平移用输出尺寸比例保存。`app_avail_px` 把可用区域换算成 `宽×cell_w × 高×cell_h` 像素后再交给 `clamp_view`/`pan_view`/`zoom_view`，与 `render_pixels` 使用同一坐标系——修复了此前用单元格宽高直接当像素用、导致水平方向被错误钳制为 0 的平移失效问题。
- **高清重采样**：`render_pixels` 对每个目标像素做逆旋转 → 去镜像 → 缩放到源坐标，取 4 邻域双线性样本（预乘 alpha）合成到棋盘格或纯色背景；`render_pixels_hq` 以 `ss×ss` 超采样调用它，再按 `ss×ss` 盒式平均降采样到目标像素，`hq_ss` 在子像素预算内自动选择最大倍数。主预览最多 3×（预算 4,000,000 子像素），选图预览最多 4×（预算 2,500,000），字符块回退最多 4×，流式 Kitty/iTerm2 最多 2×（预算 5,000,000）。TUI 主图不再因弹窗开关压暗或重传，`dim` 固定为 1.0。
- **原生像素目标**：覆盖层与流式 Kitty/iTerm2/Sixel 先按终端单元格像素尺寸取 `avail.w×cell_w × avail.h×cell_h` 作为输出尺寸，再仅以 4,000,000/2,000,000/8,000,000/2,000,000 像素作为防止异常大终端耗尽内存的安全上限；常规 100×30、120×36 终端（10×20 近似单元格）都是逐像素 1:1 渲染。
- **TUI 渲染**：`terminal.Screen` 保存双缓冲网格与差异编码器；每帧重绘到 `u.grid`，由 `u.present(rev)` 输出变化单元格，`Host.show` 负责模式、同步输出与写入；覆盖层字节随后直接 `Host.write`。Kitty 主预览区域的单元格用 `terminal.default_style()` 清成透明默认背景，使低于所有非默认背景的底层图层可透出，而弹窗单元格用不透明底色自然遮挡。
- **双缓冲覆盖层与防屏闪**：`overlay_key` 仅在图片加载、变换、终端尺寸/协议变化时递增；打开/关闭选图、帮助或设置弹窗不再改变主图层键，因此不会重传主图。`picker_overlay_key` 在弹窗选中项、筛选、目录及弹窗切换时递增。Kitty 每层维护当前激活编号：更新时向备用编号（主图 `42001↔42011`，预览 `42003↔42013`）完整发送新图层，随后才删除旧编号；切换为无预览项时直接删除当前预览层。退出前按激活编号清理。
- **配置与迁移**：`Config` 字段为 `lang`、`cache_ttl_secs`、`cache_max_bytes`、`cache_cleanup_secs`，以 TOML 子集保存。`resolve_config_file` 先检查默认路径是否为旧版单文件（`path_is_file`），是则读取、删除、创建目录并写入 `config.toml`，失败时恢复旧文件；随后读取默认目录下的 `.config_dir` 引导文件决定当前配置目录。`migrate_config_dir` 先检查目标 `config.toml` 是否已被其他配置占用，保存新文件并原子写入/删除引导文件，任一步失败则回滚新文件。设置选择目录时临时交换 `picker` 与 `saved_picker` 状态，取消/完成后恢复原选图弹窗状态。
- **双语与缓存**：`tr(lang, zh, en)` 在各界面/CLI 调用点选择双语文本。`cache_file_for` 汇总源图身份与渲染参数生成 SHA-256 文件名；`render_cached` 先尝试读取 `YMIC`+宽高+RGBA8 缓存，命中则刷新 mtime，否则调用 `render_pixels_hq` 并原子写回。`cache_store_rgba` 写入后立即按大小上限淘汰最旧文件；`cache_auto_clean` 用 `.last_cleanup` marker 控制周期清理。
- **chafa 兼容**：`-f/--format`、`-c/--colors` 与旧的 `-p/--protocol` 合并为 `resolved_protocol`；`-f symbols` 按 `-c` 选择 `half/c256/c16/ascii`；`--fit-width` 用 `fit_cells_width` 按最大宽度铺满并允许行数超出窗口；`--align` 支持水平与逗号组合，`--left` 保留为旧别名。
- **Sixel**：颜色映射为 6×6×6 色立方 + 24 级灰阶；按 6 行色带逐颜色层输出，用 `$` 回车、`-` 换带；RLE 写作 `!<次数><字符>`，单段最多 255 并在 2 次以上重复时启用。
- **PNG**：仅 iTerm2 覆盖/流式与测试需要 PNG 时调用 v0.0.25 `image.png_encode`；Kitty 路径不经过 PNG 编码。

## 测试与验证

```sh
blood check
blood test
blood lint
```

`blood test` 的结果为 **64 项全部通过**（0 失败、0 拒绝）：

- `image_ops_tests.blood`（17）：旋转归一化/外接矩形/适应比例、平移限制、宽图水平平移回归（像素坐标系）、恒等/镜像/90°/360° 旋转、任意角度、透明合成与压暗、缓冲预算、亮度色阶、超采样倍数与盒式降采样。
- `protocols_tests.blood`（15）：协议解析与自动选择、Kitty 删除/单块/分块/覆盖层头与 `z-index`/双编号、iTerm2 序列、Sixel 量化/多色带/长游程 RLE、16 色映射、半块/256/16/ASCII 输出、PNG 内联负载回读。
- `cli_tests.blood`（12）：尺寸解析、参数解析与错误分类、chafa 兼容参数解析（`-f`/`-c`/`--fit-width`/`--align`）、文本/路径/工具函数、版本与帮助文本、流式全部协议字节结构、尺寸适配、按宽适配与左右对齐、筛选与滚动窗口、目录排序比较、英文帮助与 `language` 命令解析。
- `tui_tests.blood`（13）：空状态、半块图像帧、图形覆盖层（含弹窗打开时的透明底层让位）、错误页、三栏弹窗与筛选摘要、窄屏自适应、按键说明开合、极小终端提示、调色板与属性、选图弹窗高分预览几何、设置弹窗中英双语与缓存信息、错误信息语言切换、配置目录设置行与 yazi 目录弹窗。
- `feature_tests.blood`（7）：双语解析/文本/路径与预设、配置文件保存/读取/非法值回退、磁盘缓存读写/大小淘汰/过期清理/自动清理 marker/损坏缓存拒绝/缓存键变化、设置项调整并立即保存配置、旧版单文件配置自动迁移并保留数值、配置目录迁移/位置记忆/覆盖保护、设置中通过 yazi 目录弹窗迁移配置并恢复原选图弹窗状态。

端到端验证（通过临时 PTY 驱动脚本完成，脚本不随仓库提交）：

- 在 100×30、80×24、60×18、120×36 终端中分别运行查看器与选图弹窗，检查 Kitty 覆盖层帧、弹窗三栏/两栏/单栏切换和缩放窗口后的重传。
- 验证放大后的左右方向键与鼠标拖动平移：像素坐标回归测试与 PTY 截图差分均确认水平平移生效（在图像宽度超出视口后左右移动改变画面）。
- 验证 100×30 下主图层 APC 控制串为 `s=960,v=440,c=96,r=22,i=42001,...z=-1073741825`、选图预览为 `s=350,v=320,c=35,r=16,i=42003`；在 120×36 下同时存在两个图层，打开/移动/关闭弹窗时按 `overlay_key` / `picker_overlay_key` 独立更新。
- 验证防屏闪顺序：打开设置、打开/关闭选图弹窗时输出中没有主图发送或删除序列；选图预览移动发出“先 `TX` 新编号、后 `DEL` 旧编号”（`42003` → `42013`）；`n` / `p` 切换主图发出“先 `TX` 备用编号、后 `DEL` 当前编号”（`42001` ↔ `42011`）。
- 在 PTY 中按 `s` 打开设置，切换语言后界面即时变为英文、配置文件写入 `language = "en"`；调整缓存上限和自动清理周期后配置即时落盘；按 `c` 清空缓存后显示删除数量与 0 占用；在选图弹窗中验证 `Ctrl+S` 往返。
- 验证旧版单文件自动迁移：在临时 `$HOME` 写入 `language=en`、`cache_ttl_hours=720`、`cache_max_mb=1024`、`cache_cleanup_hours=168`，执行 `./ymi language` 后生成 `config.toml` 且数值完全保留；真实 `$HOME` 下已执行迁移，原 `~/.config/ym/ymi` 单文件转换为 `~/.config/ym/ymi/config.toml`，`~/.config/ym/ymp/config.toml` 保持不动。
- 验证 yazi 配置目录弹窗：在 PTY 中按 `s` → 移动到“配置目录” → `Enter` → `←` → `Enter` 进入目标目录 → `Space` 确认，生成目标 `config.toml`、更新 `~/.config/ym/ymi/.config_dir` 并删除旧配置；之后 `./ymi language` 读取到新路径；取消路径与原选图弹窗状态恢复均通过测试。
- 用临时 `$HOME` 验证 `./ymi language en` / `zh` 写入配置文件，后续 `--help`、`info`、错误提示均为对应语言；真实 `$HOME` 下查询显示默认配置路径 `/Users/<name>/.config/ym/ymi/config.toml`。
- 在临时 `$HOME` 下执行两次相同的流式 Kitty 命令，确认 `~/Pictures/ymi/*.ymc` 落盘且两次输出 SHA-256 完全一致；缓存文件大小等于 `16 + 800 × 500 × 4` 字节。
- 模拟 Kitty 探测应答（`i=31337;OK`）、XTVERSION、DA1/Sixel 应答，验证自动协议选择；无应答的 256 色终端自动回退到半块，`NO_COLOR` 回退到 ASCII。
- 在 PTY 中执行 `ymi -f kitty -c full --fit-width --align center fixtures/sunset.png`：70×24 终端生成 `s=700,v=440,c=70,r=22` 的高清 Kitty 图像，逐像素与终端单元格对齐；`-f symbols -c 256|16|none` 分别产生 256 色半块、16 色半块与纯 ASCII。
- 模拟 SGR 鼠标事件：滚轮缩放、按住拖动平移、弹窗双击打开、目录进入；将 Kitty 负载解码回 RGBA 校验尺寸/列行，将流式 Sixel 用独立 Python 解码器还原为 PNG 校验，将 iTerm2 负载解码回 PNG 并校验签名。
- 交叉构建：macOS x86_64 目标成功；Linux x86_64 与 Windows x86_64 MSVC 目标代码生成通过，但本机缺少对应链接器/SDK，停在最终链接阶段（见[跨平台与交叉编译](#跨平台与交叉编译)）。
- 当前环境无法启动真实的 Kitty / iTerm2 / Sixel 图形窗口，因此**协议路径通过探测应答仿真、载荷回读、独立解码与支持 `z-index` 的终端仿真器验证**；真实终端上的细微字体或光标行为可能因终端实现而异。

## 已知限制

- 图片格式由 v0.0.25 `image` 包决定：PNG、JPEG、GIF（仅首帧）、WebP（仅首帧）、BMP、QOI、PPM；不含 HEIC/TIFF/AVIF/SVG/TGA。
- 不自动应用 EXIF 方向、ICC 色彩转换；GIF/WebP 动画只显示首帧。
- 解码在 UI 线程同步执行；很大的图片首次打开或弹窗移动选中项时可能有短暂停顿。
- 高清 Kitty 覆盖层直接发送原始 RGBA，流量明显高于压缩 PNG：100×30（10×20 像素单元格）每次变换约 2.3 MB，120×36 约 3.5 MB；在 Retina 等高像素密度终端会进一步增大，远程连接下可能感知延迟。切换图片仍需要传输新图层（但不再先删旧图造成空帧）；打开/关闭弹窗不重传主图。
- 弹窗打开时保留底层主图依赖 Kitty 对 `z` 小于 `INT32_MIN/2` 的规范实现；不实现负数 `z-index` 的兼容终端可能把主图显示在弹窗上方，此时建议改用字符回退协议。
- 非 Kitty 回退下，选图弹窗预览仍受字符单元格固有分辨率限制（半块 2 像素/格；已用超采样改善边缘与颜色）；TUI 字符回退绘制不写入磁盘缓存。
- `.ymc` 缓存是未压缩 RGBA8 像素帧，单条常见为 0.4–3.5 MB，缓存上限按总字节数约束；源图仅通过路径、大小、修改时间与 inode 识别，极端情况下内容替换但元数据完全不变不会失效。缓存目录不随配置目录迁移。
- 自动清理在启动、流式命令开始时及 TUI 运行期间约每分钟检查 marker 后执行；`c` 可随时手动清理。设置界面可编辑配置目录、缓存保存时间、上限与自动清理周期；命令行仅提供语言切换命令（配置项也可直接编辑 `config.toml`）。
- 自定义配置目录依赖默认目录下的 `.config_dir` 引导文件；如果手动删除该文件，程序会回到 `~/.config/ym/ymi/config.toml`，不会自动扫描其他目录。迁移到已有 `config.toml` 的目录会被拒绝以避免覆盖旧 ymp 配置。
- Sixel 使用固定 240 色调色板，会有可见色阶；iTerm2 覆盖层在切换到弹窗时依赖终端对单元格重绘的覆盖行为。
- 传统路径处理面向 POSIX 的假设已移除，但项目在 macOS arm64（Blood 0.0.25）上构建和测试；Linux 与 Windows 的最终交叉链接及运行时未实机验证。Blood 0.0.25 的 Windows 支持标记为实验性。
- `--plain` 仅影响文字命令样式；TUI 内配色保持完整主题。
- 选图弹窗的字母键用于实时筛选，因此弹窗内的设置快捷键为 `Ctrl+S`，不是单独的 `s`。

## Git 提交记录

项目根目录 `ymi_blood/` 是独立 Git 仓库，提交按功能拆分：

```sh
git log --oneline
```

- `初始化 ymi_blood：锁定 Blood 0.0.25 并实现图像变换核心`
- `实现显示协议与流式输出、中文彩色版本/帮助/信息命令`
- `实现 TUI 查看器、三栏选图弹窗、Kitty 覆盖层与内存帧测试`
- `修复 Sixel RLE 编码并打磨弹窗布局、提示栏与帮助文案`
- `补充中文 README、演示截图、许可证与项目说明`
- `修复水平平移并升级高清渲染、双 Kitty 图层与 chafa 兼容参数`
- `更新高清渲染与 chafa 兼容说明及演示截图`
- `新增中英双语、设置弹窗、磁盘缓存与无闪图层切换`
- `更新双语、配置缓存与防屏闪说明及截图`
- `配置目录迁移、TOML 配置与 yazi 目录选择弹窗`
- `更新配置迁移、跨平台兼容说明及截图`

## License

MIT（见 [LICENSE](LICENSE)）。Blood 0.0.25 及其官方包遵循各自仓库中的 MIT 许可。
