# Windows 应用内更新

## 目标

GitHub 版在「关于」页面显示对应版本的发布说明，用户主动下载后可选择立即重启更新或退出时更新。播放和下载可同时进行。保留手动前往 Releases 的入口。Microsoft Store 和其他平台沿用原有流程。

## 更新流程

1. 复用现有稳定版和测试版清单。打开更新界面时，根据清单中的官方标签读取 GitHub Release，并严格匹配 Windows 的版本、包名、下载地址、大小和 SHA-256。缺少校验信息时仅提供手动下载。
2. 由 Riverpod 管理下载、进度、取消、重试及本次运行中的退出更新选择。离开设置页继续下载。忽略版本、切换至不再适用的通道或取消会清除相关任务。
3. 在 Windows 构建中打包一个独立的更新程序。用 Inno Setup 的卸载注册表项及安装路径区分当前用户安装、所有用户安装与 ZIP 便携版。沿用系统 .NET Framework 的编译器及压缩库。
4. 仅在用户要求重启或真正退出时启动更新程序的临时副本。更新程序核对父进程和安装方式、再次校验下载包，等播放器保存播放状态、关闭数据库并退出后再安装。隐藏至托盘不触发安装。
5. 安装版用原 Inno Setup 安装范围和目录。便携版将解压内容暂存，更新应用文件，保留无关文件，失败时还原。仅在要求重启时打开播放器。清理下载与更新过程中产生的旧文件。

## 发布与兼容性

Windows x64 Release 构建会把 `VynodyUpdater.exe` 和 `data/vynody-files.txt` 放入发行目录，现有 ZIP 打包命令和 Inno Setup 脚本都会包含这两个文件。第一次升级到带更新程序的版本仍需手动安装。仅 GitHub 渠道的 Windows Release 构建启用应用内更新。

校验依据是通过 HTTPS 获取的 GitHub Release 资产摘要，未引入独立的发布签名。GitHub API 限流、缺少摘要、安装类型不明确或便携版目录不可写时，仍可打开发布页。所有用户安装可能触发 Windows 提权提示。更新程序不会为清理旧文件单独提权，受保护或被占用的旧文件可能保留。

更新程序在收到播放器的确认并等待其正常退出后才会替换文件。若替换失败，下次启动会检查临时标记并提示用户重试。清理范围限于更新任务文件和发行清单中的应用文件。独立的用户配置及媒体库目录不参与替换。

## 验证

- 测试稳定版与测试版、错误版本或来源、非匹配平台、资产缺失和摘要异常。
- 验证中途取消、网络错误、下载完成、退出时更新、取消安排及立即重启。
- 在隔离的 Windows 测试目录验证 ZIP 和安装程序交接，包括等待父进程退出、失败恢复、保留用户文件和含空格、中文的路径。

```powershell
flutter analyze lib
flutter test test/app_update_service_test.dart test/windows_update_service_test.dart test/windows_update_controller_test.dart
python scripts/test_windows_updater.py -v
flutter build windows --release
```

原生测试使用独立的临时目录、互斥体和临时注册表项。将 `ISCC` 环境变量指向 Inno Setup 的 `ISCC.exe` 可运行真实安装包测试。确保 `dart` 在 PATH 中或用 `DART` 指定 SDK 可执行文件即可验证 Dart 进程与更新程序的交接。
