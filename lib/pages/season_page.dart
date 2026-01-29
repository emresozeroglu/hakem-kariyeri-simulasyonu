import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui';
import 'season_summary_page.dart';
import '../storage/career_storage.dart';

class SeasonPage extends StatefulWidget {
  final Map<String, dynamic> data;

  const SeasonPage({Key? key, required this.data}) : super(key: key);

  @override
  State<SeasonPage> createState() => _SeasonPageState();
}

class _SeasonPageState extends State<SeasonPage> {
  late final String careerId;

  bool _defaultsEnsured = false; // Firestore default alanları 1 kez yazmak için

  int _asInt(dynamic v) {
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  int _calcFrequencyByScore(int s) {
    final r = Random();
    if (s < 20) return 3 + r.nextInt(2); // 3-4
    if (s < 40) return 2 + r.nextInt(2); // 2-3
    if (s < 80) return 2; // 2
    return 1; // her hafta
  }

  Future<void> _ensureDefaultsIfNeeded(Map<String, dynamic> docData) async {
    if (_defaultsEnsured) return;

    final int week = max(1, _asInt(docData['currentWeek'] ?? 1));
    final int score = _asInt(docData['refereeScore'] ?? 0);

    int matchFrequency = _asInt(docData['matchFrequency']);
    int nextMatchWeek = _asInt(docData['nextMatchWeek']);

    final Map<String, dynamic> patch = {};

    if (matchFrequency <= 0) {
      matchFrequency = _calcFrequencyByScore(score);
      patch['matchFrequency'] = matchFrequency;
    }
    if (nextMatchWeek <= 0) {
      nextMatchWeek = 1; // ilk sezon başında maç gelebilsin
      patch['nextMatchWeek'] = nextMatchWeek;
    }

    // 1 tabanlı garanti
    if (week < 1) patch['currentWeek'] = 1;

    if (patch.isNotEmpty) {
      _defaultsEnsured = true;
      await CareerStorage.updateCareer(careerId, patch);
    } else {
      _defaultsEnsured = true;
    }
  }

  Map<String, dynamic> _resetMatchState(Map<String, dynamic> base) {
    final d = Map<String, dynamic>.from(base);

    d['resume'] = false;
    d['minute'] = 0;
    d['events'] = <String>[];
    d['decisionCount'] = 0;
    d['homeScore'] = 0;
    d['awayScore'] = 0;

    d.remove('homeTeam');
    d.remove('awayTeam');
    d.remove('decisionMoments');
    d.remove('nextEventMinute');
    d.remove('matchCorrect');
    d.remove('matchWrong');

    return d;
  }

  @override
  void initState() {
    super.initState();
    final id = widget.data['careerId'];
    careerId = (id is String) ? id : '';
  }

  @override
  Widget build(BuildContext context) {
    if (careerId.isEmpty) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            'careerId bulunamadı (SeasonPage)',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return StreamBuilder(
      stream: CareerStorage.watchCareer(careerId),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snap.hasError) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Text(
                "Hata: ${snap.error}",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          );
        }

        final doc = snap.data;
        final docData = doc?.data();
        if (docData == null) {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Text(
                "Kariyer bulunamadı (silinmiş olabilir).",
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        }

        // default alanları 1 kere yaz
        _ensureDefaultsIfNeeded(docData);

        // --- Firestore'dan okunan ana veriler ---
        final String name = (docData['name'] ?? 'Hakem').toString();

        String league = (docData['selectedLeague'] ?? 'Amatör Lig').toString();
        if (docData['forceAmateur'] == true) {
          league = "Amatör Lig";
        }

        int score = _asInt(docData['refereeScore'] ?? 0);
        int week = max(1, _asInt(docData['currentWeek'] ?? 1));

        int totalMatches = _asInt(docData['totalMatches'] ?? 0);
        int correctDecisions = _asInt(docData['correctDecisions'] ?? 0);
        int wrongDecisions = _asInt(docData['wrongDecisions'] ?? 0);

        int matchFrequency = _asInt(docData['matchFrequency'] ?? 0);
        int nextMatchWeek = _asInt(docData['nextMatchWeek'] ?? 0);

        if (matchFrequency <= 0) matchFrequency = _calcFrequencyByScore(score);
        if (nextMatchWeek <= 0) nextMatchWeek = 1;

        final bool canManageMatch = (week >= nextMatchWeek);

        // UI yardımcı hesaplar
        final int seasonStart = _asInt(docData['currentSeasonStartYear'] ?? 2024);
        final String seasonText = "$seasonStart-${seasonStart + 1}";
        final double weekProgress = (week.clamp(0, 34)) / 34.0;

        final int totalDecisions = max(0, correctDecisions + wrongDecisions);
        final int accuracyPct = totalDecisions == 0
            ? 0
            : ((correctDecisions * 100) / totalDecisions).round();

        Future<void> goToSimulation() async {
          final base = {
            ...docData,
            'careerId': careerId,
          };

          final simArgs = _resetMatchState(base);

          final result = await Navigator.pushNamed(
            context,
            '/simulation',
            arguments: simArgs,
          );

          if (result is! Map<String, dynamic>) return;

          final int matchCorrect = _asInt(result['correct'] ?? 0);
          final int matchWrong = _asInt(result['wrong'] ?? 0);

          final int newScore = score + (matchCorrect * 10) - (matchWrong * 5);

          final int newTotalMatches = totalMatches + 1;
          final int newCorrect = correctDecisions + matchCorrect;
          final int newWrong = wrongDecisions + matchWrong;

          final int newWeek = week + 1;

          final int newFreq = _calcFrequencyByScore(newScore);
          final int newNextMatchWeek = newWeek + newFreq;

          await CareerStorage.updateCareer(careerId, {
            'refereeScore': newScore,
            'currentWeek': newWeek,
            'totalMatches': newTotalMatches,
            'correctDecisions': newCorrect,
            'wrongDecisions': newWrong,
            'matchFrequency': newFreq,
            'nextMatchWeek': newNextMatchWeek,
          });

          if (!context.mounted) return;

          if (newWeek > 34) {
            final dataForSummary = <String, dynamic>{
              ...base,
              'refereeScore': newScore,
              'currentWeek': newWeek,
              'totalMatches': newTotalMatches,
              'correctDecisions': newCorrect,
              'wrongDecisions': newWrong,
              'matchFrequency': newFreq,
              'nextMatchWeek': newNextMatchWeek,
            };

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => SeasonSummaryPage(
                  totalMatches: newTotalMatches,
                  correctDecisions: newCorrect,
                  wrongDecisions: newWrong,
                  data: dataForSummary,
                ),
              ),
            );
          }
        }

        Future<void> skipWeek() async {
          final int newWeek = week + 1;

          await CareerStorage.updateCareer(careerId, {
            'currentWeek': newWeek,
          });

          if (!context.mounted) return;

          if (newWeek > 34) {
            final base = {
              ...docData,
              'careerId': careerId,
              'currentWeek': newWeek,
            };

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => SeasonSummaryPage(
                  totalMatches: totalMatches,
                  correctDecisions: correctDecisions,
                  wrongDecisions: wrongDecisions,
                  data: base,
                ),
              ),
            );
          }
        }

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
                  child: ListView(
                    padding: const EdgeInsets.only(top: 12, bottom: 18),
                    children: [
                      // ✅ ÜST BAR: geri + başlık (geri Home'a döner)
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
                            child: Container(
                              height: 42,
                              width: 42,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.14),
                                ),
                              ),
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white.withValues(alpha: 0.90),
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            "Sezon Merkezi",
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(width: 42),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // PROFİL KARTI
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
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                _pill(icon: Icons.calendar_month_rounded, text: "Sezon: $seasonText"),
                                _pill(icon: Icons.sports_soccer_rounded, text: "Hafta: $week/34"),
                                _pill(icon: Icons.repeat_rounded, text: "Sıklık: $matchFrequency"),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // SKOR KARTI
                      _glassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              "Hakemlik Puanı",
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
                                  height: 44,
                                  width: 44,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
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
                                  child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    "$score",
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.95),
                                      fontWeight: FontWeight.w900,
                                      fontSize: 28,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              "Sezon ilerleyişi",
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.70),
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: weekProgress.clamp(0.0, 1.0),
                                minHeight: 10,
                                backgroundColor: Colors.white.withValues(alpha: 0.10),
                                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFF3B30)),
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
                              "Performans",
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
                                _statPill(label: "Toplam Maç", value: "$totalMatches"),
                                _statPill(label: "Doğru", value: "$correctDecisions"),
                                _statPill(label: "Yanlış", value: "$wrongDecisions"),
                                _statPill(label: "Doğruluk", value: "%$accuracyPct"),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // MAÇ DURUMU
                      _glassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              "Bu Hafta",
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
                                  height: 40,
                                  width: 40,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    color: Colors.black.withValues(alpha: 0.18),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    canManageMatch ? Icons.check_rounded : Icons.schedule_rounded,
                                    color: canManageMatch ? Colors.white : Colors.white.withValues(alpha: 0.75),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    canManageMatch
                                        ? "Maç yönetmeye hazırsın."
                                        : "Bu hafta maç yok. Sonraki haftaya geçebilirsin.",
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.78),
                                      fontWeight: FontWeight.w700,
                                      height: 1.25,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "Sonraki maç haftası: $nextMatchWeek  •  Maç sıklığı: $matchFrequency",
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.62),
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // AKSİYON BUTONLARI (mantık aynı)
                      if (canManageMatch)
                        _primaryButton(
                          text: "MAÇI SİMÜLE ET",
                          icon: Icons.play_arrow_rounded,
                          onTap: goToSimulation,
                        )
                      else
                        _secondaryButton(
                          text: "SONRAKİ HAFTAYA GEÇ",
                          icon: Icons.fast_forward_rounded,
                          onTap: skipWeek,
                        ),

                      const SizedBox(height: 12),

                      // Küçük not
                      Text(
                        "İpucu: Doğru kararlar +10 puan, yanlış kararlar -5 puan.",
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
              ),
            ],
          ),
        );
      },
    );
  }

  // ===== UI yardımcıları =====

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
            Icon(icon, color: Colors.white, size: 26),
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

  Widget _secondaryButton({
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
          color: Colors.white.withValues(alpha: 0.10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white.withValues(alpha: 0.88), size: 24),
            const SizedBox(width: 10),
            Text(
              text,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.88),
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}