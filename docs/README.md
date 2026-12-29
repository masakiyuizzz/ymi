# ymi 文档

面向使用、配置与维护 **ymi**（Blood **0.0.25**）的说明。首次使用可从根目录 [README](../README.md) 开始；界面与 CLI 帮助支持中文 / English。

根目录 [README](../README.md#宣传片) 提供 64.5 秒代码生成的宣传片（内嵌播放）与封面。

| 页面 | 内容 |
| --- | --- |
| [`usage.md`](usage.md) | 命令行参数、chafa 兼容用法、环境变量与显示协议自动回退 |
| [`configuration.md`](configuration.md) | `config.toml`、配置目录与缓存目录的迁移/自定义、设置界面与磁盘渲染缓存 |
| [`tui.md`](tui.md) | 查看器、选图弹窗、设置与 yazi 目录弹窗、防屏闪与终端尺寸 |
| [`architecture.md`](architecture.md) | `src/` 源码结构、渲染与缓存设计、双缓冲覆盖层、路径与迁移实现 |
| [`testing.md`](testing.md) | 66 项测试、PTY 实测与交叉构建检查 |
| [`cross-platform.md`](cross-platform.md) | 跨平台兼容处理、Blood 目标支持与交叉编译结果 |
| [`limitations.md`](limitations.md) | 已知限制与平台注意事项 |
| [`history.md`](history.md) | Git 提交记录 |
| [`releases/README.md`](../releases/README.md) | GitHub 简介、Topics、Release Tag/Title 与手动发布命令；v1.0.0 Release notes 与元数据 |
| [`packaging/README.md`](../packaging/README.md) | 打包脚本、归档结构、校验与各平台构建说明 |

## 目录结构

```text
ymi_blood/
├── blood                           # 环境护栏脚本（固定 Blood 0.0.25）
├── .envrc                          # direnv 环境变量护栏
├── package.blood / package.lock    # Blood 包清单与锁定依赖（v0.0.25）
├── src/                            # 全部 Blood 源码与 *_tests.blood
├── fixtures/                       # 演示与测试图片
├── docs/
│   ├── README.md                   # 本索引
│   ├── assets/blood.svg            # Blood 标志图
│   ├── assets/ymi-code-video-poster.jpg # 宣传片封面
│   ├── assets/screenshots/         # PTY 输出转绘的界面截图
│   └── *.md                        # 使用、配置、TUI、架构、测试、平台文档
├── releases/                       # GitHub 发布元数据与 v1.0.0 Release notes
├── packaging/                      # build-release.sh 与打包说明
├── dist/                           # 本地生成的发布资产（.gitignore 忽略）
├── README.md
├── AGENTS.md
└── LICENSE
```

文档格式沿用仓库 `blood-dev` 的组织方式：根目录 README 作为入口，`docs/README.md` 作为文档索引，具体主题拆分为独立页面，图片资源集中放在 `docs/assets/`。
