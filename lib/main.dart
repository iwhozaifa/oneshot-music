import 'dart:io';
import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Palette: plum ink base, lavender accent. The cover art supplies the rest of the colour.
const ink = Color(0xFF121018);
const surface = Color(0xFF1D1A26);
const text = Color(0xFFF2EEF7);
const muted = Color(0xFF9A93A8);
const accent = Color(0xFFC9B6FF);


class _Icon extends StatelessWidget {
  const _Icon(
      {required this.icon,
      required this.label,
      this.onTap,
      this.active = false});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool active;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        toggled: active,
        label: label,
        child: _Pressable(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: 56,
            height: 56,
            decoration: BoxDecoration(
                color: active ? accent : Colors.transparent,
                shape: BoxShape.circle),
            child: Icon(icon,
                size: 28,
                color: onTap == null
                    ? muted.withAlpha(100)
                    : (active ? ink : text)),
          ),
        ),
      );
}

/// Scales down slightly while pressed, so every tap gets immediate feedback.
class _Pressable extends StatefulWidget {
  const _Pressable({required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap != null) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? .96 : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      );
}
