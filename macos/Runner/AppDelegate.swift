import AVFoundation
import Cocoa
import FlutterMacOS
import scoped_file_access

@main
class AppDelegate: FlutterAppDelegate {
  private var videoCoverChannel: FlutterMethodChannel?

  override func applicationDidFinishLaunching(_ notification: Notification) {
    super.applicationDidFinishLaunching(notification)
    if let controller = mainFlutterWindow?.contentViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "vynody/video_cover",
        binaryMessenger: controller.engine.binaryMessenger
      )
      channel.setMethodCallHandler { call, result in
        guard call.method == "extractFirstFrame" else {
          result(FlutterMethodNotImplemented)
          return
        }
        guard let args = call.arguments as? [String: Any],
              let path = args["path"] as? String, !path.isEmpty else {
          result(FlutterError(code: "invalid_args", message: "Missing 'path'", details: nil))
          return
        }
        let maxDimension = (args["maxDimension"] as? Int) ?? 1024
        DispatchQueue.global(qos: .userInitiated).async {
          let url = URL(fileURLWithPath: path)
          let asset = AVURLAsset(url: url)
          let generator = AVAssetImageGenerator(asset: asset)
          generator.appliesPreferredTrackTransform = true
          if maxDimension > 0 {
            generator.maximumSize = CGSize(width: maxDimension, height: maxDimension)
          }
          do {
            let cgImage = try generator.copyCGImage(at: .zero, actualTime: nil)
            let rep = NSBitmapImageRep(cgImage: cgImage)
            let data = rep.representation(using: .jpeg, properties: [.compressionFactor: 0.92])
            DispatchQueue.main.async {
              result(data.map { FlutterStandardTypedData(bytes: $0) })
            }
          } catch {
            DispatchQueue.main.async {
              result(FlutterError(code: "extract_failed", message: error.localizedDescription, details: nil))
            }
          }
        }
      }
      videoCoverChannel = channel
    }
  }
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
