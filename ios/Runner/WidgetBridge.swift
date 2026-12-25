import Flutter
import WidgetKit

/// The iPhone side of WidgetService (lib/services/widget_service.dart): hands
/// the day to the home screen widget and passes on what is tapped there.
final class WidgetBridge: NSObject, FlutterPlugin, FlutterSceneLifeCycleDelegate {
  private let channel: FlutterMethodChannel
  /// Dart asks once for the link that opened the app; before that there is
  /// nobody to tell.
  private var listening = false
  private var waiting: String?

  static func register(with registrar: FlutterPluginRegistrar) {
    let bridge = WidgetBridge(registrar.messenger())
    registrar.addMethodCallDelegate(bridge, channel: bridge.channel)
    registrar.addSceneDelegate(bridge)
  }

  private init(_ messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "platesimple/widget", binaryMessenger: messenger)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "save":
      let status = WidgetDay.save(call.arguments as? String ?? "")
      guard status == errSecSuccess else {
        result(FlutterError(code: "keychain", message: "\(status)", details: nil))
        return
      }
      WidgetCenter.shared.reloadAllTimelines()
      result(nil)
    case "opened":
      listening = true
      result(waiting)
      waiting = nil
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions?
  ) -> Bool {
    open(options?.urlContexts)
  }

  func scene(_ scene: UIScene, openURLContexts contexts: Set<UIOpenURLContext>) -> Bool {
    open(contexts)
  }

  /// True for a link of our own, so that Flutter doesn't open a page for it.
  private func open(_ contexts: Set<UIOpenURLContext>?) -> Bool {
    guard let link = contexts?.first(where: { $0.url.scheme == "platesimple" })?.url else { return false }
    if listening {
      channel.invokeMethod("open", arguments: link.absoluteString)
    } else {
      waiting = link.absoluteString
    }
    return true
  }
}
