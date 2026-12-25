import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// What this build of PlateSimple can do on the platform it runs on.
///
/// The Mac App Store edition shares the iOS record (universal purchase), the
/// Premium products and the diary, but it has a layout of its own, and some
/// things only a phone has:
///
///  * **Firebase, ads and the consent form**: there is no Firebase app and no
///    AdMob SDK for the Mac. Nothing of it is ever started there, so the only
///    thing the Mac asks the network for is food.
///  * **Apple Health**: doesn't exist on a Mac.
///  * **The camera**: a Mac has no barcode camera worth holding a jar in front
///    of. A barcode is typed there, or read with a USB scanner.
///  * **The home screen widget and haptics.**
///
/// Read from [defaultTargetPlatform], not dart:io, so tests can flip it with
/// `debugDefaultTargetPlatformOverride = TargetPlatform.macOS`.
abstract final class PlatformCaps {
  static TargetPlatform get _p => defaultTargetPlatform;

  /// The Mac App Store edition.
  static bool get isMac => !kIsWeb && _p == TargetPlatform.macOS;

  /// Sold through Apple (iPhone, iPad, Mac): the App Store's product ids,
  /// links and terms, never Google Play's (App Review guideline 2.3.10).
  static bool get appleStore =>
      !kIsWeb && (_p == TargetPlatform.iOS || _p == TargetPlatform.macOS);

  /// Analytics, Crashlytics and Remote Config.
  static bool get firebase => !isMac;

  /// Banners, interstitials, rewarded unlocks and the consent they need.
  static bool get ads => !isMac;

  /// Apple Health or Health Connect.
  static bool get health => !isMac;

  /// The widget on the home screen.
  static bool get homeWidget => !isMac;

  /// Barcodes read with the camera.
  static bool get camera => !isMac;

  static bool get haptics => !isMac;

  /// The window with a sidebar, dialogs instead of sheets, hover and the
  /// keyboard shortcuts.
  static bool get desktop => isMac;
}

/// Haptic feedback that is silent where there is none.
abstract final class Haptics {
  static void selection() {
    if (PlatformCaps.haptics) HapticFeedback.selectionClick();
  }
}
