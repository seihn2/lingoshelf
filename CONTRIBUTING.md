# 贡献与本地构建指南

欢迎向 [LingoShelf](https://github.com/seihn2/lingoshelf) 提交问题反馈与代码改进。仓库默认分支为 `main`，当前发布面向 Android 平台。

## 本地环境要求

本地开发与构建需要准备以下工具链。

- Flutter 3.47.2
- JDK 17
- Android SDK 36
- NDK 28.2.13676358
- Node
- git

## 拉取代码与生成文件

克隆仓库后，在仓库根目录依次执行依赖安装、多语言文件生成与代码生成命令。

```bash
git clone https://github.com/seihn2/lingoshelf.git
cd lingoshelf
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
```

## 运行测试与构建调试包

提交改动前请运行 Flutter 测试与 EPUB spine 脚本测试，并确认 Android 调试包能够正常编译。

```bash
flutter test
node --test test/epub_spine_test.mjs
flutter build apk --debug
```

## 签名与持续集成说明

发布签名私钥不保存在仓库中。仓库内的工作流 [.github/workflows/lingoshelf-android.yml](.github/workflows/lingoshelf-android.yml) 仅用于构建未签名产物，不生成带发布签名的安装包。

## 提交 Issue 与 Pull Request

- 提交缺陷或建议前，请先查阅 [故障排查](docs/troubleshooting.md) 与 [问题分类](docs/issue-triage.md)
- 改动请基于 `main` 分支切出新分支，每次 Pull Request 尽量聚焦单一问题或功能
- 请勿在提交记录、测试文件或截图中包含个人 API key、WebDAV 密码或私密书籍内容
- 本项目基于 [Anx Reader](https://github.com/Anxcye/anx-reader) 1.15.0 Beta 3 独立维护，提交代码时请保留原作者 Anxcye 的 MIT 版权头与第三方字库、词库原许可证，详见 [LICENSE](LICENSE)

返回 [项目首页](README.md)。
