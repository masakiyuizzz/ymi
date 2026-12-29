# 跨平台与交叉编译

Blood 0.0.25 与官方 `terminal` 包已经提供多平台宿主实现（macOS / Linux 走 POSIX，Windows 走 `kernel32` Console 后端）。源码已做以下兼容处理：

- 路径拆分与拼接使用 `std.path` 的宿主规则（`file_name_view` / `parent_view` / `join` / `extension_view` / `is_abs` / `normalize`），不再假设 `/` 分隔符。
- 主目录检测顺序：`HOME` → `USERPROFILE` → `HOMEDRIVE + HOMEPATH`；`~` 展开同时接受 `~/` 与 `~\`，`home_short` 同时识别 `/` 与 `\`。
- 配置/缓存路径由路径片段逐级拼接：默认配置 `<home>/.config/ym/ymi/config.toml`，默认缓存 `<home>/Pictures/ymi`；在 Unix 上分别是 `~/.config/ym/ymi/config.toml` 与 `~/Pictures/ymi`。
- 文件操作使用 `std.sys.Fs` 的跨平台 API（`lstat`、`read_text`、`write_atomic`、`rename`/`remove`、`make_dir_all`、`set_times`），时间使用 `std.sys.Clock.wall`。
- 缓存目录迁移跨文件系统失败时退回读取、原子写入后删除；文件移动仅在 `rename` 失败时触发。
- 终端显示仍依赖 ANSI/VT 与 Kitty/Sixel/iTerm2 协议；Windows 上需使用支持 VT 的终端（如 Windows Terminal）。

## 本机验证结果

本机为 macOS arm64（Apple Silicon），Blood 0.0.25：

| 目标 | 结果 | 说明 |
|---|---|---|
| 原生 `arm64-apple-macosx` | 构建并运行验证 | 66 项测试、PTY 实测、`./ymi` 构建全部通过 |
| `x86_64-apple-darwin` | 构建成功 | `./blood build ymi_blood.main --target x86_64-apple-darwin -o ...` 生成可执行文件（未做运行时测试） |
| `x86_64-unknown-linux-gnu` | 代码生成通过，链接失败 | 本机 macOS `ld` 无法识别 GNU 选项；缺少 Linux 交叉链接器/sysroot，非源码编译错误 |
| `x86_64-pc-windows-msvc` | 代码生成通过，链接失败 | 本机缺少 MSVC `link.exe` / Windows SDK；非源码编译错误 |
| `aarch64-unknown-linux-gnu`、Windows arm64 | 未验证 | Blood 编译器声明了对应目标，需相应交叉工具链；Blood 0.0.25 的 Windows 支持本身标记为实验性 |

因此 Blood 编译器支持 `./blood build --target TRIPLE`，但**跨平台实际发行仍需在目标平台或配置对应交叉链接器/SDK 后完成最终链接与运行验证**；源码层面已避免 POSIX 路径假设，Windows/Linux 运行时兼容性仍以目标平台实测为准。

## 交叉构建命令

```sh
# macOS 另一架构（可在本机链接）
./blood build ymi_blood.main --target x86_64-apple-darwin -o ymi-x86_64

# Linux（需要 GNU 交叉链接器/glibc sysroot 或 Linux 主机）
./blood build ymi_blood.main --target x86_64-unknown-linux-gnu -o ymi-linux

# Windows x86-64 MSVC（需要 MSVC link.exe、Windows SDK 或 Windows 主机）
./blood build ymi_blood.main --target x86_64-pc-windows-msvc -o ymi.exe
```

目标列表及状态以 Blood 0.0.25 的 `docs/targets.md` 为准；本项目锁定的依赖与编译方式见 [README.md](../README.md) 的“版本锁定”。
