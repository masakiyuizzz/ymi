# ymi_blood

终端图片查看器 `ymi`（Blood 0.0.25 锁定）。改代码前先读 `README.md`、`docs/README.md` 与 `package.lock`。

- 编译器与依赖：只使用 Blood **0.0.25** 及 `v0.0.25` 官方包（`terminal`、`image`、`ui.tokens`、`ansi`）；不要引入工作区 `blood-dev` 中 0.0.26 预发布 API；文档组织可参考 `blood-dev` 的 `docs/` 结构。
- 环境护栏：在仓库根目录用 `./blood` 执行所有 Blood 命令（脚本固定 `BLOOD_TOOLCHAIN=0.0.25` 并直接调用 `~/.blood/toolchains/v0.0.25/blood`）；等价写法为 `BLOOD_TOOLCHAIN=0.0.25 blood ...`。不要执行 `blood toolchain use`、`blood pkg update`、`blood rewrite --to`、`BLOOD_TOOLCHAIN=local`，也不要修改 `package.blood` 的 `toolchain` 或 `package.lock` 的 `v0.0.25` 引用。
- 命令：`./blood pkg fetch`、`./blood check`、`./blood test`、`./blood lint`、`./blood build ymi_blood.main -o ymi`。
- 结构：`package.blood` 的 `src: "src"` 加载 `src/*.blood`（全部源码与 `*_tests.blood`）；`fixtures/` 保留在根目录；文档在 `docs/`（索引 `docs/README.md`），图片资源在 `docs/assets/`（Blood 标志 `docs/assets/blood.svg`、截图 `docs/assets/screenshots/`）。
- 核心模块：`image_ops.blood`（变换/重采样）、`protocols.blood`（Kitty/iTerm2/Sixel/字符回退）、`stream.blood`（流式）、`picker.blood` + `tui_draw.blood` + `tui_app.blood`（TUI）、`config.blood` / `cache.blood` / `i18n.blood` / `text_util.blood`、`cli*.blood`、`theme.blood`。
- 约定：用户输出与提示支持中文 / English 双语，默认中文；用户可见符号不用 emoji；新逻辑需补测试并保持 `./blood check`、`./blood test` 通过；更新文档时同步 `README.md` 与对应 `docs/` 页面。
- `ymi` 构建产物已在 `.gitignore`；不要把 `/tmp` 验证脚本或缓存提交进仓库。
