import 'dart:io';
import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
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

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'One Track',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: ink,
          colorScheme: const ColorScheme.dark(
              primary: accent, surface: surface, onSurface: text),
          sliderTheme: const SliderThemeData(
            trackHeight: 3,
            activeTrackColor: text,
            inactiveTrackColor: Color(0x33F2EEF7),
            thumbColor: text,
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
          ),
        ),
        home: const Player(),
      );
}

class Player extends StatefulWidget {
  const Player({super.key});

  @override
  State<Player> createState() => _PlayerState();
}

class _PlayerState extends State<Player> {
  final _audio = AudioPlayer();
  String? _track, _cover;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  @override
  void dispose() {
    _audio.dispose();
    super.dispose();
  }

  Future<void> _restore() async {
    final p = await SharedPreferences.getInstance();
    final track = p.getString('track'), cover = p.getString('cover');
    if (!mounted) return;
    setState(() =>
        _cover = cover != null && File(cover).existsSync() ? cover : null);
    if (track != null && File(track).existsSync()) await _load(track);
    await _audio.setLoopMode(
        p.getBool('repeat') == true ? LoopMode.one : LoopMode.off);
  }

  // The picker hands back a cache copy that Android may clear, so keep our own copy.
  Future<String?> _pickAndKeep(FileType type, String name) async {
    final r = await FilePicker.platform.pickFiles(type: type);
    final src = r?.files.single.path;
    if (src == null) return null;
    final dir = await getApplicationDocumentsDirectory();
    final ext = src.contains('.') ? src.substring(src.lastIndexOf('.')) : '';
    // New file name each time so Image.file doesn't show the cached old cover.
    final dest =
        '${dir.path}/$name-${DateTime.now().millisecondsSinceEpoch}-${src.split('/').last.replaceFirst(RegExp(r'\.[^.]+$'), '')}$ext';
    await File(src).copy(dest);
    final p = await SharedPreferences.getInstance();
    final old = p.getString(name);
    if (old != null && old != dest) File(old).delete().ignore();
    await p.setString(name, dest);
    return dest;
  }

  Future<void> _load(String path) async {
    try {
      await _audio.setFilePath(path);
      setState(() => _track = path);
    } catch (_) {
      _say("That file can't be played. Pick another audio file.");
    }
  }

  Future<void> _pickTrack() async {
    final path = await _pickAndKeep(FileType.audio, 'track');
    if (path != null) await _load(path);
  }

  Future<void> _pickCover() async {
    final path = await _pickAndKeep(FileType.image, 'cover');
    if (path != null) setState(() => _cover = path);
  }

  Future<void> _toggleRepeat() async {
    HapticFeedback.selectionClick();
    final on = _audio.loopMode != LoopMode.one;
    await _audio.setLoopMode(on ? LoopMode.one : LoopMode.off);
    (await SharedPreferences.getInstance()).setBool('repeat', on);
  }

  void _say(String msg) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
        content: Text(msg), behavior: SnackBarBehavior.floating));

  @override
  Widget build(BuildContext context) {
    final cover = _cover == null ? null : FileImage(File(_cover!));
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        // Backdrop: the cover itself, blurred and dimmed, so the screen takes its colour.
        if (cover != null)
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
            child: Image(image: cover, fit: BoxFit.cover),
          ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x99121018), Color(0xF2121018), ink],
              stops: [0, .55, 1],
            ),
          ),
        ),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 12, 28, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Text('Now playing',
                      style: TextStyle(color: muted, fontSize: 14)),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _pickTrack,
                    icon: const Icon(Icons.library_music_outlined, size: 18),
                    label: Text(_track == null ? 'Pick track' : 'Change track'),
                    style: TextButton.styleFrom(
                        foregroundColor: text,
                        minimumSize: const Size(48, 48)),
                  ),
                ]),
                const SizedBox(height: 16),
                _Cover(image: cover, onTap: _pickCover),
                const SizedBox(height: 32),
                Text(trackTitle(_track),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: text,
                        fontSize: 26,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -.4)),
                const SizedBox(height: 6),
                Text(
                    _track == null
                        ? 'Pick an audio file from your phone to start.'
                        : 'From your phone',
                    style: const TextStyle(color: muted, fontSize: 15)),
                const SizedBox(height: 24),
                _Progress(audio: _audio),
                const SizedBox(height: 12),
                _Controls(
                    audio: _audio,
                    enabled: _track != null,
                    onRepeat: _toggleRepeat),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

/// "…/track-1734-My Song.mp3" -> "My Song".
String trackTitle(String? path) {
  if (path == null) return 'No track yet';
  final t = path
      .split('/')
      .last
      .replaceFirst(RegExp(r'^track-\d+-'), '')
      .replaceFirst(RegExp(r'\.[^.]+$'), '')
      .trim();
  return t.isEmpty ? 'Your track' : t;
}

class _Cover extends StatelessWidget {
  const _Cover({required this.image, required this.onTap});
  final ImageProvider? image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Change cover',
        child: _Pressable(
          onTap: onTap,
          child: AspectRatio(
            aspectRatio: 1,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x80000000),
                      blurRadius: 40,
                      offset: Offset(0, 20))
                ],
              ),
              child: Stack(fit: StackFit.expand, children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: image == null
                      ? const Column(
                          key: ValueKey('empty'),
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate_outlined,
                                color: muted, size: 40),
                            SizedBox(height: 10),
                            Text('Tap to add a cover',
                                style: TextStyle(color: muted, fontSize: 15)),
                          ],
                        )
                      : Image(
                          key: ValueKey(image),
                          image: image!,
                          fit: BoxFit.cover),
                ),
                if (image != null)
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                          color: Color(0x99121018), shape: BoxShape.circle),
                      child:
                          const Icon(Icons.edit_outlined, size: 18, color: text),
                    ),
                  ),
              ]),
            ),
          ),
        ),
      );
}

class _Progress extends StatelessWidget {
  const _Progress({required this.audio});
  final AudioPlayer audio;

  static String _fmt(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  static const _time = TextStyle(
      color: muted, fontSize: 13, fontFeatures: [FontFeature.tabularFigures()]);

  @override
  Widget build(BuildContext context) => StreamBuilder<Duration>(
        stream: audio.positionStream,
        builder: (context, snap) {
          final total = audio.duration ?? Duration.zero;
          final pos = snap.data ?? Duration.zero;
          final max = total.inMilliseconds.toDouble();
          return Column(children: [
            SliderTheme(
              data: SliderTheme.of(context)
                  .copyWith(overlayShape: SliderComponentShape.noOverlay),
              child: Slider(
                value: pos.inMilliseconds.toDouble().clamp(0, max),
                max: max > 0 ? max : 1,
                onChanged: max > 0
                    ? (v) => audio.seek(Duration(milliseconds: v.round()))
                    : null,
              ),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Text(_fmt(pos), style: _time),
              const Spacer(),
              Text(_fmt(total), style: _time),
            ]),
          ]);
        },
      );
}

class _Controls extends StatelessWidget {
  const _Controls(
      {required this.audio, required this.enabled, required this.onRepeat});
  final AudioPlayer audio;
  final bool enabled;
  final VoidCallback onRepeat;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _Icon(
            icon: Icons.replay_10_rounded,
            label: 'Back 10 seconds',
            onTap: enabled
                ? () => audio.seek(audio.position - const Duration(seconds: 10))
                : null,
          ),
          StreamBuilder<PlayerState>(
            stream: audio.playerStateStream,
            builder: (context, snap) {
              final done =
                  snap.data?.processingState == ProcessingState.completed;
              final playing = (snap.data?.playing ?? false) && !done;
              return Semantics(
                button: true,
                label: playing ? 'Pause' : 'Play',
                child: _Pressable(
                  onTap: enabled
                      ? () {
                          HapticFeedback.lightImpact();
                          if (done) audio.seek(Duration.zero);
                          playing ? audio.pause() : audio.play();
                        }
                      : null,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: enabled ? 1 : .4,
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: const BoxDecoration(
                          color: text, shape: BoxShape.circle),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 160),
                        transitionBuilder: (c, a) =>
                            ScaleTransition(scale: a, child: c),
                        child: Icon(
                          playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          key: ValueKey(playing),
                          color: ink,
                          size: 40,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          StreamBuilder<LoopMode>(
            stream: audio.loopModeStream,
            builder: (context, snap) {
              final on = snap.data == LoopMode.one;
              return _Icon(
                icon: Icons.repeat_one_rounded,
                label: on ? 'Repeat is on' : 'Repeat is off',
                active: on,
                onTap: onRepeat,
              );
            },
          ),
        ],
      );
}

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
