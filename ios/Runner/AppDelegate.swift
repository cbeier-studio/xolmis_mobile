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
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "IncomingFileHandler") {
      IncomingFileHandler.register(with: registrar)
    }
  }
}

/// Bridges incoming JSON files opened via iOS Files, Share Sheet, or AirDrop to Flutter.
final class IncomingFileHandler: NSObject, FlutterPlugin, FlutterSceneLifeCycleDelegate, FlutterStreamHandler {
  private static let methodChannelName = "studio.cbeier.xolmis/incoming_file"
  private static let eventChannelName = "studio.cbeier.xolmis/incoming_file_events"
  private static let incomingDirName = "incoming_files"
  private static let staleFileMaxAge: TimeInterval = 24 * 60 * 60
  private static let maxJsonFileBytes: Int64 = 50 * 1024 * 1024

  private let ioQueue = DispatchQueue(label: "studio.cbeier.xolmis.incoming_file.io", qos: .userInitiated)
  private var eventSink: FlutterEventSink?
  private var pendingIncomingFile: [String: String]?

  static func register(with registrar: FlutterPluginRegistrar) {
    let instance = IncomingFileHandler()
    instance.cleanupStaleIncomingFiles()

    let methodChannel = FlutterMethodChannel(
      name: methodChannelName,
      binaryMessenger: registrar.messenger()
    )
    registrar.addMethodCallDelegate(instance, channel: methodChannel)

    let eventChannel = FlutterEventChannel(
      name: eventChannelName,
      binaryMessenger: registrar.messenger()
    )
    eventChannel.setStreamHandler(instance)

    registrar.addApplicationDelegate(instance)
    registrar.addSceneDelegate(instance)
  }

  // MARK: - FlutterPlugin

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getInitialFile":
      ioQueue.async { [weak self] in
        guard let self = self else {
          DispatchQueue.main.async { result(nil) }
          return
        }
        let payload = self.pendingIncomingFile
        self.pendingIncomingFile = nil
        DispatchQueue.main.async {
          result(payload)
        }
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - FlutterStreamHandler

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    eventSink = events
    ioQueue.async { [weak self] in
      guard let self = self, let payload = self.pendingIncomingFile else { return }
      self.pendingIncomingFile = nil
      DispatchQueue.main.async {
        self.eventSink?(payload)
      }
    }
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }

  // MARK: - FlutterSceneLifeCycleDelegate

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions?
  ) -> Bool {
    guard let url = connectionOptions?.urlContexts.first?.url else {
      return false
    }
    return enqueueIncomingFileURL(url)
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
    guard let url = URLContexts.first?.url else {
      return false
    }
    return enqueueIncomingFileURL(url)
  }

  // MARK: - FlutterApplicationLifeCycleDelegate (fallback for non-scene launches)

  func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [AnyHashable: Any] = [:]
  ) -> Bool {
    if let url = launchOptions[UIApplication.LaunchOptionsKey.url] as? URL {
      _ = enqueueIncomingFileURL(url)
    }
    return true
  }

  func application(
    _ application: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    return enqueueIncomingFileURL(url)
  }

  // MARK: - File Staging

  private func enqueueIncomingFileURL(_ url: URL) -> Bool {
    guard url.isFileURL else {
      return false
    }

    let didStartAccessing = url.startAccessingSecurityScopedResource()

    ioQueue.async { [weak self] in
      defer {
        if didStartAccessing {
          url.stopAccessingSecurityScopedResource()
        }
      }

      guard let self = self, let payload = self.stageIncomingFileURL(url) else { return }
      DispatchQueue.main.async {
        if let sink = self.eventSink {
          sink(payload)
        } else {
          self.ioQueue.async {
            self.pendingIncomingFile = payload
          }
        }
      }
    }

    return true
  }

  private func stageIncomingFileURL(_ url: URL) -> [String: String]? {
    let fileManager = FileManager.default
    guard let appSupportDir = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
      return nil
    }

    let incomingDir = appSupportDir.appendingPathComponent(Self.incomingDirName, isDirectory: true)
    do {
      try fileManager.createDirectory(at: incomingDir, withIntermediateDirectories: true)
    } catch {
      NSLog("[XolmisIncomingFile] Failed to create incoming directory: \(error)")
      return nil
    }

    let displayName = url.lastPathComponent.isEmpty ? "imported.json" : url.lastPathComponent
    let safeName = sanitizeFileName(displayName)
    let destinationURL = incomingDir.appendingPathComponent("\(UUID().uuidString)_\(safeName)")

    var coordinationError: NSError?
    var stagedPayload: [String: String]?

    let coordinator = NSFileCoordinator()
    coordinator.coordinate(readingItemAt: url, options: [], error: &coordinationError) { coordinatedURL in
      do {
        let attributes = try fileManager.attributesOfItem(atPath: coordinatedURL.path)
        if let fileSize = attributes[.size] as? NSNumber, fileSize.int64Value > Self.maxJsonFileBytes {
          NSLog("[XolmisIncomingFile] Incoming file exceeds size limit: \(displayName)")
          return
        }

        if fileManager.fileExists(atPath: destinationURL.path) {
          try fileManager.removeItem(at: destinationURL)
        }
        try fileManager.copyItem(at: coordinatedURL, to: destinationURL)
        stagedPayload = [
          "path": destinationURL.path,
          "fileName": displayName,
        ]
      } catch {
        NSLog("[XolmisIncomingFile] Failed to copy incoming file: \(error)")
      }
    }

    if let coordinationError = coordinationError {
      NSLog("[XolmisIncomingFile] File coordination failed: \(coordinationError)")
    }

    // Remove temporary copies placed by iOS into Documents/Inbox after staging.
    if stagedPayload != nil, isInsideDocumentsInbox(url) {
      try? fileManager.removeItem(at: url)
    }

    return stagedPayload
  }

  private func isInsideDocumentsInbox(_ url: URL) -> Bool {
    guard let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
      return false
    }
    let inboxPath = docsDir.appendingPathComponent("Inbox", isDirectory: true).standardizedFileURL.path
    return url.standardizedFileURL.path.hasPrefix(inboxPath + "/")
  }

  private func sanitizeFileName(_ name: String) -> String {
    let invalidCharacters = CharacterSet(charactersIn: "\\/:*?\"<>|")
    let cleaned = name.components(separatedBy: invalidCharacters).joined(separator: "_").trimmingCharacters(in: .whitespacesAndNewlines)
    let base = cleaned.isEmpty ? "imported.json" : cleaned
    return base.lowercased().hasSuffix(".json") ? base : "\(base).json"
  }

  private func cleanupStaleIncomingFiles() {
    ioQueue.async {
      let fileManager = FileManager.default
      guard let appSupportDir = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
        return
      }
      let incomingDir = appSupportDir.appendingPathComponent(Self.incomingDirName, isDirectory: true)
      guard let files = try? fileManager.contentsOfDirectory(
        at: incomingDir,
        includingPropertiesForKeys: [.contentModificationDateKey],
        options: .skipsHiddenFiles
      ) else {
        return
      }

      let cutoff = Date().addingTimeInterval(-Self.staleFileMaxAge)
      for fileURL in files {
        if let values = try? fileURL.resourceValues(forKeys: [.contentModificationDateKey]),
           let modified = values.contentModificationDate,
           modified < cutoff {
          try? fileManager.removeItem(at: fileURL)
        }
      }
    }
  }
}
