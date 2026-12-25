import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

/// One day as the home screen widget shows it. The same sums as Today:
/// activity counts against what was eaten, never below zero.
@immutable
class WidgetDay {
  const WidgetDay({
    required this.day,
    required this.eaten,
    required this.burned,
    required this.goal,
  });

  /// The widget keeps showing the last numbers it got until the app is opened
  /// again, so it has to know which day they are of: after midnight nothing
  /// is logged yet.
  final DateTime day;
  final double eaten;
  final double burned;
  final int goal;

  int get net => (eaten - burned).clamp(0.0, double.infinity).round();

  /// `2026-12-25`, as `LocalDate.toString()` writes it.
  String get dayKey =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';
}

/// Keeps the home screen widget up to date and hears its "log food" button.
class WidgetService {
  WidgetService._();
  static final instance = WidgetService._();

  static const _appGroupId = 'group.com.zibaentertainment.simplePlate';
  static const _iOSWidgetName = 'CalorieWidget';
  static const _androidWidgetName =
      'com.zibaentertainment.simple_plate.CalorieWidgetProvider';

  Future<void> init() async {
    await HomeWidget.setAppGroupId(_appGroupId);
  }

  /// Whole numbers under their own names, read in CalorieWidgetProvider.kt.
  /// The plugin stores a double as the bits of a Long, which is what the
  /// widget choked on up to 2.3.0.
  Future<void> update(WidgetDay day) async {
    try {
      await Future.wait([
        HomeWidget.saveWidgetData<String>('day', day.dayKey),
        HomeWidget.saveWidgetData<int>('net', day.net),
        HomeWidget.saveWidgetData<int>('burned', day.burned.round()),
        HomeWidget.saveWidgetData<int>('goal_calories', day.goal),
      ]);
      await HomeWidget.updateWidget(
        iOSName: _iOSWidgetName,
        // `androidName` would get the package name put in front of it again.
        qualifiedAndroidName: _androidWidgetName,
      );
    } catch (e) {
      debugPrint('WidgetService.update: $e');
    }
  }

  /// Runs [onLog] when the widget's "log food" button opened the app, and each
  /// time it is tapped while the app is running.
  StreamSubscription<Uri?> listen(VoidCallback onLog) {
    void open(Uri? link) {
      if (link?.host == 'log') onLog();
    }

    HomeWidget.initiallyLaunchedFromHomeWidget().then(open).catchError((e) {
      debugPrint('WidgetService.listen: $e');
    });
    return HomeWidget.widgetClicked.listen(open);
  }
}
