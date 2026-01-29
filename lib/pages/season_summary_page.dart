import 'dart:ui';
import 'package:flutter/material.dart';

class SeasonSummaryPage extends StatelessWidget {
  final int totalMatches;
  final int correctDecisions;
  final int wrongDecisions;

  // ✅ PromotionPage’e aktarılacak ham veri
  final Map<String, dynamic> data;

  const SeasonSummaryPage({
    Key? key,
    required this.totalMatches,
    required this.correctDecisions,
    required this.wrongDecisions,
    required this.data,
  }) : super(key: key);

  int _asInt(dynamic v) {
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final String name = (data['name'] ?? 'Hakem').toString();
    final String league = (data['selectedLeague'] ?? 'Amatör Lig').toString();
    final int score = _asInt(data['refereeScore'] ?? data['score'] ?? 0);

    final int seasonStart = _asInt(data['currentSeasonStartYear'] ?? 2024);
    final String seasonText = "$seasonStart-${seasonStart + 1}";

    final int totalDecisions = (correctDecisions + wrongDecisions);
    final int accuracyPct = totalDecisions == 0
        ? 0
        : ((correctDecisions * 100) / totalDecisions).round();

    // basit seviye etiketi (UI için)
    final String ratingLabel = score >= 80
        ? "Elit"
        : score >= 60
            ? "Çok İyi"
            : score >= 40
                ? "İyi"
                : score >= 20
                    ? "Gelişiyor"
                    : "Başlangıç";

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

          // Hafif kırmızı glow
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
                  const SizedBox(height: 12),

                  // BAŞLIK (AppBar yerine)
                  Text(
                    "Sezon Özeti",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      letterSpacing: 0.6,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // İçerik
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.only(bottom: 18),
                      children: [
                        // PROFİL / LİG
                        _glassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                name,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.94),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 22,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                league,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.70),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  _pill(
                                    icon: Icons.calendar_month_rounded,
                                    text: "Sezon: $seasonText",
                                  ),
                                  _pill(
                                    icon: Icons.emoji_events_rounded,
                                    text: "Seviye: $ratingLabel",
                                  ),
                                  _pill(
                                    icon: Icons.percent_rounded,
                                    text: "Doğruluk: %$accuracyPct",
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // PUAN KARTI
                        _glassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                "Sezon Puanı",
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.90),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Container(
                                    height: 46,
                                    width: 46,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [Color(0xFFFF3B30), Color(0xFFB00020)],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFFFF3B30).withValues(alpha: 0.25),
                                          blurRadius: 18,
                                          offset: const Offset(0, 12),
                                        ),
                                      ],
                                    ),
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.stars_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      "$score",
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.95),
                                        fontWeight: FontWeight.w900,
                                        fontSize: 28,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Not: Doğru kararlar puanı yükseltir, yanlış kararlar düşürür.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.55),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // İSTATİSTİKLER
                        _glassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                "Sezon İstatistikleri",
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.90),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  _statPill(label: "Maç", value: "$totalMatches"),
                                  _statPill(label: "Doğru", value: "$correctDecisions"),
                                  _statPill(label: "Yanlış", value: "$wrongDecisions"),
                                  _statPill(label: "Toplam Karar", value: "$totalDecisions"),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // ÖZET / YORUM
                        _glassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                "Kısa Değerlendirme",
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.90),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _summaryText(
                                  totalMatches: totalMatches,
                                  correct: correctDecisions,
                                  wrong: wrongDecisions,
                                  accuracy: accuracyPct,
                                  score: score,
                                ),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontWeight: FontWeight.w700,
                                  height: 1.25,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // BUTON
                        _primaryButton(
                          text: "TEKLİFLERİ GÖR",
                          icon: Icons.arrow_forward_rounded,
                          onTap: () {
                            // ✅ mantık aynı
                            Navigator.pushReplacementNamed(
                              context,
                              '/promotion',
                              arguments: data,
                            );
                          },
                        ),
                      ],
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

  // ---------- küçük özet metni (UI için) ----------
  String _summaryText({
    required int totalMatches,
    required int correct,
    required int wrong,
    required int accuracy,
    required int score,
  }) {
    if (totalMatches == 0) {
      return "Bu sezon hiç maç yönetmedin.\nTeklifleri görüp bir üst aşamaya geçebilirsin.";
    }

    if (accuracy >= 80) {
      return "Harika bir sezon!\nKararların çok istikrarlı. Tekliflerde daha iyi ligler gelebilir.";
    }

    if (accuracy >= 60) {
      return "Güzel ilerleme.\nBiraz daha dikkatli kararlarla puanın daha hızlı yükselebilir.";
    }

    if (score <= 20) {
      return "Başlangıç seviyesi.\nKurallara odaklan, doğru kararlar hızla puan getirir.";
    }

    return "Orta seviye bir sezon.\nYanlış kararları azaltırsan tekliflerin daha güçlü olur.";
  }

  // ===== UI Helpers (bizim tema) =====

  Widget _glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(16),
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

  Widget _statPill({required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "$label: ",
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.68),
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.92),
              fontWeight: FontWeight.w900,
              fontSize: 13.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _primaryButton({
    required String text,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFF3B30), Color(0xFFB00020)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF3B30).withValues(alpha: 0.35),
              blurRadius: 22,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(width: 10),
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
                fontSize: 15.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}