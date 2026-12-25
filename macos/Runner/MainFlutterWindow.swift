import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    // The app's own linen or espresso until the first frame is there.
    flutterViewController.backgroundColor = NSColor(name: nil) { appearance in
      appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
        ? NSColor(srgbRed: 0x15 / 255.0, green: 0x13 / 255.0, blue: 0x0F / 255.0, alpha: 1)
        : NSColor(srgbRed: 0xF6 / 255.0, green: 0xF1 / 255.0, blue: 0xE7 / 255.0, alpha: 1)
    }
    self.contentViewController = flutterViewController

    // The app draws up to the top edge; the window buttons lie over the
    // sidebar, which keeps its first 38 points free for them.
    self.titlebarAppearsTransparent = true
    self.titleVisibility = .hidden
    self.styleMask.insert(.fullSizeContentView)

    // Opens at 1180x780, never smaller than 760x600, and remembers its size and
    // place between launches. Full screen: the green button, View > Enter Full
    // Screen or Control-Command-F.
    self.contentMinSize = NSSize(width: 760, height: 600)
    self.setContentSize(NSSize(width: 1180, height: 780))
    self.center()
    self.setFrameAutosaveName("PlateSimpleMainWindow")
    self.collectionBehavior.insert(.fullScreenPrimary)

    RegisterGeneratedPlugins(registry: flutterViewController)
    MacChannel.register(with: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }
}
