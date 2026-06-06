import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class GlitchText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  const GlitchText({super.key, required this.text, this.style});

  @override
  State<GlitchText> createState() => _GlitchTextState();
}

class _GlitchTextState extends State<GlitchText>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  final _rng = Random();
  String _display = '';
  static const _chars =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789@#\$%&*!';
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _display = widget.text.replaceAll(RegExp(r'.'), '?');
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 50))
      ..addListener(_tick)
      ..repeat();
  }

  void _tick() {
    if (_step >= widget.text.length * 4) {
      _ctrl.stop();
      setState(() => _display = widget.text);
      return;
    }
    final revealed = (_step / 4).floor();
    setState(() {
      _display = widget.text.substring(0, revealed) +
          List.generate(widget.text.length - revealed,
              (_) => _chars[_rng.nextInt(_chars.length)]).join();
    });
    _step++;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _display,
      style: widget.style ??
          TextStyle(
            color: AppColors.cyan,
            fontSize: 32,
            fontWeight: FontWeight.bold,
            letterSpacing: 6,
          ),
    );
  }
}
