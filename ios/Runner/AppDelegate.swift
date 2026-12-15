import AVFoundation
import Flutter
import Photos
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var media: MediaChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SnapSweepMedia") {
      media = MediaChannel(messenger: registrar.messenger())
    }
  }
}

// "snapsweep/media": on-device video compression (Android twin: MainActivity.kt).
final class MediaChannel {
  private let channel: FlutterMethodChannel
  // Short side of the compressed copy; smaller videos keep their size.
  private static let targetShortSide = 1080
  // A copy must be at least 20% smaller to be worth keeping.
  private static let maxRatio = 0.8

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "snapsweep/media", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return }
      switch call.method {
      case "isTestFlight":
        // TestFlight (and sandbox) installs; App Store installs say "receipt".
        result(Bundle.main.appStoreReceiptURL?.lastPathComponent == "sandboxReceipt")
      case "compressVideo":
        let args = call.arguments as? [String: Any] ?? [:]
        guard let id = args["id"] as? String else {
          result(["outcome": "failed"])
          return
        }
        let bytes = (args["bytes"] as? NSNumber)?.int64Value ?? 0
        self.compress(id: id, originalBytes: bytes, result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func compress(id: String, originalBytes: Int64, result: @escaping FlutterResult) {
    guard let asset = PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil).firstObject
    else {
      result(["outcome": "failed"])
      return
    }
    let options = PHVideoRequestOptions()
    options.isNetworkAccessAllowed = true
    options.deliveryMode = .highQualityFormat
    options.version = .current

    PHImageManager.default().requestAVAsset(forVideo: asset, options: options) {
      avAsset, _, _ in
      DispatchQueue.main.async {
        guard let avAsset else {
          result(["outcome": "failed"])
          return
        }
        let shortSide = min(asset.pixelWidth, asset.pixelHeight)
        let preset =
          shortSide > Self.targetShortSide
          ? AVAssetExportPresetHEVC1920x1080 : AVAssetExportPresetHEVCHighestQuality
        guard let export = AVAssetExportSession(asset: avAsset, presetName: preset) else {
          result(["outcome": "failed"])
          return
        }
        let output = FileManager.default.temporaryDirectory
          .appendingPathComponent("compress-\(UUID().uuidString).mov")
        export.outputURL = output
        export.outputFileType = .mov

        let timer = Timer.scheduledTimer(withTimeInterval: 0.4, repeats: true) {
          [weak self] _ in
          self?.channel.invokeMethod(
            "compressProgress", arguments: ["id": id, "progress": Double(export.progress)])
        }
        export.exportAsynchronously {
          DispatchQueue.main.async {
            timer.invalidate()
            guard export.status == .completed else {
              try? FileManager.default.removeItem(at: output)
              result(["outcome": "failed"])
              return
            }
            self.save(output, like: asset, originalBytes: originalBytes, result: result)
          }
        }
      }
    }
  }

  // Saves the copy with the original's date, place and favorite flag.
  private func save(
    _ file: URL, like original: PHAsset, originalBytes: Int64, result: @escaping FlutterResult
  ) {
    let attributes = try? FileManager.default.attributesOfItem(atPath: file.path)
    let bytes = (attributes?[.size] as? NSNumber)?.int64Value ?? 0
    if bytes <= 0 || (originalBytes > 0 && Double(bytes) > Double(originalBytes) * Self.maxRatio) {
      try? FileManager.default.removeItem(at: file)
      result(["outcome": "notSmaller"])
      return
    }

    var placeholder: PHObjectPlaceholder?
    PHPhotoLibrary.shared().performChanges({
      let request = PHAssetCreationRequest.forAsset()
      let options = PHAssetResourceCreationOptions()
      options.shouldMoveFile = true
      request.addResource(with: .video, fileURL: file, options: options)
      request.creationDate = original.creationDate
      request.location = original.location
      request.isFavorite = original.isFavorite
      placeholder = request.placeholderForCreatedAsset
    }) { success, _ in
      DispatchQueue.main.async {
        try? FileManager.default.removeItem(at: file)
        if success, let newId = placeholder?.localIdentifier {
          result(["outcome": "compressed", "id": newId, "bytes": bytes])
        } else {
          result(["outcome": "failed"])
        }
      }
    }
  }
}
