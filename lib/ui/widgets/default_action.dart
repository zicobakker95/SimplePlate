import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Mac only: Return presses the main button of a dialog and Escape closes it,
/// wherever the focus is, unless what has the focus wants the key for itself.
///
/// Every filled button inside reports itself through [DefaultAction]; the
/// last one, at the bottom of the dialog, is the main one.
class DefaultActionScope extends StatefulWidget {
  const DefaultActionScope({super.key, required this.child});

  final Widget child;

  @override
  State<DefaultActionScope> createState() => _DefaultActionScopeState();
}

class _DefaultActionScopeState extends State<DefaultActionScope> {
  final _node = FocusNode(debugLabel: 'dialog', skipTraversal: true);
  final List<_DefaultActionState> _buttons = [];

  @override
  void initState() {
    super.initState();
    // Keys only reach this node once something in the dialog has the focus.
    // A field that asked for it gets it first, and that is settled just after
    // the frame.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => scheduleMicrotask(() {
        if (!mounted) return;
        final chosen = FocusScope.of(context).focusedChild;
        final inside = chosen?.ancestors.contains(_node) ?? false;
        if (!inside) _node.requestFocus();
      }),
    );
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final focused = FocusManager.instance.primaryFocus?.context;
    final text = focused?.findAncestorStateOfType<EditableTextState>();
    // Both keys belong to a Japanese or Chinese word being composed.
    if (text?.textEditingValue.composing.isValid ?? false) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter:
        final own = text == null
            ? !_node.hasPrimaryFocus &&
                  focused != null &&
                  Actions.maybeFind<ActivateIntent>(focused) != null
            : text.widget.maxLines != 1;
        final press = _buttons.lastOrNull?.widget.onPressed;
        if (own || press == null) return KeyEventResult.ignored;
        press();
      case LogicalKeyboardKey.escape:
        // Without this a Scaffold in the dialog keeps the key to itself.
        final route = ModalRoute.of(context);
        // An open right-click menu closes first. Nothing else tells if it is.
        // ignore: invalid_use_of_visible_for_testing_member
        final menu = text?.selectionOverlay?.toolbarIsVisible ?? false;
        if (menu || route == null || !route.barrierDismissible) {
          return KeyEventResult.ignored;
        }
        Navigator.maybePop(context);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _node,
    onKeyEvent: _onKey,
    child: _Scope(state: this, child: widget.child),
  );
}

class _Scope extends InheritedWidget {
  const _Scope({required this.state, required super.child});
  final _DefaultActionScopeState state;

  @override
  bool updateShouldNotify(_Scope old) => state != old.state;
}

/// Tells the [DefaultActionScope] around it that Return presses this button.
class DefaultAction extends StatefulWidget {
  const DefaultAction({
    super.key,
    required this.onPressed,
    required this.child,
  });

  /// Null while the button is off: Return does nothing then either.
  final VoidCallback? onPressed;
  final Widget child;

  @override
  State<DefaultAction> createState() => _DefaultActionState();
}

class _DefaultActionState extends State<DefaultAction> {
  _DefaultActionScopeState? _scope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = context.dependOnInheritedWidgetOfExactType<_Scope>()?.state;
    if (scope == _scope) return;
    _scope?._buttons.remove(this);
    _scope = scope?.._buttons.add(this);
  }

  @override
  void dispose() {
    _scope?._buttons.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
