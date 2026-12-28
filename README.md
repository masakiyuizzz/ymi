# ymi_blood

**ymi** 是一个用 [Blood](https://blood-lang.org) **0.0.25** 编写的终端图片查看器：既能像 chafa 一样把图片直接流式输出到终端，也能进入全屏 TUI，用 yazi 风格的三栏弹窗选择图片，再在页面内预览和编辑视图。

主显示协议是 **Kitty 图形协议**，同时实现了 iTerm2 内联图片、Sixel、真彩半块字符、256 色半块、16 色半块和 ASCII 字符七种回退；所有命令输出为简练中文，版本、帮助、信息命令带有颜色与字号层级差异。

![Kitty 图形查看器](docs/screenshots/viewer-kitty.png)

## 亮点

- **Kitty 图形协议**：直接发送原始 RGBA（`f=32`）并按 4096 字符分块；使用独立图像编号、旧图删除、光标保存/恢复与 `C=1` 不移动光标，支持缩放、平移、旋转、镜像后的实时重传。
- **完整回退链**：`kitty → iterm → sixel → half → c256 → c16 → ascii`，由终端能力探测、环境提示和色深自动决定；可用 `--protocol` / `YMI_PROTOCOL` 强制指定。
- **流式输出**：类似 chafa，`ymi <图片>` 直接输出适配终端像素尺寸的图片并退出；支持指定最大单元格尺寸、居中对齐或左对齐。
- **交互式 TUI**：全屏查看器 + 三栏选图弹窗；弹窗带上级目录、当前目录、缩略图与元数据预览；支持实时筛选、翻页、滚动条与鼠标单击/双击打开。
- **图片查看器功能**：水平/垂直镜像、90° 步进与 15° 步进旋转（可绕满 360°）、缩放（0.25×–16×，相对适应窗口）、平移、适应窗口、重置全部、上一张/下一张。鼠标支持滚轮缩放、拖动平移、弹窗点击与双击打开。
- **纯 Blood 0.0.25 实现**：只依赖 v0.0.25 官方包（`terminal`、`image`、`ui.tokens`，以及传递依赖 `ansi`），不引入其他语言运行时库。
- **中文样式化输出**：`-v` 为单行小型版本说明，`--version` 为带大字徽标的详细卡片；颜色、粗细、层级与符号（`◆ ▸ ▌ │ ·`）区分明确。

## 界面预览

| 三栏选图弹窗（输入即筛选） | 旋转 105° + 水平镜像 + 缩放 + 平移 |
|---|---|
| ![选图弹窗](docs/screenshots/picker.png) | ![变换后的查看器](docs/screenshots/viewer-transform.png) |
| **半块真彩回退（透明棋盘格）** | **按键说明弹窗** |
| ![半块回退](docs/screenshots/fallback-half.png) | ![按键说明](docs/screenshots/help.png) |

80×24 终端下弹窗自动收起上级窗格，只保留当前目录与预览：

![80x24 选图弹窗](docs/screenshots/picker-80x24.png)

> 截图由仓库内测试夹具经 PTY 实机输出，再由独立终端仿真渲染脚本转绘（Menlo + Hiragino Sans GB 字体）；真实终端以本机字体和单元格像素为准。

## 快速开始

要求：macOS 15+ Apple Silicon 或 Linux x86-64/arm64，Blood **0.0.25**，Clang 16+。以下命令假设 `blood` 在 `PATH` 中（本工作区可用 `~/.blood/bin/blood` 或 `blood-0.0.25-macos-arm64/blood`）。

```sh
# 构建（产物在项目根目录 ./ymi，已被 .gitignore 忽略）
blood pkg fetch                 # 首次或缓存缺失时拉取锁定依赖
blood build ymi_blood.main -o ymi

# 直接运行
./ymi                             # 打开 TUI，在当前目录弹出选图弹窗
./ymi fixtures                    # 在指定目录打开选图弹窗
./ymi fixtures/sunset.png         # 流式输出（类似 chafa）
./ymi fixtures/sunset.png -i      # 直接在 TUI 查看器中打开图片
./ymi view fixtures/sunset.png    # 同上
./ymi info fixtures/photo.jpg     # 中文图片信息卡片
./ymi -v                          # 简短版本
./ymi --version                   # 详细版本卡片
./ymi --help                      # 中文帮助
```

### 版本锁定

- `package.blood` 写入 `toolchain: "0.0.25"`。
- `package.lock` 将 `terminal`、`image`、`ui.tokens` 锁定到 `v0.0.25`（提交 `427981f4d5a53da52eaa1f70b75170bd23c2de46`），传递依赖 `ansi` 同样来自该提交。
- 实现与验证只使用 0.0.25 编译器及 v0.0.25 包源码；没有使用工作区 `blood-dev` 中面向 0.0.26 预发布的文档或 API（例如 `tui.Color`、新的 `tui` 能力要求等）。
- 编译器与官方包需要网络的部分仅在 `blood pkg fetch` / 首次构建时发生；锁定后的依赖缓存在 `~/.cache/blood` 或 `$BLOOD_PKG_CACHE`。

## 命令行

```text
ymi [选项] <图片>          流式输出图片（类似 chafa）
ymi                      打开交互式 TUI 选图弹窗
ymi <目录>                在指定目录打开选图弹窗
ymi view [选项] [路径]    进入 TUI 查看器（图片或目录）
ymi info <图片>           查看图片信息
ymi -v | --version       简短 / 详细版本信息
ymi -h | --help          显示本帮助
```

| 选项 | 说明 |
|---|---|
| `-p, --protocol <协议>` | `auto`（默认）、`kitty`、`iterm`、`sixel`、`half`、`c256`、`c16`、`ascii` |
| `-s, --size <宽x高>` | 流式输出最大单元格尺寸，如 `60x24`、`80`、`x30` |
| `-i, --tui` | 对图片文件直接进入 TUI 查看器 |
| `--left` | 流式输出左对齐（默认在当前终端宽度内居中） |
| `--plain` / `--no-color` | 版本、帮助、信息与错误输出使用纯文本；不改变图片本身协议 |
| `--` | 结束选项解析（用于以 `-` 开头的文件名） |

环境变量：`YMI_PROTOCOL` 指定默认协议（可被 `--protocol` 覆盖）；`YMI_PLAIN=1` 等同 `--plain`。交互/流式显示仍读取 `NO_COLOR`、`TERM`、`COLORTERM`、`TERM_PROGRAM` 等终端能力环境。

## 显示协议与自动回退

| 协议 | 方式 | 说明 |
|---|---|---|
| `kitty` | Kitty graphics APC，`a=T,f=32,t=d,q=2,C=1` | 主协议；TUI 中作为覆盖层，先删旧图再发送，并用 `DECSC`/`DECRC` 保护光标 |
| `iterm` | OSC 1337 `File=inline=1` | PNG 经 `std.enc` 的 base64 内联；TUI 中同样定位覆盖 |
| `sixel` | DCS Sixel | 6×6×6 色立方（216 色）+ 24 级灰阶，自动 RLE（单段上限 255） |
| `half` | 上半块 `▀` + 24 位前景/背景 | 真彩终端回退；透明区域显示棋盘格 |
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
| `↑ ↓ ← →`（`Shift` 加速）/ 鼠标拖动 | 放大后平移图片 |
| `+` `=` / `-` `_` / 滚轮 | 缩放（相对适应窗口 0.25×–16×） |
| `0` | 适应窗口（保留旋转与镜像） |
| `x` | 重置缩放、平移、旋转与镜像 |
| `r` / `R` | 顺时针 / 逆时针旋转 90° |
| `.` 或 `>` / `,` 或 `<` | 顺时针 / 逆时针旋转 15° |
| `m` / `M` | 水平镜像 / 垂直镜像 |
| `n` / `p` | 当前目录下一张 / 上一张图片（含错误图片，便于跳过损坏文件） |
| `o` / `O` / `Tab` | 打开选图弹窗（定位到当前图片） |
| `?` / `F1` | 按键说明弹窗 |
| `q` / `Esc` / `Ctrl+C` | 退出 |

### 选图弹窗（yazi 风格）

- 列：`上级`（`..` 与同级目录，可点击跳转）、`当前目录`（文件夹 + 受支持图片，带格式徽标）、`预览`（透明棋盘格上的半块缩略图 + 名称/尺寸/格式/体积/修改时间）。窄屏自动收起上级或预览窗格：宽度 ≥ 86 列显示三栏，≥ 52 列显示两栏，否则仅显示列表。
- 导航：`↑ ↓`、`Home`、`End`、`PageUp`、`PageDown`；`→` / `Enter` 进入目录或打开图片；`←` / `Backspace` 在筛选为空时返回上级；`Esc` 清空筛选，再按关闭弹窗；`Ctrl+U` 清空筛选。
- 筛选：直接输入任意字符实时筛选（忽略 ASCII 大小写，最多 48 字节）；顶边右侧显示筛选摘要，路径行右侧显示 `匹配数 / 总数 项`。
- 鼠标：单击选中，再次单击（或 600 ms 内双击）打开；单击上级窗格中的目录跳转；单击预览窗格打开选中项；滚轮逐项浏览；点击弹窗外部关闭。
- 打开弹窗时底层页面用压暗调色板重绘，主预览切到压暗的半块图；关闭弹窗后按新的 `overlay_key` 立刻重发 Kitty/Sixel/iTerm2 覆盖层。

### 终端尺寸

- 正常界面最低 `36 × 10`；更小时显示“终端窗口过小 / 请放大到至少 36 × 10”。
- 预览可用区随窗口缩放实时重算，旋转/缩放/平移状态保留，覆盖层在 `Event.Resize` 后自动按新尺寸重传。
- 字符单元格的像素尺寸优先取终端 `ws_xpixel/ws_ypixel`，未知时按 `10 × 20` 近似。

## 实现结构

| 文件 | 职责 |
|---|---|
| `main.blood` | 提供宿主服务并调用 CLI 主流程 |
| `cli.blood` | 参数解析、`info` 卡片、路径与修改时间、入口分发 |
| `cli_output.blood` | 中文错误/提示、`-v`/`--version` 卡片、帮助文本 |
| `text_util.blood` | 显示宽度截断、路径、扩展名、体积、大小写与工具函数 |
| `theme.blood` | 24 位调色板、压暗、终端单元格样式与 CLI ANSI 着色 |
| `image_ops.blood` | `ViewTransform`；旋转包围盒、适应比例、平移约束、双线性重采样、棋盘格/透明合成 |
| `protocols.blood` | 协议枚举与自动选择；Kitty、iTerm2、Sixel 编码器；半块/ASCII 网格与流式输出 |
| `stream.blood` | 图片加载、终端尺寸探测、流式排版与输出 |
| `picker.blood` | 目录枚举、筛选视图、选中项、滚动窗口、缩略图与元数据加载 |
| `tui_draw.blood` | 查看器页面、页脚、三栏弹窗、按键说明的内存光栅绘制与布局 |
| `tui_app.blood` | `App` 状态、按键/鼠标状态机、`terminal.Host` + `Screen` 事件循环、覆盖层同步 |
| `image_ops_tests.blood` `protocols_tests.blood` `cli_tests.blood` `tui_tests.blood` | 47 个单元/内存帧测试 |
| `fixtures/` | 演示与测试图片（PNG/JPEG/GIF/WebP/BMP/QOI/PPM、透明图与损坏文件） |
| `docs/screenshots/` | 由 PTY 输出渲染的演示截图 |

### 关键设计

- **视图模型**：`ViewTransform { zoom, rotation(0..359), mirror_h, mirror_v, pan_x, pan_y }`；`zoom` 相对“适应窗口”为 1；平移用输出尺寸比例保存，因此终端缩放或切换缓冲尺寸后画面位置稳定。旋转按顺时针外接矩形重新计算适应比例，`.pan` 被限制在图像边界内。
- **软件重采样**：`render_pixels` 对每个输出像素做逆旋转 → 去镜像 → 缩放到源坐标，取 4 邻域双线性样本（预乘 alpha）合成到棋盘格或纯色背景；`dim` 只压暗图像源像素，保留背景棋盘格亮度。`buffer_dims` 在给定像素预算内缩放输出缓冲。
- **TUI 渲染**：`terminal.Screen` 保存双缓冲网格与差异编码器；每帧重绘到 `u.grid`，由 `u.present(rev)` 只输出变化单元格，`Host.show` 负责模式、同步输出与写入；覆盖层字节随后直接 `Host.write`。
- **覆盖层同步**：`overlay_key` 在图片加载、变换、弹窗切换、终端尺寸变化、协议变化时递增；`sync_overlay` 仅当覆盖层有效且键变化时重传。Kitty 重传包含 `d=i,i=42001` 删除旧图、`DECSC`、`CSI row;colH`、`a=T` 载荷与 `DECRC`。退出前也会删除本项目的图像编号。
- **像素预算**：Kitty/iTerm2 覆盖层 260,000 像素，Sixel 覆盖层 200,000 像素，流式 Kitty/iTerm2 600,000 像素，流式 Sixel 240,000 像素；缓冲宽高比与目标单元格像素区域一致，由协议按 `c`/`r` 或 PNG 尺寸显示。
- **Sixel**：颜色映射为 6×6×6 色立方 + 24 级灰阶；按 6 行色带逐颜色层输出，用 `$` 回车、`-` 换带；RLE 写作 `!<次数><字符>`，单段最多 255 并在 2 次以上重复时启用。
- **PNG**：仅 iTerm2 覆盖/流式与测试需要 PNG 时调用 v0.0.25 `image.png_encode`；Kitty 路径不经过 PNG 编码。

## 测试与验证

```sh
blood check
blood test
blood lint
```

`blood test` 的结果为 47 项全部通过（0 失败、0 拒绝）：

- `image_ops_tests.blood`（15）：旋转归一化/外接矩形/适应比例、平移限制、恒等/镜像/90°/360° 旋转、任意角度、透明合成与压暗、缓冲预算、亮度色阶。
- `protocols_tests.blood`（14）：协议解析与自动选择、Kitty 删除/单块/分块/覆盖层头、iTerm2 序列、Sixel 量化/多色带/长游程 RLE、16 色映射、半块/256/16/ASCII 输出、PNG 内联负载回读。
- `cli_tests.blood`（9）：尺寸解析、参数解析与错误分类、文本/路径/体积工具、版本与帮助文本、流式全部协议字节结构（Kitty/iTerm2/Sixel/半块/ASCII）、尺寸适配、筛选与滚动窗口、目录排序比较。
- `tui_tests.blood`（9）：空状态、半块图像帧、图形覆盖层让位、错误页、三栏弹窗与筛选摘要、窄屏自适应、按键说明开合、极小终端提示、调色板与属性。

端到端验证（通过临时 PTY 驱动脚本完成，脚本不随仓库提交）：

- 在 100×30、80×24、60×18、120×36 终端中分别运行查看器与选图弹窗，检查 Kitty 覆盖层帧、弹窗三栏/两栏/单栏切换和缩放窗口后的重传。
- 模拟 Kitty 探测应答（`i=31337;OK`）、XTVERSION、DA1/Sixel 应答，验证自动协议选择及 `--protocol` 强制路径；在无应答的 256 色终端验证自动回退到半块，在 `NO_COLOR` 下回退到 ASCII。
- 模拟 SGR 鼠标事件：滚轮缩放、按住拖动平移、弹窗双击打开、目录进入。
- 将 Kitty 覆盖层的 base64 负载解码回 RGBA，校验尺寸/列行；将流式 Sixel 用独立 Python 解码器还原为 PNG 并目视校验；将 iTerm2 负载解码回 PNG 并校验签名。
- 当前环境无法启动真实的 Kitty / iTerm2 / Sixel 图形窗口，因此**协议路径通过探测应答仿真、载荷回读与独立解码验证**；真实终端上的细微字体或光标行为可能因终端实现而异。

## 已知限制

- 图片格式由 v0.0.25 `image` 包决定：PNG、JPEG、GIF（仅首帧）、WebP（仅首帧）、BMP、QOI、PPM；不含 HEIC/TIFF/AVIF/SVG/TGA。
- 不自动应用 EXIF 方向、ICC 色彩转换；GIF/WebP 动画只显示首帧。
- 解码在 UI 线程同步执行；很大的图片首次打开或弹窗移动选中项时可能有短暂停顿。
- Sixel 使用固定 240 色调色板，会有可见色阶；iTerm2 覆盖层在切换到弹窗时依赖终端对单元格重绘的覆盖行为。
- 路径处理面向 POSIX 风格路径；项目在 macOS arm64（Blood 0.0.25）上构建和测试，Linux 未单独验证。
- `--plain` 仅影响文字命令样式；TUI 内配色保持完整主题。

## Git 提交记录

项目根目录 `ymi_blood/` 是独立 Git 仓库，提交按功能拆分：

```sh
git log --oneline
```

- `初始化 ymi_blood：锁定 Blood 0.0.25 并实现图像变换核心`
- `实现显示协议与流式输出、中文彩色版本/帮助/信息命令`
- `实现 TUI 查看器、三栏选图弹窗、Kitty 覆盖层与内存帧测试`
- 以及后续的界面打磨、Sixel 编码校验、文档与截图提交

## License

MIT（见 [LICENSE](LICENSE)）。Blood 0.0.25 及其官方包遵循各自仓库中的 MIT 许可。
