# 测试与验证

```sh
blood check
blood test
blood lint
```

`blood test` 的结果为 **66 项全部通过**（0 失败、0 拒绝）：

- `src/image_ops_tests.blood`（17）：旋转归一化/外接矩形/适应比例、平移限制、宽图水平平移回归（像素坐标系）、恒等/镜像/90°/360° 旋转、任意角度、透明合成与压暗、缓冲预算、亮度色阶、超采样倍数与盒式降采样。
- `src/protocols_tests.blood`（15）：协议解析与自动选择、Kitty 删除/单块/分块/覆盖层头与 `z-index`/双编号、iTerm2 序列、Sixel 量化/多色带/长游程 RLE、16 色映射、半块/256/16/ASCII 输出、PNG 内联负载回读。
- `src/cli_tests.blood`（12）：尺寸解析、参数解析与错误分类、chafa 兼容参数解析（`-f`/`-c`/`--fit-width`/`--align`）、文本/路径/工具函数、版本与帮助文本、流式全部协议字节结构、尺寸适配、按宽适配与左右对齐、筛选与滚动窗口、目录排序比较、英文帮助与 `language` 命令解析。
- `src/tui_tests.blood`（13）：空状态、半块图像帧、图形覆盖层（含弹窗打开时的透明底层让位）、错误页、三栏弹窗与筛选摘要、窄屏自适应、按键说明开合、极小终端提示、调色板与属性、选图弹窗高分预览几何、设置弹窗中英双语与缓存信息、错误信息语言切换、配置/缓存目录设置行与 yazi 目录弹窗。
- `src/feature_tests.blood`（9）：双语解析/文本/路径与预设、配置文件保存/读取/非法值回退、磁盘缓存读写/大小淘汰/过期清理/自动清理 marker/损坏缓存拒绝/缓存键变化、设置项调整并立即保存配置、旧版单文件配置自动迁移并保留数值、配置目录迁移/位置记忆/覆盖保护、设置中通过 yazi 弹窗迁移配置、缓存目录自定义/迁移/迁回默认并保留其他文件、设置中通过 yazi 弹窗迁移缓存目录。

## 端到端验证（PTY）

通过临时 PTY 驱动脚本（脚本不随仓库提交）验证：

- 在 100×30、80×24、60×18、120×36 终端中分别运行查看器与选图弹窗，检查 Kitty 覆盖层帧、弹窗三栏/两栏/单栏切换和缩放窗口后的重传。
- 放大后的左右方向键与鼠标拖动平移：像素坐标回归测试与 PTY 截图差分均确认水平平移生效（在图像宽度超出视口后左右移动改变画面）。
- 100×30 下主图层 APC 控制串为 `s=960,v=440,c=96,r=22,i=42001,...z=-1073741825`、选图预览为 `s=350,v=320,c=35,r=16,i=42003`；120×36 下同时存在两个图层，打开/移动/关闭弹窗时按 `overlay_key` / `picker_overlay_key` 独立更新。
- 防屏闪顺序：打开设置、打开/关闭选图弹窗时输出中没有主图发送或删除序列；选图预览移动发出“先 `TX` 新编号、后 `DEL` 旧编号”（`42003` → `42013`）；`n` / `p` 切换主图发出“先 `TX` 备用编号、后 `DEL` 当前编号”（`42001` ↔ `42011`）。
- 在 PTY 中按 `s` 打开设置，切换语言后界面即时变为英文、配置文件写入 `language = "en"`；调整缓存上限和自动清理周期后配置即时落盘；按 `c` 清空缓存后显示删除数量与 0 占用；在选图弹窗中验证 `Ctrl+S` 往返。
- 旧版单文件自动迁移：在临时 `$HOME` 写入 `language=en`、`cache_ttl_hours=720`、`cache_max_mb=1024`、`cache_cleanup_hours=168`，执行 `./ymi language` 后生成 `config.toml` 且数值完全保留；真实 `$HOME` 下已执行迁移，`~/.config/ym/ymi` 由旧单文件转换为 `~/.config/ym/ymi/config.toml`，`~/.config/ym/ymp/config.toml` 保持不动。
- 配置目录选择：按 `s` → 移到“配置目录” → `Enter` 打开 yazi 目录弹窗 → 导航目标目录 → `Space` 确认，生成目标 `config.toml`、更新 `~/.config/ym/ymi/.config_dir` 并删除旧配置；之后 `./ymi language` 读取到新路径；取消路径与原选图弹窗状态恢复通过测试。
- 缓存目录选择：按 `s` → 移到“缓存目录” → `Enter` 打开同一 yazi 目录弹窗 → 导航目标目录 → `Space` 确认，`.ymc` 迁移到新目录、默认目录保留 `.cache_dir` 引导文件；随后执行流式 Kitty 命令，新 `.ymc` 与 `.last_cleanup` 写入自定义缓存目录，默认目录不再产生 `.ymc`。
- 用临时 `$HOME` 验证 `./ymi language en` / `zh` 写入配置文件，后续 `--help`、`info`、错误提示均为对应语言；真实 `$HOME` 下查询显示默认配置路径 `/Users/<name>/.config/ym/ymi/config.toml`。
- 在临时 `$HOME` 下执行两次相同的流式 Kitty 命令，确认默认缓存目录 `~/Pictures/ymi/*.ymc` 落盘且两次输出 SHA-256 完全一致；缓存文件大小等于 `16 + 800 × 500 × 4` 字节。
- 模拟 Kitty 探测应答（`i=31337;OK`）、XTVERSION、DA1/Sixel 应答，验证自动协议选择；无应答的 256 色终端自动回退到半块，`NO_COLOR` 回退到 ASCII。
- 在 PTY 中执行 `ymi -f kitty -c full --fit-width --align center fixtures/sunset.png`：70×24 终端生成 `s=700,v=440,c=70,r=22` 的高清 Kitty 图像，逐像素与终端单元格对齐；`-f symbols -c 256|16|none` 分别产生 256 色半块、16 色半块与纯 ASCII。
- 模拟 SGR 鼠标事件：滚轮缩放、按住拖动平移、弹窗双击打开、目录进入；将 Kitty 负载解码回 RGBA 校验尺寸/列行，将流式 Sixel 用独立 Python 解码器还原为 PNG 校验，将 iTerm2 负载解码回 PNG 并校验签名。
- 交叉构建：macOS x86_64 目标成功；Linux x86_64 与 Windows x86_64 MSVC 目标代码生成通过，但本机缺少对应链接器/SDK，停在最终链接阶段（见 [cross-platform.md](cross-platform.md)）。
- 当前环境无法启动真实的 Kitty / iTerm2 / Sixel 图形窗口，因此协议路径通过探测应答仿真、载荷回读、独立解码与支持 `z-index` 的终端仿真器验证；真实终端上的细微字体或光标行为可能因终端实现而异。

## 测试数据与夹具

- `fixtures/` 包含 PNG/JPEG/GIF/WebP/BMP/QOI/PPM、透明图、损坏文件与 `night/` 目录。
- `blood test` 不依赖真实终端图形窗口；界面帧测试直接绘制到 `terminal.Screen` 网格并检查文本与样式。
