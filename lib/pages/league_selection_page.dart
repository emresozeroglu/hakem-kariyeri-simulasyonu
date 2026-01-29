import 'dart:ui';
import 'package:flutter/material.dart';
import '../storage/career_storage.dart';

class LeagueSelectionPage extends StatelessWidget {
  final Map<String, dynamic> data;

  const LeagueSelectionPage({Key? key, required this.data}) : super(key: key);

  static const Map<String, List<String>> leagues = <String, List<String>>{
    "Amatör Lig": [
      "Mahalle Gücü", "Gençlik Spor", "Anadolu Yıldızı", "Demir Yolspor",
      "Çelik Spor", "Altınordu Amatör", "Mavi Yıldız", "Yeşilova Spor"
    ],
    "3. Lig": [
      "Çorum FK", "Isparta 32 Spor", "Batman Petrolspor", "Van Spor",
      "Zonguldak Kömürspor", "Bayrampaşa", "Ofspor", "Tepecikspor"
    ],
    "2. Lig": [
      "Sakaryaspor", "Kocaelispor", "Eskişehirspor", "Karşıyaka",
      "Altay", "Bodrumspor", "İskenderunspor", "Afyonspor"
    ],
    "1. Lig": [
      "Göztepe", "Boluspor", "Erzurumspor", "Gençlerbirliği",
      "Manisa FK", "Adanaspor", "Bandırmaspor", "Ümraniyespor"
    ],
    "Süper Lig": [
      "Galatasaray", "Fenerbahçe", "Beşiktaş", "Trabzonspor",
      "Başakşehir", "Adana Demirspor", "Konyaspor", "Sivasspor"
    ],
    "Premier League": [
      "Manchester City", "Liverpool", "Arsenal", "Chelsea",
      "Manchester United", "Tottenham", "Newcastle", "Aston Villa"
    ],
    "La Liga": [
      "Real Madrid", "Barcelona", "Atletico Madrid", "Sevilla",
      "Real Sociedad", "Villarreal", "Valencia", "Athletic Bilbao"
    ],
    "Serie A": [
      "Juventus", "Inter", "AC Milan", "Napoli",
      "Roma", "Lazio", "Atalanta", "Fiorentina"
    ],
    "Bundesliga": [
      "Bayern Münih", "Borussia Dortmund", "RB Leipzig",
      "Leverkusen", "Mönchengladbach", "Schalke 04",
      "Eintracht Frankfurt", "Stuttgart"
    ],
    "Ligue 1": [
      "PSG", "Marsilya", "Lyon", "Monaco",
      "Lille", "Nice", "Rennes", "Nantes"
    ],
    "Eredivisie": [
      "Ajax", "PSV", "Feyenoord", "AZ Alkmaar",
      "Twente", "Utrecht", "Vitesse", "Heerenveen"
    ],
    "Primeira Liga": [
      "Porto", "Benfica", "Sporting CP", "Braga",
      "Guimaraes", "Boavista", "Maritimo", "Rio Ave"
    ],
    "Championship": [
      "Leeds United", "Leicester City", "Southampton",
      "Norwich City", "Watford", "Middlesbrough",
      "Sunderland", "Blackburn Rovers"
    ],
    "Serie B": [
      "Parma", "Palermo", "Cagliari", "Brescia",
      "Genoa", "Frosinone", "Pisa", "SPAL"
    ],
    "Segunda División": [
      "Granada", "Levante", "Zaragoza", "Alavés",
      "Las Palmas", "Sporting Gijón", "Leganés", "Oviedo"
    ],
    "UEFA Avrupa Konferans Ligi": [
      "Fiorentina", "West Ham United", "Nice", "Anderlecht",
      "AZ Alkmaar", "Basel", "Gent", "Partizan"
    ],
    "UEFA Avrupa Ligi": [
      "Sevilla", "Arsenal", "Roma", "Leverkusen",
      "Benfica", "Sporting CP", "Ajax", "Fenerbahçe"
    ],
    "UEFA Şampiyonlar Ligi": [
      "Real Madrid", "Manchester City", "Bayern Münih",
      "PSG", "Liverpool", "Barcelona", "Juventus", "Chelsea"
    ],
    "Avrupa Şampiyonası": [
      "Türkiye", "Almanya", "İspanya", "İtalya",
      "Fransa", "Portekiz", "Hollanda", "İngiltere"
    ],
    "Copa América": [
      "Arjantin", "Brezilya", "Uruguay", "Şili",
      "Kolombiya", "Paraguay", "Ekvador", "Peru"
    ],
    "Dünya Kupası": [
      "Brezilya", "Almanya", "Arjantin", "Fransa",
      "İtalya", "İspanya", "Portekiz", "İngiltere"
    ],
  };

  @override
  Widget build(BuildContext context) {
    final keys = leagues.keys.toList();
    final name = (data['name'] ?? 'Hakem').toString();

    return Scaffold(
      body: Stack(
        children: [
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

          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.50,
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 10),

                  // BAŞLIK (geri tuşu yok, ortalı)
                  Center(
                    child: Text(
                      "Lig Seçimi",
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  _glassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Başlangıç Ligi",
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.94),
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "$name, kariyerine başlayacağın ligi seç.",
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.76),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Yeni kariyerler sadece Amatör Lig’den başlayabilir.",
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.62),
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.only(top: 6, bottom: 12),
                      itemCount: keys.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final league = keys[index];
                        final teams = leagues[league] ?? const <String>[];
                        final bool isAmateur = league == "Amatör Lig";

                        return _PressScale(
                          enabled: true,
                          onTap: () async {
                            if (!isAmateur) return;

                            final newData = Map<String, dynamic>.from(data);
                            newData['selectedLeague'] = league;

                            final careerId = newData['careerId'];
                            if (careerId is String && careerId.isNotEmpty) {
                              await CareerStorage.updateCareer(careerId, {
                                'selectedLeague': league,
                              });
                            }

                            if (!context.mounted) return;

                            Navigator.pushReplacementNamed(
                              context,
                              '/season',
                              arguments: newData,
                            );
                          },
                          child: Opacity(
                            opacity: isAmateur ? 1 : 0.55,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: isAmateur ? 0.11 : 0.08),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isAmateur
                                      ? const Color(0xFFFF3B30).withValues(alpha: 0.40)
                                      : Colors.white.withValues(alpha: 0.10),
                                ),
                              ),
                              child: Row(
                                children: [
                                  _leagueBadge(isActive: isAmateur),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          league,
                                          style: TextStyle(
                                            color: Colors.white.withValues(alpha: isAmateur ? 0.95 : 0.72),
                                            fontWeight: FontWeight.w900,
                                            fontSize: 16,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          teams.join(", "),
                                          style: TextStyle(
                                            color: Colors.white.withValues(alpha: isAmateur ? 0.72 : 0.50),
                                            fontWeight: FontWeight.w700,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isAmateur)
                                    Icon(Icons.chevron_right, color: Colors.white.withValues(alpha: 0.65)),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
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

  Widget _glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _leagueBadge({required bool isActive}) {
    return Container(
      height: 46,
      width: 46,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isActive
              ? const [Color(0xFFFF3B30), Color(0xFFB00020)]
              : [
                  Colors.white.withValues(alpha: 0.10),
                  Colors.white.withValues(alpha: 0.06),
                ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.emoji_events_rounded,
        color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.65),
        size: 22,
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
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}