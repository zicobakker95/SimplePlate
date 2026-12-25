import 'package:app_settings/app_settings.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';
import '../platform_caps.dart';

/// Opens the page where the system lets the app show notifications, or not:
/// the app's own page on a phone, Notifications in System Settings on a Mac.
Future<void> openNotificationSettings() async {
  if (!PlatformCaps.isMac) {
    return AppSettings.openAppSettings(type: AppSettingsType.notification);
  }
  await launchUrl(
    Uri.parse('x-apple.systempreferences:com.apple.preference.notifications'),
  );
}

/// What to say when the system doesn't let the app show notifications, and
/// the words on the button that opens the place to change it.
extension NotificationsOff on AppLocalizations {
  String get notificationsOff =>
      PlatformCaps.isMac ? macRemindersOff : reminderPermissionDenied;
  String get openNotifications =>
      PlatformCaps.isMac ? macOpenSystemSettings : openSettings;
}
