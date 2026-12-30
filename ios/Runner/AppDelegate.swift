import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "VynodyVideoCoverChannel") {
      let channel = FlutterMethodChannel(
        name: "vynody/video_cover",
        binaryMessenger: registrar.messenger()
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
            let image = UIImage(cgImage: cgImage)
            let data = image.jpegData(compressionQuality: 0.92)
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
    }
  }
}
