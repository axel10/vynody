# Windows 应用内更新

## 目标和方案

共享代理的用户会共用 GitHub API 限额。将安装包信息和更新日志放入已有的 `updates.json`，客户端只读一次清单即可显示更新，不再查询 Releases API。

- 发布成功后，`scripts/update_manifest.py` 只处理 `new_assets` 中匹配当前版本的 Windows 包。保留 `version` 和 `url`，新增 `assets.portable`、`assets.setup` 的 `size` 和 `sha256`，以及可选的 `releaseNotes.zh` 和 `releaseNotes.en`。未构建的平台和另一个通道保持不变。
- Windows GitHub Release 版根据安装方式选择包，从官方标签构造直链。旧清单、缺少校验信息或无法识别安装方式时，保留手动下载。Microsoft Store 和其他平台沿用原流程。
- 后台下载完成后验证大小和摘要。用户选择重启或真正退出时，随包的 `VynodyUpdater.exe` 再次校验并锁定文件，等播放器正常退出后安装。最小化到托盘不会触发更新。
- ZIP 版暂存新文件并在冲突时恢复。安装版沿用 Inno Setup 的安装路径和权限范围，可能触发 UAC。按发行清单清理废弃文件，受保护或锁定的文件可能保留。首次安装带更新程序的版本仍需手动升级。

## 验证

```powershell
python -m unittest scripts.test_update_manifest scripts.test_carry_over_release_assets scripts.test_windows_updater
flutter test test/app_update_service_test.dart test/windows_update_service_test.dart test/windows_update_controller_test.dart
flutter analyze lib
flutter build windows --release
```

原生测试只使用隔离目录、测试互斥体和临时注册表项。将 `ISCC` 指向 Inno Setup 编译器，确保 `dart` 在 PATH 中或设置 `DART`，可覆盖真实安装包和 Dart 交接。
