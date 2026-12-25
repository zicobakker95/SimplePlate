import 'package:flutter/widgets.dart';

import '../../platform_caps.dart';
import '../mac/mac_shell.dart';
import 'home_shell.dart';

/// The app itself, once the onboarding is done.
Widget appHome() => PlatformCaps.desktop ? const MacShell() : const HomeShell();
