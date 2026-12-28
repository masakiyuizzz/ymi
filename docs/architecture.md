# 实现结构与设计

## 文件结构

所有 Blood 源码与测试位于 `src/`，由根目录 `package.blood` 的 `src: "src"` 字段加载；`fixtures/` 保留在仓库根目录供测试与截图使用。

| 文件 | 职责 |
|---|---|
| `package.blood` / `package.lock` | Blood 0.0.25 包清单、入口 `ymi_blood.main` 与锁定依赖 |
| `src/main.blood` | 提供宿主服务并调用 CLI 主流程 |
| `src/cli.blood` | 参数解析（含 chafa 兼容参数）、`info` 卡片、路径与修改时间、语言命令、入口分发 |
| `src/cli_output.blood` | 中英错误/提示、`-v`/`--version` 卡片、双语帮助文本 |
| `src/i18n.blood` | `Lang` 枚举、语言解析与选择、加载/选图错误文本、协议徽标、配置目录/文件名/引导文件与缓存默认路径、时长文本 |
| `src/config.blood` | `Config` 结构、TOML 子集解析/原子保存、旧单文件自动迁移、自定义配置目录记忆与迁移（含覆盖保护）、设置预设与循环切换 |
| `src/cache.blood` | `.ymc` RGBA 缓存读写、缓存键、带缓存渲染、体积上限/过期清理、自动清理 marker、自定义缓存目录解析/整目录迁移（`ymi.path`） |
| `src/fs_move.blood` | 整目录移动（同文件系统 rename、跨文件系统递归复制后删除）、路径存在/包含判断、位置引导文件读取与静默清理 |
| `src/text_util.blood` | 宿主路径拆分/拼接、`home_dir` 与 `~` 展开、显示宽度截断、扩展名、体积、大小写与工具函数 |
| `src/theme.blood` | 24 位调色板、压暗、终端单元格样式与 CLI ANSI 着色 |
| `src/image_ops.blood` | `ViewTransform`；旋转包围盒、适应比例、像素坐标系平移约束、双线性重采样、`render_pixels_hq` 超采样/盒式降采样、棋盘格/透明合成 |
| `src/protocols.blood` | 协议枚举与自动选择；Kitty（`z-index`、双缓冲图层编号）、iTerm2、Sixel 编码器；半块/ASCII 网格与流式输出 |
| `src/stream.blood` | 图片加载、终端尺寸探测、`--fit-width`/对齐排版、流式高清输出与缓存复用、当前缓存目录解析 |
| `src/picker.blood` | 目录枚举、筛选视图、选中项、滚动窗口、缩略图与元数据加载、仅目录模式（`only_dirs`） |
| `src/tui_draw.blood` | 查看器页面、页脚、三栏选图弹窗、设置弹窗、配置/缓存目录弹窗、按键说明的内存光栅绘制；`picker_thumb_rect` / `settings_layout` 几何定义 |
| `src/tui_app.blood` | `App` 状态、按键/鼠标状态机、设置调整与保存、配置/缓存目录选择与迁移、`Host` + `Screen` 事件循环、双缓冲 Kitty 覆盖层同步、定期自动清理 |
| `src/image_ops_tests.blood` `src/protocols_tests.blood` `src/cli_tests.blood` `src/tui_tests.blood` `src/feature_tests.blood` | 66 个单元/内存帧测试 |
| `docs/` | 文档索引、专题页、`docs/assets/blood.svg` 标志与 `docs/assets/screenshots/` 截图 |
| `releases/` | GitHub 发布元数据、v1.0.0 Release notes 与手动发布命令示例 |
| `packaging/` | `build-release.sh` 二进制/源码打包脚本与说明；产物写入被忽略的 `dist/` |
| `fixtures/` | 演示与测试图片（PNG/JPEG/GIF/WebP/BMP/QOI/PPM、透明图与损坏文件） |

## 关键设计

- **视图模型**：`ViewTransform { zoom, rotation(0..359), mirror_h, mirror_v, pan_x, pan_y }`；`zoom` 相对“适应窗口”为 1；平移用输出尺寸比例保存。`app_avail_px` 把可用区域换算成 `宽×cell_w × 高×cell_h` 像素后再交给 `clamp_view`/`pan_view`/`zoom_view`，与 `render_pixels` 使用同一坐标系——修复了此前用单元格宽高直接当像素用、导致水平方向被错误钳制为 0 的平移失效问题。
- **高清重采样**：`render_pixels` 对每个目标像素做逆旋转 → 去镜像 → 缩放到源坐标，取 4 邻域双线性样本（预乘 alpha）合成到棋盘格或纯色背景；`render_pixels_hq` 以 `ss×ss` 超采样调用它，再按 `ss×ss` 盒式平均降采样到目标像素，`hq_ss` 在子像素预算内自动选择最大倍数。主预览最多 3×（预算 4,000,000 子像素），选图预览最多 4×（预算 2,500,000），字符块回退最多 4×，流式 Kitty/iTerm2 最多 2×（预算 5,000,000）。TUI 主图不再因弹窗开关压暗或重传，`dim` 固定为 1.0。
- **原生像素目标**：覆盖层与流式 Kitty/iTerm2/Sixel 先按终端单元格像素尺寸取 `avail.w×cell_w × avail.h×cell_h` 作为输出尺寸，再仅以 4,000,000/2,000,000/8,000,000/2,000,000 像素作为防止异常大终端耗尽内存的安全上限；常规 100×30、120×36 终端（10×20 近似单元格）都是逐像素 1:1 渲染。
- **TUI 渲染**：`terminal.Screen` 保存双缓冲网格与差异编码器；每帧重绘到 `u.grid`，由 `u.present(rev)` 输出变化单元格，`Host.show` 负责模式、同步输出与写入；覆盖层字节随后直接 `Host.write`。Kitty 主预览区域的单元格用 `terminal.default_style()` 清成透明默认背景，使低于所有非默认背景的底层图层可透出，而弹窗单元格用不透明底色自然遮挡。
- **双缓冲覆盖层与防屏闪**：`overlay_key` 仅在图片加载、变换、终端尺寸/协议变化时递增；打开/关闭选图、帮助或设置弹窗不再改变主图层键，因此不会重传主图。`picker_overlay_key` 在弹窗选中项、筛选、目录及弹窗切换时递增。Kitty 每层维护当前激活编号：更新时向备用编号（主图 `42001↔42011`，预览 `42003↔42013`）完整发送新图层，随后才删除旧编号；切换为无预览项时直接删除当前预览层。退出前按激活编号清理。
- **配置目录与整目录迁移**：`Config` 字段为 `lang`、`cache_ttl_secs`、`cache_max_bytes`、`cache_cleanup_secs`，以 TOML 子集保存。`resolve_config_file` 先检查默认路径是否为旧版单文件（`path_is_file`），是则读取、删除、创建目录并写入 `config.toml`，失败时恢复旧文件；随后依次读取目录外的 `~/.config/ym/ymi.path` 与旧的目录内 `.config_dir` 引导文件决定当前配置目录。`migrate_config_dir` 把整个当前配置 `ymi/` 目录移动到 `<目标父目录>/ymi/`（先确认目标不存在且不在源目录内部），更新/删除 `ymi.path` 并清理旧引导文件；任一步失败则回滚目录。
- **缓存目录与整目录迁移**：`resolve_cache_dir` 依次读取 `~/Pictures/ymi.path` 与旧的 `~/Pictures/ymi/.cache_dir`，未设置时返回默认缓存目录。`migrate_cache_dir` 同样把整个缓存 `ymi/` 目录（含 `.ymc`、`.last_cleanup` 与其他内容）移动到 `<目标父目录>/ymi/`，更新/删除 `ymi.path` 并清理旧引导文件；失败时回滚目录。`stream.run_stream`、TUI 主循环、覆盖层同步、设置统计与清理均使用解析后的缓存目录。
- **目录选择弹窗**：配置目录和缓存目录共用同一个 yazi 三栏目录弹窗和 `only_dirs` 过滤模式，由 `picker_config_mode` / `picker_cache_mode` 区分确认行为与标题。设置选择目录时临时交换 `picker` 与 `saved_picker` 状态，取消/完成后恢复原选图弹窗状态；`Space` 确认路径栏当前目录并触发对应迁移。
- **双语与缓存**：`tr(lang, zh, en)` 在各界面/CLI 调用点选择双语文本。`cache_file_for` 汇总源图身份与渲染参数生成 SHA-256 文件名；`render_cached` 先尝试读取 `YMIC`+宽高+RGBA8 缓存，命中则刷新 mtime，否则调用 `render_pixels_hq` 并原子写回。`cache_store_rgba` 写入后立即按大小上限淘汰最旧文件；`cache_auto_clean` 用 `.last_cleanup` marker 控制周期清理。
- **跨平台路径**：`text_util.blood` 使用 `std.path` 的宿主规则处理文件名、父目录、拼接、扩展名与绝对路径；`home_dir()` 依次读取 `HOME`、`USERPROFILE`、`HOMEDRIVE+HOMEPATH`；`absolute_path` 使用 `std.path.is_abs`/`join`/`normalize`。
- **chafa 兼容**：`-f/--format`、`-c/--colors` 与旧的 `-p/--protocol` 合并为 `resolved_protocol`；`-f symbols` 按 `-c` 选择 `half/c256/c16/ascii`；`--fit-width` 用 `fit_cells_width` 按最大宽度铺满并允许行数超出窗口；`--align` 支持水平与逗号组合，`--left` 保留为旧别名。
- **Sixel**：颜色映射为 6×6×6 色立方 + 24 级灰阶；按 6 行色带逐颜色层输出，用 `$` 回车、`-` 换带；RLE 写作 `!<次数><字符>`，单段最多 255 并在 2 次以上重复时启用。
- **PNG**：仅 iTerm2 覆盖/流式与测试需要 PNG 时调用 v0.0.25 `image.png_encode`；Kitty 路径不经过 PNG 编码。
