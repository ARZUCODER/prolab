import 'package:flutter/material.dart';

/// Bu vidjet butun ilovani qayta ishga tushirish uchun ishlatiladi.
/// Uni `main.dart` da `MaterialApp`ning eng yuqori qismiga o'rnating.
class RestartWidget extends StatefulWidget {
  final Widget child;

  const RestartWidget({super.key, required this.child});

  /// Ilovani qayta ishga tushirish uchun statik metod.
  static void restartApp(BuildContext context) {
    context.findAncestorStateOfType<_RestartWidgetState>()?.restartApp();
  }

  @override
  State<RestartWidget> createState() => _RestartWidgetState();
}

class _RestartWidgetState extends State<RestartWidget> {
  Key key = UniqueKey();

  void restartApp() {
    setState(() {
      key = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: key,
      child: widget.child,
    );
  }
}