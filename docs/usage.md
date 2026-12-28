# 命令行与显示协议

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

短选项也接受 `-f=kitty`、`-c=full`、`-p=kitty` 这类写法。

### 环境变量

- `YMI_PROTOCOL`：指定默认协议；命令行显式给出协议/格式或非 `full` 的字符模式时优先，不再读取。
- `YMI_PLAIN=1`：等同 `--plain`。
- `NO_COLOR`、`TERM`、`COLORTERM`、`TERM_PROGRAM`、`KITTY_*`、`WEZTERM_*`、`GHOSTTY_*`、`LC_TERMINAL`：用于终端能力探测与自动回退。
- 界面语言只由配置文件中的 `language` 决定，不读取 `LANG`。

### 常用组合

```sh
./ymi -f kitty -c full --fit-width --align center 图片.png   # 全宽 Kitty 高清图
./ymi -f sixels -c 256 --fit-width --align center 图片.png   # Sixel 字符终端
./ymi -f symbols -c 256 图片.png                            # 256 色半块字符画
./ymi -f symbols -c none 图片.png                           # 纯 ASCII 色阶
./ymi -c 16 图片.png                                        # 直接推导为 16 色半块
./ymi language en && ./ymi --help                           # 切换语言后查看英文帮助
```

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

截图由仓库内测试夹具经 PTY 实机输出，再由独立的终端仿真渲染脚本转绘；脚本模拟了 Kitty `z-index`、透明默认背景单元格、多图层叠加与文本滚动区域。
