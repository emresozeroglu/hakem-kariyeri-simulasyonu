import 'dart:ui';
import 'package:flutter/material.dart';
import '../storage/career_storage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 950));
    _fade = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    _scale = Tween<double>(begin: 0.92, end: 1).animate(
      CurvedAnimation(parent: _c, curve: Curves.easeOutBack),
    );
    _slide = Tween<Offset>(begin: const Offset(0, -0.25), end: Offset.zero)
        .animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));

    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _showLimitWarning() {
    showGeneralDialog(
      context: context,
      barrierLabel: "limit",
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.55),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => const SizedBox.shrink(),
      transitionBuilder: (context, anim, __, child) {
        final t = Curves.easeOutCubic.transform(anim.value);

        return Transform.scale(
          scale: 0.92 + (0.08 * t),
          child: Opacity(
            opacity: t,
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.88,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: Colors.white.withOpacity(0.14)),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF3B30).withOpacity(0.30),
                            blurRadius: 26,
                            offset: const Offset(0, 14),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Üst ikon + mini “kart”
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF3B30).withOpacity(0.14),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: const Color(0xFFFF3B30).withOpacity(0.28)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.sports_soccer_rounded, color: Color(0xFFFF3B30), size: 22),
                                SizedBox(width: 10),
                                Icon(Icons.warning_amber_rounded, color: Color(0xFFFF3B30), size: 22),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          const Text(
                            "Kariyer limiti dolu",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 8),

                          Text(
                            "En fazla 2 kariyer oluşturabilirsin.\nYeni kariyer açmak için birini sil.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.78),
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 14),

                          // küçük ipucu chip
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: Colors.white.withOpacity(0.10)),
                            ),
                            child: Text(
                              "İpucu: Kariyer silmek için “Mevcut Kariyere Devam Et” menüsünden seçim yap.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.68),
                                fontWeight: FontWeight.w600,
                                fontSize: 12.5,
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFF3B30),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                elevation: 0,
                              ),
                              child: const Text(
                                "Tamam",
                                style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.6),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: CareerStorage.streamCareers(),
      builder: (context, snapshot) {
        final careers = snapshot.data ?? [];
        final hasData = snapshot.hasData;
        final canCreate = careers.length < 2;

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

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Column(
                    children: [
                      const SizedBox(height: 30),

                      FadeTransition(
                        opacity: _fade,
                        child: SlideTransition(
                          position: _slide,
                          child: ScaleTransition(
                            scale: _scale,
                            child: Column(
                              children: [
                                Text(
                                  "RED CARD",
                                  style: TextStyle(
                                    fontSize: 46,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 2.5,
                                    color: const Color(0xFFFF3B30),
                                    shadows: [
                                      Shadow(
                                        color: const Color(0xFFFF3B30).withOpacity(0.55),
                                        blurRadius: 30,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "REFEREE",
                                  style: TextStyle(
                                    fontSize: 28,
                                    letterSpacing: 2.2,
                                    fontWeight: FontWeight.w900,
                                    color: const Color(0xFFFF3B30).withOpacity(0.72),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  "Real positions • Your decisions",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white.withOpacity(0.88),
                                    height: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 34),
                      const Spacer(flex: 2),

                      _pressCard(
                        enabled: hasData ? canCreate : true,
                        glowColor: const Color(0xFFFF3B30),
                        badge: _badgeRedNewCareer(),
                        title: "YENİ KARİYER",
                        subtitle: "Yeni bir hakem profili oluştur",
                        onTap: () {
                          if (!hasData) {
                            _showLimitWarning();
                            return;
                          }
                          if (!canCreate) {
                            _showLimitWarning();
                            return;
                          }
                          Navigator.pushNamed(context, '/createCareer');
                        },
                        onDisabledTap: _showLimitWarning,
                      ),

                      const SizedBox(height: 14),

                      _pressCard(
                        enabled: careers.isNotEmpty,
                        glowColor: const Color(0xFF22C55E),
                        badge: _badgeGreenContinue(),
                        title: "DEVAM ET",
                        subtitle: careers.isNotEmpty ? "Mevcut kariyerine devam et" : "Devam etmek için kariyer oluştur",
                        onTap: careers.isNotEmpty ? () => Navigator.pushNamed(context, '/selectCareer') : null,
                        onDisabledTap: null,
                      ),

                      const Spacer(flex: 1),
                      const SizedBox(height: 22),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _badgeRedNewCareer() {
    return Container(
      height: 46,
      width: 46,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFF3B30),
            Color(0xFFB00020),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF3B30).withOpacity(0.35),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: const [
          Center(
            child: Icon(Icons.person_rounded, color: Colors.white, size: 24),
          ),
          Positioned(
            right: 6,
            bottom: 6,
            child: Icon(Icons.add_circle_rounded, color: Colors.white, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _badgeGreenContinue() {
    return Container(
      height: 46,
      width: 46,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF22C55E),
            Color(0xFF0B7A2E),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF22C55E).withOpacity(0.30),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 26),
    );
  }

  Widget _pressCard({
    required bool enabled,
    required Widget badge,
    required String title,
    required String subtitle,
    required Color glowColor,
    required VoidCallback? onTap,
    required VoidCallback? onDisabledTap,
  }) {
    return _PressScale(
      enabled: enabled,
      onTap: onTap,
      onDisabledTap: onDisabledTap,
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.09),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
            boxShadow: [
              BoxShadow(
                color: glowColor.withOpacity(0.26),
                blurRadius: 26,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Row(
            children: [
              badge,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.72),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.white.withOpacity(0.55)),
            ],
          ),
        ),
      ),
    );
  }
}

class _PressScale extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final VoidCallback? onTap;
  final VoidCallback? onDisabledTap;

  const _PressScale({
    required this.child,
    required this.enabled,
    required this.onTap,
    required this.onDisabledTap,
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
      onTap: () {
        if (widget.enabled) {
          widget.onTap?.call();
        } else {
          widget.onDisabledTap?.call();
        }
      },
      child: AnimatedScale(
        scale: _down ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}