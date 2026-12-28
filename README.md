# ymi_blood

**ymi** 是一个用 [Blood](https://blood-lang.org) **0.0.25** 编写的终端图片查看器：既能像 chafa 一样把图片直接流式输出到终端，也能进入全屏 TUI，用 yazi 风格的三栏弹窗选择图片，再在页面内预览和编辑视图。

主显示协议是 **Kitty 图形协议**，同时实现了 iTerm2 内联图片、Sixel、真彩半块字符、256 色半块、16 色半块和 ASCII 字符七种回退；所有命令输出为简练中文，版本、帮助、信息命令带有颜色与字号层级差异。

![Kitty 图形查看器](docs/screenshots/viewer-kitty.png)

## 亮点

- **Kitty 图形协议**：直接发送原始 RGBA（`f=32`）并按 4096 字符分块；使用独立图像编号、旧图删除、光标保存/恢复与 `C=1` 不移动光标，支持缩放、平移、旋转、镜像后的实时重传。
- **高清渲染**：主预览按终端真实像素尺寸`宽×高`渲染并做最高 3× 超采样盒式降采样；选图弹窗的缩略图不再用字符块近似，而是通过第二个 Kitty 图层（编号 42003，最高 4× 超采样）绘制原生像素缩略图。按 `o` 打开弹窗时，底层主图以压暗的全分辨率图层保留在弹窗之下（`z=-1073741825`），不再降成低精度半块图。字符回退也统一超采样取色。
- **完整回退链**：`kitty → iterm → sixel → half → c256 → c16 → ascii`，由终端能力探测、环境提示和色深自动决定；可用 `--protocol` / `-p`、`-f/--format`、`YMI_PROTOCOL` 强制指定。
- **流式输出与 chafa 别名兼容**：`ymi <图片>` 直接输出适配终端像素尺寸的图片并退出；支持 `-f kitty`、`-c full|256|16|none`、`--fit-width`、`--align center|left|right`、`-s 60x24`、`--left`，可直接替代 `chafa -f kitty -c full --fit-width --align center`。
- **交互式 TUI**：全屏查看器 + 三栏选图弹窗；弹窗带上级目录、当前目录、高清缩略图与元数据预览；支持实时筛选、翻页、滚动条与鼠标单击/双击打开。
- **图片查看器功能**：水平/垂直镜像、90° 步进与 15° 步进旋转（可绕满 360°）、缩放（0.25×–16×，相对适应窗口）、水平与垂直平移、适应窗口、重置全部、上一张/下一张。鼠标支持滚轮缩放、拖动平移、弹窗点击与双击打开。
- **纯 Blood 0.0.25 实现**：只依赖 v0.0.25 官方包（`terminal`、`image`、`ui.tokens`，以及传递依赖 `ansi`），不引入其他语言运行时库。
- **中文样式化输出**：`-v` 为两行小型版本说明，`--version` 为带大字徽标的详细卡片；颜色、粗细、层级与符号（`◆ ▸ ▌ │ ·`）区分明确。

## 界面预览

| 三栏选图弹窗（输入即筛选，Kitty 高清缩略图） | 查看器中按 `o`（120×36：底层压暗保留全分辨率 + 预览窗格高清图） |
|---|---|
| ![选图弹窗](docs/screenshots/picker.png) | ![查看器上打开弹窗](docs/screenshots/picker-over-viewer.png) |
| **旋转 105° + 水平镜像 + 缩放 + 平移** | **半块真彩回退（透明棋盘格）** |
| ![变换后的查看器](docs/screenshots/viewer-transform.png) | ![半块回退](docs/screenshots/fallback-half.png) |
| **按键说明弹窗** | **80×24 两栏弹窗** |
| ![按键说明](docs/screenshots/help.png) | ![80x24 选图弹窗](docs/screenshots/picker-80x24.png) |

> 截图由仓库内测试夹具经 PTY 实机输出，再由独立终端仿真渲染脚本转绘（Menlo + Hiragino Sans GB 字体）；该渲染脚本模拟了 Kitty `z-index`、透明默认背景单元格与多图层叠加。真实终端以本机字体和单元格像素为准。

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
./ymi -f kitty -c full --fit-width --align center fixtures/sunset.png   # chafa 别名兼容写法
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
ymi -f kitty -c full --fit-width --align center <图片>   chafa 风格调用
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
| `-f, --format <格式>` | chafa 兼容：`auto`、`kitty`、`iterm`、`sixels`/`sixel`、`symbols`（字符画）、`half`、`c256`、`c16`、`ascii` |
| `-c, --colors <模式>` | chafa 兼容：`full`（24 位真彩）、`256`/`240`、`16`/`16/8`/`8`、`none`/`2`、`auto`；配合 `-f symbols` 或单独使用决定字符协议 |
| `-s, --size <宽x高>` | 流式输出最大单元格尺寸，如 `60x24`、`80`、`x30` |
| `--fit-width` | 流式输出按终端宽度铺满，高度按比例计算并允许超出窗口（chafa 兼容） |
| `--align <对齐>` | `center`（默认）、`left`、`right`，或 `top,left`、`mid,mid`、`bottom,right` 等组合（chafa 兼容） |
| `--left` | 等同 `--align left`（兼容旧用法） |
| `-i, --tui` | 对图片文件直接进入 TUI 查看器 |
| `--plain` / `--no-color` | 版本、帮助、信息与错误输出使用纯文本；不改变图片本身协议 |
| `--` | 结束选项解析（用于以 `-` 开头的文件名） |

短选项也接受 `-f=kitty`、`-c=full`、`-p=kitty` 这类写法。环境变量：`YMI_PROTOCOL` 指定默认协议（命令行显式给出协议/格式或非 `full` 的字符模式时优先，不再读取）；`YMI_PLAIN=1` 等同 `--plain`。交互/流式显示仍读取 `NO_COLOR`、`TERM`、`COLORTERM`、`TERM_PROGRAM` 等终端能力环境。

常用组合：

```sh
./ymi -f kitty -c full --fit-width --align center 图片.png   # 全宽 Kitty 高清图
./ymi -f sixels -c 256 --fit-width --align center 图片.png   # Sixel 字符终端
./ymi -f symbols -c 256 图片.png                            # 256 色半块字符画
./ymi -f symbols -c none 图片.png                           # 纯 ASCII 色阶
./ymi -c 16 图片.png                                        # 直接推导为 16 色半块
```

## 显示协议与自动回退

| 协议 | 方式 | 说明 |
|---|---|---|
| `kitty` | Kitty graphics APC，`a=T,f=32,t=d,q=2,C=1`（覆盖层带 `z`） | 主协议；TUI 中主图编号 42001、选图预览编号 42003，先删旧图再发送，并用 `DECSC`/`DECRC` 保护光标 |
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
| `n` / `p` | 当前目录下一张 / 上一张图片（含错误图片，便于跳过损坏文件） |
| `o` / `O` / `Tab` | 打开选图弹窗（定位到当前图片；底层主图压暗保留全分辨率） |
| `?` / `F1` | 按键说明弹窗 |
| `q` / `Esc` / `Ctrl+C` | 退出 |

### 选图弹窗（yazi 风格）

- 列：`上级`（`..` 与同级目录，可点击跳转）、`当前目录`（文件夹 + 受支持图片，带格式徽标）、`预览`（Kitty 下为原生像素高清图层 + 透明棋盘格；回退协议下为超采样半块缩略图；下方显示名称/尺寸/格式/体积/修改时间）。窄屏自动收起上级或预览窗格：宽度 ≥ 86 列显示三栏，≥ 52 列显示两栏，否则仅显示列表。
- 导航：`↑ ↓`、`Home`、`End`、`PageUp`、`PageDown`；`→` / `Enter` 进入目录或打开图片；`←` / `Backspace` 在筛选为空时返回上级；`Esc` 清空筛选，再按关闭弹窗；`Ctrl+U` 清空筛选。
- 筛选：直接输入任意字符实时筛选（忽略 ASCII 大小写，最多 48 字节）；顶边右侧显示筛选摘要，路径行右侧显示 `匹配数 / 总数 项`。
- 鼠标：单击选中，再次单击（或 600 ms 内双击）打开；单击上级窗格中的目录跳转；单击预览窗格打开选中项；滚轮逐项浏览；点击弹窗外部关闭。
- 弹窗打开时底层页面用压暗调色板重绘：**Kitty 模式**下主预览覆盖层不删除，而是重新渲染为压暗的高分辨率图层，并以低于所有非默认背景单元格的 `z-index`（`z=-1073741825`）绘制，弹窗与外框单元格覆盖其上，弹窗外仍可见底层图；选图预览使用独立的 42003 号图层（`z=0`）只覆盖缩略图区域。关闭弹窗或选中图片后两图层分别按各自的键刷新/删除。**Sixel/iTerm2/半块**等回退模式在弹窗打开时仍使用底层压暗的半块预览单元格。

### 终端尺寸

- 正常界面最低 `36 × 10`；更小时显示“终端窗口过小 / 请放大到至少 36 × 10”。
- 预览可用区随窗口缩放实时重算，旋转/缩放/平移状态保留，两个 Kitty 覆盖层在 `Event.Resize` 后自动按新尺寸重传。
- 字符单元格的像素尺寸优先取终端 `ws_xpixel/ws_ypixel`，未知时按 `10 × 20` 近似。

## 实现结构

| 文件 | 职责 |
|---|---|
| `main.blood` | 提供宿主服务并调用 CLI 主流程 |
| `cli.blood` | 参数解析（含 chafa 兼容参数）、`info` 卡片、路径与修改时间、入口分发 |
| `cli_output.blood` | 中文错误/提示、`-v`/`--version` 卡片、帮助文本 |
| `text_util.blood` | 显示宽度截断、路径、扩展名、体积、大小写与工具函数 |
| `theme.blood` | 24 位调色板、压暗、终端单元格样式与 CLI ANSI 着色 |
| `image_ops.blood` | `ViewTransform`；旋转包围盒、适应比例、像素坐标系平移约束、双线性重采样、`render_pixels_hq` 超采样/盒式降采样、棋盘格/透明合成 |
| `protocols.blood` | 协议枚举与自动选择；Kitty（含 `z-index`、双图层编号）、iTerm2、Sixel 编码器；半块/ASCII 网格与流式输出 |
| `stream.blood` | 图片加载、终端尺寸探测、`--fit-width`/对齐排版与高清输出 |
| `picker.blood` | 目录枚举、筛选视图、选中项、滚动窗口、缩略图与元数据加载 |
| `tui_draw.blood` | 查看器页面、页脚、三栏弹窗、按键说明的内存光栅绘制；`picker_thumb_rect` 几何定义 |
| `tui_app.blood` | `App` 状态、按键/鼠标状态机、`Host` + `Screen` 事件循环、双 Kitty 覆盖层同步（`overlay_key` / `picker_overlay_key`） |
| `image_ops_tests.blood` `protocols_tests.blood` `cli_tests.blood` `tui_tests.blood` | 53 个单元/内存帧测试 |
| `fixtures/` | 演示与测试图片（PNG/JPEG/GIF/WebP/BMP/QOI/PPM、透明图与损坏文件） |
| `docs/screenshots/` | 由 PTY 输出渲染的演示截图 |

### 关键设计

- **视图模型**：`ViewTransform { zoom, rotation(0..359), mirror_h, mirror_v, pan_x, pan_y }`；`zoom` 相对“适应窗口”为 1；平移用输出尺寸比例保存。`app_avail_px` 把可用区域换算成 `宽×cell_w × 高×cell_h` 像素后再交给 `clamp_view`/`pan_view`/`zoom_view`，与 `render_pixels` 使用同一坐标系——这修复了此前用单元格宽高直接当像素用、导致水平方向被错误钳制为 0 的平移失效问题。
- **高清重采样**：`render_pixels` 对每个目标像素做逆旋转 → 去镜像 → 缩放到源坐标，取 4 邻域双线性样本（预乘 alpha）合成到棋盘格或纯色背景；`render_pixels_hq` 以 `ss×ss` 超采样调用它，再按 `ss×ss` 盒式平均降采样到目标像素，`hq_ss` 在子像素预算内自动选择最大倍数。主预览最多 3×（预算 4,000,000 子像素），选图预览最多 4×（预算 2,500,000），字符块回退最多 4×，流式 Kitty/iTerm2 最多 2×（预算 5,000,000）。`dim` 只压暗图像源像素，保留背景棋盘格亮度。
- **原生像素目标**：覆盖层与流式 Kitty/iTerm2/Sixel 先按终端单元格像素尺寸取 `avail.w×cell_w × avail.h×cell_h` 作为输出尺寸，再仅以 4,000,000/2,000,000/8,000,000/2,000,000 像素作为防止异常大终端耗尽内存的安全上限；常规 100×30、120×36 终端（10×20 近似单元格）都是逐像素 1:1 发送，不再经过 260k 低分辨率缓冲放大。
- **TUI 渲染**：`terminal.Screen` 保存双缓冲网格与差异编码器；每帧重绘到 `u.grid`，由 `u.present(rev)` 输出变化单元格，`Host.show` 负责模式、同步输出与写入；覆盖层字节随后直接 `Host.write`。Kitty 主预览区域的单元格用 `terminal.default_style()` 清成透明默认背景，使低于所有非默认背景的底层图层可透出，而弹窗单元格用不透明底色自然遮挡。
- **双覆盖层同步**：`overlay_key` 在图片加载、变换、弹窗切换、终端尺寸/协议变化时递增；`picker_overlay_key` 额外在弹窗内目录、选中项、筛选变化时递增。`sync_overlay` 分别比较 `(overlay_live, overlay_is_kitty, overlay_sent_key)` 与 `(picker_live, picker_sent_key)`，只重传发生变化的那一层：在选图弹窗中移动选中项只发送 42003 号缩略图（约 0.6 MB），不会重发 42001 号主图；关闭弹窗时删除 42003 并按亮色重新发送 42001。退出前删除两个编号。
- **Kitty 参数细节**：主图层 `i=42001,z=-1073741825`（低于 `INT32_MIN/2`，绘制在非默认背景单元格之下）；选图预览 `i=42003`（默认 `z=0`，只覆盖缩略图矩形）；`kitty_transmit_rgba_z` 仅在 `z != 0` 时写出 `z` 键，保持对旧测试与其它调用方的字节兼容。
- **chafa 兼容**：`-f/--format`、`-c/--colors` 与旧的 `-p/--protocol` 合并为 `resolved_protocol`；`-f symbols` 按 `-c` 选择 `half/c256/c16/ascii`；`--fit-width` 用 `fit_cells_width` 按最大宽度铺满并允许行数超出窗口；`--align` 支持水平与逗号组合，`--left` 保留为旧别名。
- **Sixel**：颜色映射为 6×6×6 色立方 + 24 级灰阶；按 6 行色带逐颜色层输出，用 `$` 回车、`-` 换带；RLE 写作 `!<次数><字符>`，单段最多 255 并在 2 次以上重复时启用。
- **PNG**：仅 iTerm2 覆盖/流式与测试需要 PNG 时调用 v0.0.25 `image.png_encode`；Kitty 路径不经过 PNG 编码。

## 测试与验证

```sh
blood check
blood test
blood lint
```

`blood test` 的结果为 **53 项全部通过**（0 失败、0 拒绝）：

- `image_ops_tests.blood`（17）：旋转归一化/外接矩形/适应比例、平移限制、宽图水平平移回归（像素坐标系）、恒等/镜像/90°/360° 旋转、任意角度、透明合成与压暗、缓冲预算、亮度色阶、超采样倍数与盒式降采样。
- `protocols_tests.blood`（15）：协议解析与自动选择、Kitty 删除/单块/分块/覆盖层头与 `z-index`/双编号、iTerm2 序列、Sixel 量化/多色带/长游程 RLE、16 色映射、半块/256/16/ASCII 输出、PNG 内联负载回读。
- `cli_tests.blood`（11）：尺寸解析、参数解析与错误分类、chafa 兼容参数解析（`-f`/`-c`/`--fit-width`/`--align`）、文本/路径/体积工具、版本与帮助文本、流式全部协议字节结构、尺寸适配、按宽适配与左右对齐、筛选与滚动窗口、目录排序比较。
- `tui_tests.blood`（10）：空状态、半块图像帧、图形覆盖层（含弹窗打开时的透明底层让位）、错误页、三栏弹窗与筛选摘要、窄屏自适应、按键说明开合、极小终端提示、调色板与属性、选图弹窗高分预览几何。

端到端验证（通过临时 PTY 驱动脚本完成，脚本不随仓库提交）：

- 在 100×30、80×24、60×18、120×36 终端中分别运行查看器与选图弹窗，检查 Kitty 覆盖层帧、弹窗三栏/两栏/单栏切换和缩放窗口后的重传。
- 验证放大后的左右方向键与鼠标拖动平移：像素坐标回归测试与 PTY 截图差分均确认水平平移生效（在图像宽度超出视口后左右移动改变画面）。
- 验证 100×30 下主图层 APC 控制串为 `s=960,v=440,c=96,r=22,i=42001,...,z=-1073741825`、选图预览为 `s=350,v=320,c=35,r=16,i=42003`；在 120×36 下同时存在两个图层并在打开/移动/关闭弹窗时按 `overlay_key` / `picker_overlay_key` 独立增删。
- 按钮/按键切换图片、损坏图片与文件夹时，选图预览图层按“发送新图前删除旧 42003、无有效预览时仅删除”的顺序更新，不残留旧缩略图。
- 模拟 Kitty 探测应答（`i=31337;OK`）、XTVERSION、DA1/Sixel 应答，验证自动协议选择；无应答的 256 色终端自动回退到半块，`NO_COLOR` 回退到 ASCII。
- 在 PTY 中执行 `ymi -f kitty -c full --fit-width --align center fixtures/sunset.png`：70×24 终端生成 `s=700,v=440,c=70,r=22` 的高清 Kitty 图像，逐像素与终端单元格对齐；`-f symbols -c 256|16|none` 分别产生 256 色半块、16 色半块与纯 ASCII。
- 模拟 SGR 鼠标事件：滚轮缩放、按住拖动平移、弹窗双击打开、目录进入；将 Kitty 负载解码回 RGBA 校验尺寸/列行，将流式 Sixel 用独立 Python 解码器还原为 PNG 校验，将 iTerm2 负载解码回 PNG 并校验签名。
- 当前环境无法启动真实的 Kitty / iTerm2 / Sixel 图形窗口，因此**协议路径通过探测应答仿真、载荷回读、独立解码与支持 `z-index` 的终端仿真器验证**；真实终端上的细微字体或光标行为可能因终端实现而异。

## 已知限制

- 图片格式由 v0.0.25 `image` 包决定：PNG、JPEG、GIF（仅首帧）、WebP（仅首帧）、BMP、QOI、PPM；不含 HEIC/TIFF/AVIF/SVG/TGA。
- 不自动应用 EXIF 方向、ICC 色彩转换；GIF/WebP 动画只显示首帧。
- 解码在 UI 线程同步执行；很大的图片首次打开或弹窗移动选中项时可能有短暂停顿。
- 高清 Kitty 覆盖层直接发送原始 RGBA，流量明显高于压缩 PNG：100×30（10×20 像素单元格）每次变换约 2.3 MB，120×36 约 3.5 MB；在 Retina 等高像素密度终端会进一步增大，远程连接下可能感知延迟。
- 弹窗打开时保留底层主图依赖 Kitty 对 `z` 小于 `INT32_MIN/2` 的规范实现；不实现负数 `z-index` 的兼容终端可能把主图显示在弹窗上方，此时建议改用字符回退协议。
- 非 Kitty 回退下，选图弹窗预览仍受字符单元格固有分辨率限制（半块 2 像素/格；已用超采样改善边缘与颜色）。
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
- `修复 Sixel RLE 编码并打磨弹窗布局、提示栏与帮助文案`
- `补充中文 README、演示截图、许可证与项目说明`
- `修复水平平移并升级高清渲染、双 Kitty 图层与 chafa 兼容参数`
- `更新高清渲染与 chafa 兼容说明及演示截图`

## License

MIT（见 [LICENSE](LICENSE)）。Blood 0.0.25 及其官方包遵循各自仓库中的 MIT 许可。
