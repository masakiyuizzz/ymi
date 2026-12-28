# ymi_blood

终端图片查看器 `ymi`（Blood 0.0.25 锁定）。改代码前先读 `README.md` 与 `package.lock`。

- 编译器与依赖：只使用 Blood **0.0.25** 及 `v0.0.25` 官方包（`terminal`、`image`、`ui.tokens`、`ansi`）；不要引入工作区 `blood-dev` 中 0.0.26 预发布 API。
- 命令：`blood pkg fetch`、`blood check`、`blood test`、`blood lint`、`blood build ymi_blood.main -o ymi`。
- 结构：`image_ops.blood`（变换/重采样）、`protocols.blood`（Kitty/iTerm2/Sixel/字符回退）、`stream.blood`（流式）、`picker.blood` + `tui_draw.blood` + `tui_app.blood`（TUI）、`cli*.blood`、`theme.blood`、`text_util.blood`；测试在 `*_tests.blood`。
- 约定：所有输出与提示保持简练中文；用户可见符号不用 emoji；新逻辑需补测试并保持 `blood check`、`blood test` 通过。
- `ymi` 构建产物已在 `.gitignore`；不要把 `/tmp` 验证脚本或缓存提交进仓库。
