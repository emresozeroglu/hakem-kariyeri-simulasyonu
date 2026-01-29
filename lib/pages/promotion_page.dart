import 'dart:ui';
import 'package:flutter/material.dart';

class PromotionPage extends StatefulWidget {
  final Map<String, dynamic> data;
  const PromotionPage({Key? key, required this.data}) : super(key: key);

  @override
  State<PromotionPage> createState() => _PromotionPageState();
}

class _PromotionPageState extends State<PromotionPage> {
  // --- Helpers ---
  int _asInt(dynamic v) {
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  String _federation(int s) {
    if (s < 40) return "Federasyon: Daha fazla tecrübe kazanman gerekiyor.";
    if (s < 60) return "Federasyon: Potansiyelin var, üst liglerde şans bulabilirsin.";
    if (s < 80) return "Federasyon: Yüksek performans! Daha büyük maçlar seni bekliyor.";
    if (s < 90) return "Federasyon: Avrupa arenasında görev alabilecek seviyedesin.";
    return "Federasyon: Dünya çapında maçlar için hazırsın.";
  }

  String _press(int s) {
    if (s < 40) return "Basın: \"Performans yetersiz, daha çok çalışmalı.\"";
    if (s < 60) return "Basın: \"Yeni bir yıldız hakem doğuyor mu?\"";
    if (s < 80) return "Basın: \"Sezonun en dikkat çeken hakemlerinden!\"";
    if (s < 90) return "Basın: \"Avrupa sahnesinde Türk hakem fırtınası!\"";
    return "Basın: \"Dünya Kupası finali için aday!\"";
  }

  // Lig ilerleme grafiği (çoklu teklif üretimi için)
  // listedeki ilk öğe “bir üst basamak”, ikinci öğe varsa “daha agresif basamak”
  static const Map<String, List<String>> _progression = {
    "Amatör Lig": ["3. Lig", "2. Lig"],
    "3. Lig": ["2. Lig", "1. Lig"],
    "2. Lig": ["1. Lig", "Süper Lig"],
    "1. Lig": ["Süper Lig", "Premier League"],

    // Ulusal üst lig → Avrupa kupaları
    "Süper Lig": ["UEFA Avrupa Ligi", "UEFA Şampiyonlar Ligi"],

    // Avrupa ligleri (ülke ligleri → Avrupa kupaları)
    "Premier League": ["UEFA Avrupa Ligi", "UEFA Şampiyonlar Ligi"],
    "La Liga": ["UEFA Avrupa Ligi", "UEFA Şampiyonlar Ligi"],
    "Serie A": ["UEFA Avrupa Ligi", "UEFA Şampiyonlar Ligi"],
    "Bundesliga": ["UEFA Avrupa Ligi", "UEFA Şampiyonlar Ligi"],
    "Ligue 1": ["UEFA Avrupa Ligi", "UEFA Şampiyonlar Ligi"],
    "Eredivisie": ["UEFA Avrupa Ligi", "UEFA Şampiyonlar Ligi"],
    "Primeira Liga": ["UEFA Avrupa Ligi", "UEFA Şampiyonlar Ligi"],
    "Championship": ["Premier League", "UEFA Avrupa Ligi"],
    "Serie B": ["Serie A", "UEFA Avrupa Ligi"],
    "Segunda División": ["La Liga", "UEFA Avrupa Ligi"],

    "UEFA Avrupa Ligi": ["UEFA Şampiyonlar Ligi"],
    "UEFA Şampiyonlar Ligi": ["Dünya Kupası"],
  };

  // Puan aralığına göre çoklu teklif üret
  List<String> _buildOffers({required int score, required String current}) {
    final Set<String> offers = {current}; // her zaman mevcut lig de seçenek olsun
    final nexts = _progression[current] ?? <String>[];

    if (score < 40) {
      // sadece mevcut lig
      return offers.toList();
    }

    // 40–49 → en yakın üst basamak ekle
    if (score >= 40 && nexts.isNotEmpty) {
      offers.add(nexts[0]);
    }

    // 50–59 → ikinci üst basamak (varsa) ekle
    if (score >= 50 && nexts.length > 1) {
      offers.add(nexts[1]);
    }

    // 60–79 → mevcut üstlerden birini “kesin teklif” kabul et, bir üst ülke ligi varsa onu da ekle
    // (ör: 1. Lig'den Süper Lig + Avrupa kulvarı öner)
    if (score >= 60) {
      if (nexts.isNotEmpty) offers.add(nexts[0]);
      if (nexts.length > 1) offers.add(nexts[1]);
    }

    // 80–89 → Avrupa sahnesi (varsa UEL/UCL ekle)
    if (score >= 80) {
      // current üst lig Avrupa değilse, Avrupa yollarını zorla
      if (!current.contains("UEFA")) {
        offers.add("UEFA Avrupa Ligi");
        offers.add("UEFA Şampiyonlar Ligi");
      } else {
        // zaten Avrupa'dayken yükselt
        final europeNext = _progression[current];
        if (europeNext != null && europeNext.isNotEmpty) {
          offers.add(europeNext.first);
        }
      }
    }

    // 90+ → Dünya Kupası da opsiyonlara girsin
    if (score >= 90) {
      offers.add("Dünya Kupası");
    }

    // Aynı lig tekrarlarını engelle, stabil bir sıralama ver
    final ordered = <String>[];
    void addIf(String l) {
      if (offers.contains(l) && !ordered.contains(l)) ordered.add(l);
    }

    // anlamlı bir sıralama
    addIf(current);
    for (final n in nexts) {
      addIf(n);
    }
    addIf("Süper Lig");
    addIf("Premier League");
    addIf("La Liga");
    addIf("Serie A");
    addIf("Bundesliga");
    addIf("Ligue 1");
    addIf("UEFA Avrupa Ligi");
    addIf("UEFA Şampiyonlar Ligi");
    addIf("Dünya Kupası");

    // kalanları da ekle
    for (final l in offers) {
      addIf(l);
    }

    return ordered;
  }

  // --- UI State ---
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final name = (data['name'] ?? 'Hakem').toString();
    final league = (data['selectedLeague'] ?? 'Amatör Lig').toString();
    final score = _asInt(data['refereeScore'] ?? data['score'] ?? 0);

    final offers = _buildOffers(score: score, current: league);
    _selected ??= (score < 40)
        ? league
        : offers.firstWhere((l) => l != league, orElse: () => league);

    final stays = score < 40;
    final resultMsg = stays
        ? "Performans yetersiz. Aynı ligde kalıyorsun."
        : "Birden fazla ligden teklif var. Seç ve yeni sezona başla!";
    final fed = _federation(score);
    final press = _press(score);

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

                  // BAŞLIK (AppBar yok)
                  Text(
                    "Sezon Sonu",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      letterSpacing: 0.6,
                    ),
                  ),

                  const SizedBox(height: 14),

                  // ÜST KART: Profil + puan + durum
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

                        // puan + mesaj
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
                              child: const Icon(Icons.stars_rounded, color: Colors.white, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Sezon Puanı",
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.70),
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "$score",
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.95),
                                      fontWeight: FontWeight.w900,
                                      fontSize: 26,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Text(
                          resultMsg,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: stays
                                ? Colors.white.withValues(alpha: 0.80)
                                : const Color(0xFFFFD54F),
                            fontWeight: FontWeight.w900,
                            fontSize: 14.5,
                            height: 1.25,
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Federasyon + Basın (pill)
                        _infoRow(
                          icon: Icons.account_balance_rounded,
                          text: fed,
                          tone: _InfoTone.blue,
                        ),
                        const SizedBox(height: 8),
                        _infoRow(
                          icon: Icons.campaign_rounded,
                          text: press,
                          tone: _InfoTone.red,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // TEKLİFLER BAŞLIK
                  Row(
                    children: [
                      Text(
                        "Teklifler",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.90),
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                        ),
                        child: Text(
                          "${offers.length} seçenek",
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Teklif Listesi (kartlar glass)
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.only(bottom: 12),
                      itemCount: offers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final lig = offers[i];
                        final disabled = (score < 40 && lig != league);
                        final recommended = (!disabled && lig != league && i == 1); // mantık aynı

                        final selectedNow = (_selected == lig);

                        return Opacity(
                          opacity: disabled ? 0.45 : 1.0,
                          child: _offerCard(
                            title: lig,
                            subtitle: lig == league ? "Mevcut lig" : "Yeni teklif",
                            selected: selectedNow,
                            disabled: disabled,
                            recommended: recommended,
                            onTap: disabled
                                ? null
                                : () => setState(() => _selected = lig),
                          ),
                        );
                      },
                    ),
                  ),

                  // Onay butonu
                  _primaryButton(
                    enabled: _selected != null,
                    text: "SEÇ VE YENİ SEZONA BAŞLA",
                    icon: Icons.arrow_forward_rounded,
                    onTap: _selected == null
                        ? null
                        : () {
                            final nextLeague = _selected!;
                            final nextData = {
                              ...data,
                              'selectedLeague': nextLeague,
                              'refereeScore': 0,
                              'currentWeek': 1,
                              'totalMatches': 0,
                              'correctDecisions': 0,
                              'wrongDecisions': 0,
                              // simülasyon state sıfırla
                              'minute': 0,
                              'decisionCount': 0,
                              'homeScore': 0,
                              'awayScore': 0,
                              'events': <String>[],
                              'resume': false,
                            };

                            // güvenli int’le (mantık aynı)
                            for (final k in [
                              'refereeScore',
                              'currentWeek',
                              'totalMatches',
                              'correctDecisions',
                              'wrongDecisions',
                              'minute',
                              'decisionCount',
                              'homeScore',
                              'awayScore'
                            ]) {
                              final v = nextData[k];
                              if (v is! int) {
                                nextData[k] = _asInt(v);
                              }
                            }

                            Navigator.pushReplacementNamed(
                              context,
                              '/season',
                              arguments: nextData,
                            );
                          },
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
        ],
      ),
    );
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

  Widget _offerCard({
    required String title,
    required String subtitle,
    required bool selected,
    required bool disabled,
    required bool recommended,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: _glassCard(
        child: Row(
          children: [
            // radio görseli
            AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: selected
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
                  color: selected
                      ? Colors.white.withValues(alpha: 0.22)
                      : Colors.white.withValues(alpha: 0.12),
                ),
                boxShadow: [
                  BoxShadow(
                    color: (selected ? const Color(0xFFFF3B30) : Colors.black)
                        .withValues(alpha: selected ? 0.20 : 0.12),
                    blurRadius: 18,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Icon(
                selected ? Icons.check_rounded : Icons.circle_outlined,
                color: Colors.white.withValues(alpha: 0.92),
                size: 22,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontWeight: FontWeight.w900,
                            fontSize: 15.5,
                          ),
                        ),
                      ),
                      if (recommended)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                          ),
                          child: const Text(
                            "Öneri",
                            style: TextStyle(
                              color: Color(0xFFFFD54F),
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.65),
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Icon(
              Icons.chevron_right_rounded,
              color: Colors.white.withValues(alpha: 0.55),
            ),
          ],
        ),
      ),
    );
  }

  Widget _primaryButton({
    required bool enabled,
    required String text,
    required IconData icon,
    required VoidCallback? onTap,
  }) {
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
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
                  letterSpacing: 1.05,
                  fontSize: 14.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String text,
    required _InfoTone tone,
  }) {
    Color accent;
    switch (tone) {
      case _InfoTone.blue:
        accent = const Color(0xFF5AC8FA);
        break;
      case _InfoTone.red:
        accent = const Color(0xFFFF3B30);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: accent.withValues(alpha: 0.16),
              border: Border.all(color: accent.withValues(alpha: 0.35)),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: accent.withValues(alpha: 0.95), size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.78),
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _InfoTone { blue, red }