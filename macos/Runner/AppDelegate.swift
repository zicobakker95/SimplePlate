import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  // The menu bar (Base.lproj/MainMenu.xib). What a command does is decided on
  // the Flutter side, lib/screens/mac/mac_shell.dart.
  @IBAction func showSettings(_ sender: Any?) { MacChannel.send("settings") }
  @IBAction func logFood(_ sender: Any?) { MacChannel.send("logFood") }
  @IBAction func quickAdd(_ sender: Any?) { MacChannel.send("quickAdd") }
  @IBAction func searchFoods(_ sender: Any?) { MacChannel.send("logFood") }
  @IBAction func backUp(_ sender: Any?) { MacChannel.send("backUp") }
  @IBAction func restoreBackup(_ sender: Any?) { MacChannel.send("restoreBackup") }
  @IBAction func exportCsv(_ sender: Any?) { MacChannel.send("exportCsv") }
  @IBAction func showToday(_ sender: Any?) { MacChannel.send("today") }
  @IBAction func showHistory(_ sender: Any?) { MacChannel.send("history") }
  @IBAction func showGoals(_ sender: Any?) { MacChannel.send("goals") }
  @IBAction func goToToday(_ sender: Any?) { MacChannel.send("goToToday") }
  @IBAction func previousDay(_ sender: Any?) { MacChannel.send("previousDay") }
  @IBAction func nextDay(_ sender: Any?) { MacChannel.send("nextDay") }
}

/// The commands are grey while there is no diary to use them on: during the
/// first start and under a dialog.
extension AppDelegate: NSMenuItemValidation {
  func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
    return MacChannel.takesCommands
  }
}

/// Between the Mac window and the Flutter app: menu bar commands go in, the
/// app's own light or dark choice comes out, so that the title bar and the
/// Save and Open panels wear the same look.
enum MacChannel {
  private static var channel: FlutterMethodChannel?
  private(set) static var takesCommands = false

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "platesimple/mac", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "appearance":
        switch call.arguments as? String {
        case "light": NSApp.appearance = NSAppearance(named: .aqua)
        case "dark": NSApp.appearance = NSAppearance(named: .darkAqua)
        default: NSApp.appearance = nil
        }
        result(nil)
      case "takesCommands":
        takesCommands = call.arguments as? Bool ?? false
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    self.channel = channel
  }

  static func send(_ command: String) {
    channel?.invokeMethod(command, arguments: nil)
  }
}
