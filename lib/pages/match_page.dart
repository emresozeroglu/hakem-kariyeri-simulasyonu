import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

class MatchPage extends StatefulWidget {
  final Map<String, dynamic> data;

  const MatchPage({Key? key, required this.data}) : super(key: key);

  @override
  State<MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends State<MatchPage> {
  // --- Senaryo / seçim ---
  late List<String> options;
  late List<String> correctAnswers;

  late bool isMultiSelect;
  late int maxSelection;
  late int pointsCorrect;
  late int pointsWrong;

  late String promptText;
  String? videoUrl;

  final Set<String> selected = {};
  bool decisionMade = false;

  int correct = 0;
  int wrong = 0;

  // --- Video ---
  VideoPlayerController? _controller;
  bool _isMuted = false;

  bool _controlsVisible = true;
  Timer? _hideTimer;

  bool _isDragging = false;
  double _dragValueMs = 0;

  // ---------- helpers ----------
  int _asInt(dynamic v, {int fallback = 0}) {
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? fallback;
    return fallback;
  }

  List<String> _asStringList(dynamic v) {
    if (v is List) return v.map((e) => e.toString()).toList();
    if (v is String && v.trim().isNotEmpty) return [v.trim()];
    return <String>[];
  }

  String _fmt(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return "${two(m)}:${two(s)}";
  }

  void _restartHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() => _controlsVisible = false);
    });
  }

  void _toggleControls() {
    setState(() => _controlsVisible = !_controlsVisible);
    if (_controlsVisible) _restartHideTimer();
  }

  // ---------- selection logic ----------
  bool _isSelectionCorrect() {
    final correctSet =
        correctAnswers.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet();
    final selectedSet =
        selected.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet();
    return selectedSet.length == correctSet.length &&
        selectedSet.containsAll(correctSet);
  }

  void _finishDecision() {
    final isCorrect = _isSelectionCorrect();

    setState(() {
      decisionMade = true;

      if (isCorrect) {
        correct = 1;
        wrong = 0;
      } else {
        correct = 0;
        wrong = 1;
      }

      int currentScore = _asInt(widget.data['refereeScore'], fallback: 0);
      currentScore += isCorrect ? pointsCorrect : pointsWrong;
      if (currentScore < 0) currentScore = 0;
      widget.data['refereeScore'] = currentScore;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pop(context, {
        'correct': correct,
        'wrong': wrong,
        'refereeScore': widget.data['refereeScore'],
      });
    });
  }

  void _toggleChoice(String option) {
    if (decisionMade) return;

    setState(() {
      if (selected.contains(option)) {
        selected.remove(option);
        return;
      }

      // single
      if (!isMultiSelect || maxSelection == 1) {
        selected
          ..clear()
          ..add(option);
        _finishDecision();
        return;
      }

      // multi: maxSelection kadar seç
      if (selected.length < maxSelection) {
        selected.add(option);
      }

      if (selected.length == maxSelection) {
        _finishDecision();
      }
    });
  }

  // ---------- video controls ----------
  Future<void> _initVideo() async {
    final url = videoUrl;
    if (url == null || url.trim().isEmpty) return;

    final c = VideoPlayerController.networkUrl(Uri.parse(url.trim()));
    _controller = c;

    try {
      await c.initialize();
      await c.setLooping(true);
      await c.setVolume(_isMuted ? 0 : 1);

      if (mounted) {
        setState(() {});
        _restartHideTimer();
      }

      c.addListener(() {
        if (!mounted) return;
        if (!_isDragging) setState(() {});
      });
    } catch (_) {}
  }

  Future<void> _togglePlay() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;

    _restartHideTimer();

    if (c.value.isPlaying) {
      await c.pause();
    } else {
      await c.play();
    }
    if (mounted) setState(() {});
  }

  Future<void> _rewind5s() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;

    _restartHideTimer();

    final pos = c.value.position;
    final target = pos - const Duration(seconds: 5);
    await c.seekTo(target < Duration.zero ? Duration.zero : target);
  }

  Future<void> _toggleMute() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;

    _restartHideTimer();

    _isMuted = !_isMuted;
    await c.setVolume(_isMuted ? 0 : 1);
    if (mounted) setState(() {});
  }

  Future<void> _openFullscreen() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;

    _restartHideTimer();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullScreenVideoPage(
          controller: c,
          isMuted: _isMuted,
          onMuteChanged: (v) async {
            _isMuted = v;
            await c.setVolume(_isMuted ? 0 : 1);
            if (mounted) setState(() {});
          },
        ),
      ),
    );

    if (mounted) {
      setState(() {});
      _restartHideTimer();
    }
  }

  // ---------- lifecycle ----------
  @override
  void initState() {
    super.initState();

    options = _asStringList(widget.data['scenarioOptions']);
    correctAnswers = _asStringList(widget.data['scenarioCorrectAnswers']);

    isMultiSelect = widget.data['scenarioIsMultiSelect'] == true;

    maxSelection = _asInt(
      widget.data['scenarioMaxSelection'],
      fallback: isMultiSelect ? 2 : 1,
    );
    if (maxSelection < 1) maxSelection = 1;
    if (maxSelection > 2) maxSelection = 2;

    pointsCorrect = _asInt(widget.data['scenarioPointsCorrect'], fallback: 10);
    pointsWrong = _asInt(widget.data['scenarioPointsWrong'], fallback: -5);

    promptText = (widget.data['scenarioPrompt'] ??
            "Tartışmalı bir pozisyon yaşandı.\nHakemin kararı ne olmalı?")
        .toString();

    videoUrl = (widget.data['scenarioVideoUrl'] as String?);

    if (options.isEmpty) options = ['Faul', 'Devam', 'Sarı Kart', 'Ofsayt'];
    if (correctAnswers.isEmpty) correctAnswers = ['Faul'];

    if (options.length > 4) options = options.take(4).toList();

    for (final ca in correctAnswers) {
      final s = ca.trim();
      if (s.isNotEmpty && !options.contains(s) && options.length < 4) {
        options.add(s);
      }
    }
    if (options.length > 4) options = options.take(4).toList();

    options = options.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    correctAnswers =
        correctAnswers.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

    _initVideo();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final homeTeam = (widget.data['homeTeam'] ?? 'Ev Sahibi').toString();
    final awayTeam = (widget.data['awayTeam'] ?? 'Deplasman').toString();

    final minute = _asInt(widget.data['minute'], fallback: 0);
    final homeScore = _asInt(widget.data['homeScore'], fallback: 0);
    final awayScore = _asInt(widget.data['awayScore'], fallback: 0);

    final needCountText =
        (maxSelection == 1) ? "(1 seçim)" : "($maxSelection seçim)";

    final c = _controller;
    final initialized = c != null && c.value.isInitialized;

    final duration = initialized ? c.value.duration : Duration.zero;
    final position = initialized ? c.value.position : Duration.zero;

    final maxMs = duration.inMilliseconds.toDouble().clamp(1.0, double.infinity);
    final posMs = position.inMilliseconds.toDouble().clamp(0.0, maxMs);
    final sliderValue = _isDragging ? _dragValueMs.clamp(0.0, maxMs) : posMs;

    return Scaffold(
      body: Stack(
        children: [
          // ARKA PLAN
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF0E4429),
                  Color(0xFF0B2F1E),
                  Color(0xFF070A12),
                ],
              ),
            ),
          ),

          // glow
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.45,
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -0.25),
                        radius: 0.95,
                        colors: [
                          const Color(0xFFFF3B30).withValues(alpha: 0.12),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                children: [
                  const SizedBox(height: 10),

                  // BAŞLIK (geri yok)
                  Text(
                    "Pozisyon Kararı",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                      letterSpacing: 0.5,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // VIDEO
                  _glassCard(
                    padding: EdgeInsets.zero,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: AspectRatio(
                        aspectRatio: initialized ? c.value.aspectRatio : (16 / 9),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _toggleControls,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (initialized)
                                FittedBox(
                                  fit: BoxFit.cover,
                                  child: SizedBox(
                                    width: c.value.size.width,
                                    height: c.value.size.height,
                                    child: VideoPlayer(c),
                                  ),
                                )
                              else
                                Container(
                                  color: Colors.black.withOpacity(0.35),
                                  alignment: Alignment.center,
                                  child: Text(
                                    "Video yükleniyor...",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.75),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),

                              IgnorePointer(
                                ignoring: !_controlsVisible,
                                child: AnimatedOpacity(
                                  opacity: _controlsVisible ? 1 : 0,
                                  duration: const Duration(milliseconds: 220),
                                  child: Container(
                                    color: Colors.black.withOpacity(0.28),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 8),
                                          child: Row(
                                            children: [
                                              IconButton(
                                                onPressed:
                                                    initialized ? _togglePlay : null,
                                                icon: Icon(
                                                  (initialized && c.value.isPlaying)
                                                      ? Icons.pause
                                                      : Icons.play_arrow,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              IconButton(
                                                onPressed:
                                                    initialized ? _rewind5s : null,
                                                icon: const Icon(Icons.replay_5,
                                                    color: Colors.white),
                                              ),
                                              IconButton(
                                                onPressed:
                                                    initialized ? _toggleMute : null,
                                                icon: Icon(
                                                  _isMuted
                                                      ? Icons.volume_off
                                                      : Icons.volume_up,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              const Spacer(),
                                              Text(
                                                "${_fmt(position)} / ${_fmt(duration)}",
                                                style: TextStyle(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.75),
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              IconButton(
                                                onPressed:
                                                    initialized ? _openFullscreen : null,
                                                icon: const Icon(Icons.fullscreen,
                                                    color: Colors.white),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              left: 12, right: 12, bottom: 12),
                                          child: Slider(
                                            min: 0.0,
                                            max: maxMs,
                                            value: sliderValue,
                                            onChangeStart: (v) {
                                              _restartHideTimer();
                                              setState(() {
                                                _isDragging = true;
                                                _dragValueMs = v;
                                              });
                                            },
                                            onChanged: (v) {
                                              _restartHideTimer();
                                              setState(() => _dragValueMs = v);
                                            },
                                            onChangeEnd: (v) async {
                                              _restartHideTimer();
                                              setState(() => _isDragging = false);
                                              if (initialized) {
                                                await c.seekTo(Duration(
                                                    milliseconds: v.toInt()));
                                              }
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // SKOR + DAKİKA (TAŞMA FIX)
                  _glassCard(
                    child: Column(
                      children: [
                        LayoutBuilder(
                          builder: (context, box) {
                            final w = box.maxWidth;
                            final fs = w < 360 ? 16.0 : 18.0;

                            return Text(
                              "$homeTeam  $homeScore - $awayScore  $awayTeam",
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.92),
                                fontWeight: FontWeight.w900,
                                fontSize: fs,
                                height: 1.15,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _pill(icon: Icons.timer_rounded, text: "$minute. dakika"),
                            _pill(icon: Icons.touch_app_rounded, text: needCountText),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // PROMPT (scroll olmasın diye daha kompakt)
                  _glassCard(
                    child: Column(
                      children: [
                        const SizedBox(height: 8),
                        Text(
                          promptText,
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // OPTIONS (2x2 grid, scroll yok) (TAŞMA FIX)
                  Expanded(
                    child: GridView.count(
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 2.10,
                      children: options.map((option) {
                        final isSelected = selected.contains(option);

                        return _PressScale(
                          enabled: !decisionMade,
                          onTap: decisionMade ? null : () => _toggleChoice(option),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFFF3B30).withValues(alpha: 0.18)
                                  : Colors.white.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFFF3B30).withValues(alpha: 0.55)
                                    : Colors.white.withValues(alpha: 0.14),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (isSelected
                                          ? const Color(0xFFFF3B30)
                                          : Colors.black)
                                      .withValues(alpha: isSelected ? 0.18 : 0.14),
                                  blurRadius: 22,
                                  offset: const Offset(0, 14),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                _choiceBox(isSelected: isSelected),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      option,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                            alpha: isSelected ? 0.95 : 0.88),
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15.5,
                                        letterSpacing: 0.15,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  if (decisionMade)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14, top: 6),
                      child: _glassCard(
                        child: Text(
                          (correct == 1)
                              ? "Doğru karar! +$pointsCorrect puan"
                              : "Yanlış karar! $pointsWrong puan\nDoğru cevap: ${correctAnswers.join(" + ")}",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===== UI Helpers (bizim tema) =====

  Widget _choiceBox({required bool isSelected}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      height: 38,
      width: 38,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: isSelected
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFF3B30), Color(0xFFB00020)],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.12),
                  Colors.white.withValues(alpha: 0.06),
                ],
              ),
        border: Border.all(
          color: isSelected
              ? Colors.white.withValues(alpha: 0.22)
              : Colors.white.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: (isSelected ? const Color(0xFFFF3B30) : Colors.black)
                .withValues(alpha: isSelected ? 0.20 : 0.12),
            blurRadius: 18,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(
        isSelected ? Icons.check_rounded : Icons.circle_outlined,
        color: Colors.white.withValues(alpha: 0.92),
        size: 22,
      ),
    );
  }

  Widget _glassCard({required Widget child, EdgeInsets? padding}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 26,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _pill({required IconData icon, required String text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Colors.white.withValues(alpha: 0.85)),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _PressScale extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final VoidCallback? onTap;

  const _PressScale({
    required this.child,
    required this.enabled,
    required this.onTap,
  });

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _down = false;

  void _setDown(bool v) {
    if (!mounted) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _setDown(true),
      onTapCancel: () => _setDown(false),
      onTapUp: (_) => _setDown(false),
      onTap: widget.enabled ? widget.onTap : null,
      child: AnimatedScale(
        scale: _down ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: Opacity(
          opacity: widget.enabled ? 1 : 0.60,
          child: widget.child,
        ),
      ),
    );
  }
}

// ---------------- FULLSCREEN PAGE ----------------

class _FullScreenVideoPage extends StatefulWidget {
  final VideoPlayerController controller;
  final bool isMuted;
  final ValueChanged<bool> onMuteChanged;

  const _FullScreenVideoPage({
    Key? key,
    required this.controller,
    required this.isMuted,
    required this.onMuteChanged,
  }) : super(key: key);

  @override
  State<_FullScreenVideoPage> createState() => _FullScreenVideoPageState();
}

class _FullScreenVideoPageState extends State<_FullScreenVideoPage> {
  bool _controlsVisible = true;
  Timer? _hideTimer;

  bool _isDragging = false;
  double _dragValueMs = 0;

  @override
  void initState() {
    super.initState();
    _enterLandscape();
    _restartHideTimer();
  }

  Future<void> _enterLandscape() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  Future<void> _exitLandscape() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
  }

  void _restartHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() => _controlsVisible = false);
    });
  }

  void _toggleControls() {
    setState(() => _controlsVisible = !_controlsVisible);
    if (_controlsVisible) _restartHideTimer();
  }

  String _fmt(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return "${two(m)}:${two(s)}";
  }

  Future<void> _togglePlay() async {
    _restartHideTimer();
    final c = widget.controller;
    if (c.value.isPlaying) {
      await c.pause();
    } else {
      await c.play();
    }
    if (mounted) setState(() {});
  }

  Future<void> _rewind5s() async {
    _restartHideTimer();
    final c = widget.controller;
    final pos = c.value.position;
    final target = pos - const Duration(seconds: 5);
    await c.seekTo(target < Duration.zero ? Duration.zero : target);
  }

  Future<void> _toggleMute() async {
    _restartHideTimer();
    final newMuted = !widget.isMuted;
    widget.onMuteChanged(newMuted);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _exitLandscape();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final initialized = c.value.isInitialized;

    final duration = initialized ? c.value.duration : Duration.zero;
    final position = initialized ? c.value.position : Duration.zero;

    final maxMs = duration.inMilliseconds.toDouble().clamp(1.0, double.infinity);
    final posMs = position.inMilliseconds.toDouble().clamp(0.0, maxMs);
    final sliderValue = _isDragging ? _dragValueMs.clamp(0.0, maxMs) : posMs;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _toggleControls,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (initialized)
                Center(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: c.value.size.width,
                      height: c.value.size.height,
                      child: VideoPlayer(c),
                    ),
                  ),
                )
              else
                const Center(child: CircularProgressIndicator()),

              IgnorePointer(
                ignoring: !_controlsVisible,
                child: AnimatedOpacity(
                  opacity: _controlsVisible ? 1 : 0,
                  duration: const Duration(milliseconds: 220),
                  child: Container(
                    color: Colors.black.withOpacity(0.25),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: initialized ? _togglePlay : null,
                                icon: Icon(
                                  c.value.isPlaying ? Icons.pause : Icons.play_arrow,
                                  color: Colors.white,
                                ),
                              ),
                              IconButton(
                                onPressed: initialized ? _rewind5s : null,
                                icon: const Icon(Icons.replay_5, color: Colors.white),
                              ),
                              IconButton(
                                onPressed: initialized ? _toggleMute : null,
                                icon: Icon(
                                  widget.isMuted ? Icons.volume_off : Icons.volume_up,
                                  color: Colors.white,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                "${_fmt(position)} / ${_fmt(duration)}",
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(Icons.fullscreen_exit, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 12, right: 12, bottom: 12),
                          child: Slider(
                            min: 0.0,
                            max: maxMs,
                            value: sliderValue,
                            onChangeStart: (v) {
                              _restartHideTimer();
                              setState(() {
                                _isDragging = true;
                                _dragValueMs = v;
                              });
                            },
                            onChanged: (v) {
                              _restartHideTimer();
                              setState(() => _dragValueMs = v);
                            },
                            onChangeEnd: (v) async {
                              _restartHideTimer();
                              setState(() => _isDragging = false);
                              if (initialized) {
                                await c.seekTo(Duration(milliseconds: v.toInt()));
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}