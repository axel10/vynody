import Cocoa
import FlutterMacOS
import scoped_file_access

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return false
  }

  override func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
    if !flag {
      for window in sender.windows {
        if window.isMiniaturized {
          window.deminiaturize(self)
        }
        window.setIsVisible(true)
        window.makeKeyAndOrderFront(self)
      }
      NSApp.activate(ignoringOtherApps: true)
    }
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  // MARK: - 外部打开文件
  //
  // 只把 URL 交给插件：security scope、书签登记、待投递队列都在
  // `ScopedFileAccessPlugin.handleOpenedFileURLs` 里，和 iOS 走同一份逻辑。
  // 这里不再维护自己的 MethodChannel，也不再需要 Dart 侧事后补登记。

  override func application(_ sender: NSApplication, openFiles filenames: [String]) {
    NSLog("[macOS-Native] openFiles called with: \(filenames)")
    ScopedFileAccessPlugin.handleOpenedFileURLs(
      filenames.map { URL(fileURLWithPath: $0) }
    )
    sender.reply(toOpenOrPrint: .success)
  }

  override func application(_ sender: NSApplication, openFile filename: String) -> Bool {
    NSLog("[macOS-Native] openFile called with: \(filename)")
    ScopedFileAccessPlugin.handleOpenedFileURLs([URL(fileURLWithPath: filename)])
    return true
  }

  override func application(_ application: NSApplication, open urls: [URL]) {
    NSLog("[macOS-Native] open urls called with: \(urls.map { $0.path })")
    ScopedFileAccessPlugin.handleOpenedFileURLs(urls)
  }
}
