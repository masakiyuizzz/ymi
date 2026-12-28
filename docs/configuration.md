# 配置、目录迁移与缓存

## 配置目录、文件名与自动迁移

| 项目 | 默认位置 | 自定义位置记忆 |
| --- | --- | --- |
| 配置文件 | `~/.config/ym/ymi/config.toml` | 默认配置目录下的 `.config_dir` 引导文件 |
| 渲染缓存 | `~/Pictures/ymi/*.ymc` | 默认缓存目录下的 `.cache_dir` 引导文件 |

- 默认配置目录：`~/.config/ym/ymi/`（按宿主平台路径规则拼接；`$HOME` 为空时退化为相对路径）；配置文件名 `config.toml`，与旧 Rust 项目的 `~/.config/ym/ymp/config.toml` 布局对应。旧 ymp 文件不会被读取或改动。
- **旧版单文件迁移**：如果仍存在上一版 ymi 创建的 `~/.config/ym/ymi` **普通文件**，首次运行会在读取配置前把内容迁移为 `~/.config/ym/ymi/config.toml`，删除旧单文件并保留全部已有数值；写入失败时会尝试恢复旧文件。
- **自定义配置目录**：在设置中“配置目录”一行按 `Enter` 打开 yazi 目录弹窗，选定目标目录后现有 `config.toml` 迁移到 `<新目录>/config.toml`，旧文件删除，`~/.config/ym/ymi/.config_dir` 记录自定义目录；之后所有命令和 TUI 都从该目录读写。迁回默认目录时删除引导文件。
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

### 命令行切换语言

```text
$ ./ymi language en
◆ UI language switched to English
  Saved to /Users/<name>/.config/ym/ymi/config.toml
$ ./ymi language
◆ Language  English
  Config  /Users/<name>/.config/ym/ymi/config.toml
```

`language` 的别名是 `lang`；参数支持 `zh`、`en`、`中文`、`英文` 及常见 `zh-CN` / `en-US` 写法。配置目录为自定义位置时，保存与查询都指向当前 `config.toml`。

## 设置界面

在查看器中按 `s`（帮助弹窗中也可按 `s`）打开设置；在选图弹窗中因为字母键用于筛选，使用 `Ctrl+S`。

![设置弹窗](assets/screenshots/settings.png)

| 设置项 | 可选值 / 行为 |
| --- | --- |
| 语言 / Language | `中文` / `English`，切换后界面、设置弹窗、协议徽标、错误信息和底部提示立即更新 |
| 缓存保存时间 / Cache retention | 1 小时、1 天、7 天、30 天、90 天、永久 |
| 缓存上限 / Cache limit | 64 MB、128 MB、256 MB、512 MB、1 GB、不限制 |
| 自动清理周期 / Auto cleanup | 1 小时、6 小时、12 小时、24 小时、7 天、关闭 |
| 配置目录 / Config dir | 显示当前配置目录；按 `Enter` / `←` / `→` / 空格打开 yazi 目录弹窗 |
| 缓存目录 / Cache dir | 显示当前生效的缓存目录；按 `Enter` / `←` / `→` / 空格打开 yazi 目录弹窗 |

- `↑ ↓` 选择设置项；`← →` / `Enter` / 空格切换当前项。
- `c` 立即清空当前缓存目录中的 `.ymc` 文件（不删除目录中的其他文件，也不删除 `.cache_dir` 引导文件），并在面板显示清理数量与 0 占用。
- `Esc` / `q` 关闭设置；若从选图弹窗进入设置，关闭后回到原选图弹窗，原目录、筛选与选中项保持不变。
- 面板同时显示当前生效的配置文件路径、缓存文件数量和总占用。
- 英文界面截图见 [assets/screenshots/settings-en.png](assets/screenshots/settings-en.png)。

### 配置目录 / 缓存目录选择弹窗（复用 yazi 风格选图弹窗）

![配置目录选择](assets/screenshots/config-dir.png)

从“配置目录”或“缓存目录”一行进入后，复用同一套三栏 yazi 风格弹窗，只列出目录：

- `↑ ↓` 选择目录；`Enter` / `→` 进入选中的子目录；`←` / `Backspace` 返回上级；直接输入可筛选目录名。
- `Space` 选定**路径栏显示的当前目录**作为新位置。
- `Esc`（筛选为空时）或 `Tab` 取消并返回设置。
- 配置目录模式标题为“选择配置目录”，迁移成功显示“配置已迁移到 …”；目标已有 `config.toml` 或不可写时留在目录弹窗并提示，当前配置不变。
- 缓存目录模式标题为“选择缓存目录”，迁移成功显示“缓存目录已迁移到 …”；无法迁移或目标不可写时留在目录弹窗并提示。
- 目录弹窗会临时交换主选图弹窗状态，取消或完成后恢复原选图弹窗的目录、筛选与选中项。

缓存目录选择使用相同的 yazi 弹窗，只把标题与确认动作换成缓存目录迁移：

![缓存目录选择](assets/screenshots/cache-dir.png)

## 磁盘渲染缓存

### 位置、迁移与引导文件

- 默认目录：`~/Pictures/ymi`（按 `$HOME` 与宿主路径规则拼接；`$HOME` 为空时为 `Pictures/ymi`）。
- **自定义缓存目录**：在设置“缓存目录”一行打开 yazi 目录弹窗，选定目标目录后，现有 `*.ymc` 缓存文件迁移到新目录；旧目录中的非 `.ymc` 文件保持不动，目标目录中的其他文件也不会被删除。
- 位置由默认缓存目录中的 `~/Pictures/ymi/.cache_dir` 引导文件记录；实际缓存目录中只读写 `*.ymc`、`.last_cleanup`，以及可选的 `.cache_dir`（迁回默认目录时删除）。
- **缓存目录与配置目录相互独立**：迁移配置目录不会自动搬动缓存目录；迁移缓存目录也不会改写 `config.toml`。如果手动删除 `.cache_dir` 引导文件，程序回到默认 `~/Pictures/ymi`。
- 设置中的 `c` 清空的是当前生效缓存目录中的 `.ymc` 与 `.last_cleanup`，保留 `.cache_dir` 引导文件和目录内其他文件。

### 内容与复用

- 缓存内容是超采样降采样后的 **RGBA8 像素帧**。文件头为 16 字节（`YMIC` 魔数、格式版本、保留字节、宽、高），后接 `宽 × 高 × 4` 字节像素；不压缩，读写直接。
- 缓存键：格式版本、用途（`tui-main` / `tui-picker` / `tui-sixel` / `tui-iterm` / `stream`）、源文件路径、大小、纳秒修改时间、inode、源尺寸、`ViewTransform`、输出像素尺寸及背景/棋盘格/压暗/超采样参数，经 SHA-256 生成文件名。源图变化或视图参数变化会命中新的键。
- 覆盖范围：TUI 的 Kitty 主图与选图预览、iTerm2/Sixel 覆盖层，以及流式输出各协议的像素渲染（含字符回退缓冲）。TUI 的半块/ASCII 预览仍直接绘制到字符网格，不经磁盘缓存。
- 未命中时渲染并原子写入；命中时直接读取校验头部与尺寸，刷新修改时间后返回，跳过双线性重采样与超采样。单个缓存条目大于上限时不写入。
- 流式命令与 TUI 启动时都会通过 `resolve_cache_dir` 读取当前缓存目录；迁移后的下一次流式输出与覆盖层渲染立即使用新目录。

### 上限与清理

- `cache_max_mb` 在每次写入后按修改时间从旧到新淘汰；`cache_ttl_hours` 在启动、流式命令开始及 TUI 运行期间（约每分钟检查一次 marker）按周期执行，删除过期文件后再压到大小上限。
- `.last_cleanup` 记录上次清理的 Unix 秒时间，用于控制 `cache_cleanup_hours`；`0` 关闭自动清理。清理标记位于当前生效的缓存目录。
- 高像素密度终端或频繁旋转缩放会产生较大的 `.ymc`，请按磁盘空间调整保存时间与上限。
