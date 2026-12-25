import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/food_entry.dart';
import '../../services/food_search_service.dart';
import '../../services/food_store.dart';
import '../../ui/kit.dart';
import '../../ui/theme/appearance.dart';
import '../home/day_keeper.dart';
import '../home/home_shell.dart' show TabFadeIn;
import 'food_search_panel.dart';
import 'mac_desk.dart';
import 'mac_files.dart';
import 'mac_goals.dart';
import 'mac_history.dart';
import 'mac_pane.dart';
import 'mac_settings.dart';
import 'mac_sidebar.dart';
import 'mac_today.dart';

/// The menu bar's end of `macos/Runner/AppDelegate.swift`.
const _menuBar = MethodChannel('platesimple/mac');

/// The Mac window: the sidebar with the sections beside it, the menu bar and
/// the keyboard.
class MacShell extends StatefulWidget {
  const MacShell({super.key, this.searchService});

  final FoodSearchService? searchService;

  @override
  State<MacShell> createState() => _MacShellState();
}

class _MacShellState extends State<MacShell> with DayKeeper {
  late final _desk = MacDesk(
    context.read<FoodStore>(),
    searchService: widget.searchService,
  );
  late final AppearanceController _appearance;

  /// Where the focus is while nothing in particular has it, so that the
  /// shortcuts still work.
  final _scope = FocusScopeNode(debugLabel: 'Mac window');

  /// The food list counts as today's only while it is in use; see
  /// FoodFinder.refresh.
  late final AppLifecycleListener _window;

  /// The sections that were opened; they keep their state.
  final _opened = {MacSection.today};

  @override
  void initState() {
    super.initState();
    _window = AppLifecycleListener(onResume: _desk.finder.refresh);
    _menuBar.setMethodCallHandler((call) async => _command(call.method));
    _appearance = context.read<AppearanceController>()
      ..addListener(_dressWindow);
    _dressWindow();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tellMenuBar('takesCommands', ModalRoute.isCurrentOf(context) ?? true);
  }

  @override
  void dispose() {
    _menuBar.setMethodCallHandler(null);
    _tellMenuBar('takesCommands', false);
    _appearance.removeListener(_dressWindow);
    _window.dispose();
    _scope.dispose();
    _desk.dispose();
    super.dispose();
  }

  /// The title bar and the system's own panels follow the app.
  void _dressWindow() => _tellMenuBar('appearance', _appearance.value.name);

  void _tellMenuBar(String method, Object value) => unawaited(
    _menuBar.invokeMethod<void>(method, value).catchError((Object _) {}),
  );

  @override
  void openLog(MealType meal, {DateTime? day}) {
    if (!mounted) return;
    _desk.openDay(day);
    _desk.finder.start(meal: meal);
  }

  /// Runs a command of the menu bar or its shortcut.
  void _command(String command) {
    // A dialog comes first.
    if (!mounted || ModalRoute.isCurrentOf(context) == false) return;
    final finder = _desk.finder;
    switch (command) {
      case 'today':
        _desk.open(MacSection.today);
      case 'history':
        _desk.open(MacSection.history);
      case 'goals':
        _desk.open(MacSection.goals);
      case 'settings':
        _desk.open(MacSection.settings);
      case 'goToToday':
        _desk.goToToday();
      case 'previousDay':
        _desk.step(-1);
      case 'nextDay':
        _desk.step(1);
      case 'logFood':
        _desk.open(MacSection.today);
        finder.open ? finder.focusField(select: true) : finder.start();
      case 'quickAdd':
        _desk.open(MacSection.today);
        quickAdd(context, finder);
      case 'backUp':
        saveBackupFile(context);
      case 'restoreBackup':
        restoreBackupFile(context);
      case 'exportCsv':
        saveCsvFiles(context);
    }
  }

  static const _shortcuts = {
    SingleActivator(LogicalKeyboardKey.digit1, meta: true): 'today',
    SingleActivator(LogicalKeyboardKey.digit2, meta: true): 'history',
    SingleActivator(LogicalKeyboardKey.digit3, meta: true): 'goals',
    SingleActivator(LogicalKeyboardKey.comma, meta: true): 'settings',
    SingleActivator(LogicalKeyboardKey.keyT, meta: true): 'goToToday',
    SingleActivator(LogicalKeyboardKey.bracketLeft, meta: true): 'previousDay',
    SingleActivator(LogicalKeyboardKey.bracketRight, meta: true): 'nextDay',
    SingleActivator(LogicalKeyboardKey.keyF, meta: true): 'logFood',
    SingleActivator(LogicalKeyboardKey.keyN, meta: true): 'logFood',
    SingleActivator(LogicalKeyboardKey.keyN, meta: true, shift: true):
        'quickAdd',
  };

  /// Typing without a field to type in searches for food. A barcode scanner
  /// types too.
  KeyEventResult _typeAhead(FocusNode node, KeyEvent event) {
    final char = event.character;
    if (event is! KeyDownEvent ||
        char == null ||
        char.trim().isEmpty ||
        char.codeUnitAt(0) < 0x20 ||
        char.codeUnitAt(0) == 0x7F ||
        _desk.section != MacSection.today ||
        HardwareKeyboard.instance.isMetaPressed ||
        HardwareKeyboard.instance.isControlPressed) {
      return KeyEventResult.ignored;
    }
    final focus = FocusManager.instance.primaryFocus?.context;
    if (focus?.findAncestorWidgetOfExactType<EditableText>() != null) {
      return KeyEventResult.ignored;
    }
    // The first letter of a Japanese or Chinese word has to reach the input
    // method, and that needs a field.
    final language = Localizations.localeOf(context).languageCode;
    if ((language == 'ja' || language == 'zh') &&
        !RegExp(r'\d').hasMatch(char)) {
      return KeyEventResult.ignored;
    }
    _desk.finder.typeAhead(char);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _desk,
      child: CallbackShortcuts(
        bindings: {
          for (final MapEntry(key: keys, value: command) in _shortcuts.entries)
            keys: () => _command(command),
          const SingleActivator(LogicalKeyboardKey.escape): () {
            if (_desk.section == MacSection.today) {
              _desk.finder.back();
            } else if (_desk.section == MacSection.history) {
              _desk.closeReport();
            }
          },
        },
        child: FocusScope(
          node: _scope,
          autofocus: true,
          onKeyEvent: _typeAhead,
          child: Material(
            color: context.pal.bg,
            child: LayoutBuilder(
              builder: (context, window) {
                final compact = window.maxWidth < 900;
                final sidebar = compact ? kMacIconBar : kMacSidebar;
                final media = MediaQuery.of(context);
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MacSidebar(desk: _desk, compact: compact),
                    Expanded(
                      child: MediaQuery(
                        data: media.copyWith(
                          size: Size(
                            window.maxWidth - sidebar,
                            window.maxHeight,
                          ),
                        ),
                        child: ListenableBuilder(
                          listenable: _desk,
                          builder: (context, sections) => MacScaffold(
                            toastsUnder: _desk.section == MacSection.today
                                ? MacToday.mealColumn
                                : null,
                            body: sections!,
                          ),
                          child: _sections(),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Every section stays alive once opened, but only the visible one ticks
  /// and takes the focus.
  Widget _sections() => ListenableBuilder(
    listenable: _desk,
    builder: (context, _) {
      final current = _desk.section;
      _opened.add(current);
      return Stack(
        children: [
          for (final section in MacSection.values)
            if (_opened.contains(section))
              Offstage(
                key: ValueKey(section),
                offstage: section != current,
                child: TickerMode(
                  enabled: section == current,
                  child: ExcludeFocus(
                    excluding: section != current,
                    child: TabFadeIn(
                      visible: section == current,
                      child: switch (section) {
                        MacSection.today => const MacToday(),
                        MacSection.history => const MacHistory(),
                        MacSection.goals => const MacGoals(),
                        MacSection.settings => const MacSettings(),
                      },
                    ),
                  ),
                ),
              ),
        ],
      );
    },
  );
}
