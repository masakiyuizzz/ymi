# 发布与 GitHub 元数据

本目录存放可直接粘贴到 GitHub 的 Release 文案与元数据；**创建仓库、设置主题、打 tag 与发布 Release 由维护者手动完成**。

## 当前版本元数据

- **版本**：`1.0.0`
- **Tag**：`v1.0.0`
- **Release Title**：`ymi v1.0.0 — 稳定版`（English: `ymi v1.0.0 — Stable Release`）
- **Prerelease**：否；设为 latest release
- **GitHub 简介（About，推荐）**：
  `A bilingual terminal image viewer in Blood: Kitty/Sixel/iTerm2/half-block rendering, yazi-style picker, chafa-compatible CLI, and render cache.`
- **中文简介备选**：
  `用 Blood 编写的双语终端图片查看器：Kitty/Sixel/iTerm2 高清渲染、yazi 风格选图弹窗、chafa 兼容 CLI 与渲染缓存。`
- **Topics / 标签**：
  `blood-lang` `terminal-image-viewer` `image-viewer` `kitty-graphics-protocol` `sixel` `iterm2` `chafa` `tui` `cli` `bilingual` `yazi-style` `render-cache`
- **Release notes**：`releases/v1.0.0.md`
- **机器可读元数据**：`releases/v1.0.0.json`

## 本地打包产物

运行 `packaging/build-release.sh` 后生成到 `dist/v1.0.0/`（`dist/` 已被 `.gitignore` 忽略）：

- `ymi-v1.0.0-macos-arm64.tar.gz`
- `ymi-v1.0.0-macos-x64.tar.gz`
- `ymi-v1.0.0-source.tar.gz`
- `SHA256SUMS.txt`

Linux / Windows 目标需在目标平台或配置好交叉链接器/SDK 后按 [`packaging/README.md`](../packaging/README.md) 构建。

## 维护者手动发布命令示例

将 `OWNER/REPO` 替换为实际 GitHub 仓库，并把 `v1.0.0` 替换为要发布的版本（需先构建对应 `dist/v<version>/` 产物）：

```sh
gh repo edit OWNER/REPO \
  --description "A bilingual terminal image viewer in Blood: Kitty/Sixel/iTerm2/half-block rendering, yazi-style picker, chafa-compatible CLI, and render cache." \
  --add-topic blood-lang \
  --add-topic terminal-image-viewer \
  --add-topic image-viewer \
  --add-topic kitty-graphics-protocol \
  --add-topic sixel \
  --add-topic iterm2 \
  --add-topic chafa \
  --add-topic tui \
  --add-topic cli \
  --add-topic bilingual \
  --add-topic yazi-style \
  --add-topic render-cache

gh release create v1.0.0 \
  dist/v1.0.0/ymi-v1.0.0-macos-arm64.tar.gz \
  dist/v1.0.0/ymi-v1.0.0-macos-x64.tar.gz \
  dist/v1.0.0/ymi-v1.0.0-source.tar.gz \
  dist/v1.0.0/SHA256SUMS.txt \
  --title "ymi v1.0.0 — 稳定版" \
  --notes-file releases/v1.0.0.md \
  --latest
```

> `gh release create` 会在当前提交上创建 tag（`v1.0.0`）并上传资产；如果已手动创建 tag，可加上 `--verify-tag`。请先把当前版本提交并确保工作区干净，再生成源码包。
