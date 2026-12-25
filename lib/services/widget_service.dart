import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';

import '../platform_caps.dart';

typedef WidgetMacro = ({double eaten, int goal});

/// One day as the home screen widget shows it. The same sums as Today:
/// activity counts against what was eaten, never below zero.
@immutable
class WidgetDay {
  const WidgetDay({
    required this.day,
    required this.eaten,
    required this.burned,
    required this.goal,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  /// The widget keeps showing the last numbers it got until the app is opened
  /// again, so it has to know which day they are of: after midnight nothing
  /// is logged yet.
  final DateTime day;
  final double eaten;
  final double burned;
  final int goal;
  final WidgetMacro protein;
  final WidgetMacro carbs;
  final WidgetMacro fat;

  int get net => (eaten - burned).clamp(0.0, double.infinity).round();

  /// `2026-12-25`, as `LocalDate.toString()` writes it.
  String get dayKey =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  /// Read by ios/PlateWidget/WidgetDay.swift.
  Map<String, Object> toJson() {
    Map<String, int> macro(WidgetMacro m) => {
      'eaten': m.eaten.round(),
      'goal': m.goal,
    };
    return {
      'day': dayKey,
      'net': net,
      'goal': goal,
      'protein': macro(protein),
      'carbs': macro(carbs),
      'fat': macro(fat),
    };
  }
}

/// Keeps the home screen widget up to date and hears its "log food" button.
///
/// On Android through the home_widget plugin. That one needs an App Group on
/// an iPhone, so there it goes through ios/Runner/WidgetBridge.swift.
class WidgetService {
  WidgetService._();
  static final instance = WidgetService._();

  static const _androidWidgetName =
      'com.zibaentertainment.simple_plate.CalorieWidgetProvider';
  static const _iPhone = MethodChannel('platesimple/widget');

  bool get _isIPhone => defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> update(WidgetDay day) async {
    if (!PlatformCaps.homeWidget) return;
    try {
      if (_isIPhone) {
        await _iPhone.invokeMethod<void>('save', jsonEncode(day));
      } else {
        await _updateAndroid(day);
      }
    } catch (e) {
      debugPrint('WidgetService.update: $e');
    }
  }

  /// Whole numbers under their own names, read in CalorieWidgetProvider.kt.
  /// The plugin stores a double as the bits of a Long, which is what the
  /// widget choked on up to 2.3.0.
  Future<void> _updateAndroid(WidgetDay day) async {
    await Future.wait([
      HomeWidget.saveWidgetData<String>('day', day.dayKey),
      HomeWidget.saveWidgetData<int>('net', day.net),
      HomeWidget.saveWidgetData<int>('burned', day.burned.round()),
      HomeWidget.saveWidgetData<int>('goal_calories', day.goal),
    ]);
    // `androidName` would get the package name put in front of it again.
    await HomeWidget.updateWidget(qualifiedAndroidName: _androidWidgetName);
  }

  /// Runs [onLog] when the widget's "log food" button opened the app, and each
  /// time it is tapped while the app is running. Call the result to stop.
  VoidCallback listen(VoidCallback onLog) {
    if (!PlatformCaps.homeWidget) return () {};
    void open(Uri? link) {
      if (link?.host == 'log') onLog();
    }

    void failed(Object e) => debugPrint('WidgetService.listen: $e');

    if (_isIPhone) {
      Uri? parse(Object? link) => Uri.tryParse('${link ?? ''}');
      _iPhone.setMethodCallHandler((call) async {
        if (call.method == 'open') open(parse(call.arguments));
      });
      _iPhone
          .invokeMethod<String>('opened')
          .then((link) => open(parse(link)))
          .catchError(failed);
      return () => _iPhone.setMethodCallHandler(null);
    }
    HomeWidget.initiallyLaunchedFromHomeWidget().then(open).catchError(failed);
    return HomeWidget.widgetClicked.listen(open).cancel;
  }
}
