import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../storage/scenario_storage.dart';

class MatchSimulationPage extends StatefulWidget {
  final Map<String, dynamic> data;

  const MatchSimulationPage({Key? key, required this.data}) : super(key: key);

  @override
  State<MatchSimulationPage> createState() => _MatchSimulationPageState();
}

class _MatchSimulationPageState extends State<MatchSimulationPage> {
  Timer? timer;

  int currentMinute = 0;
  List<String> events = [];
  int homeScore = 0;
  int awayScore = 0;

  final Random random = Random();
  late String homeTeam;
  late String awayTeam;

  List<int> decisionMoments = [];
  int decisionCount = 0;

  int matchCorrect = 0;
  int matchWrong = 0;

  static const List<String> allOptionsPool = [
    'Penaltı',
    'Kırmızı Kart',
    'Ofsayt',
    'Gol',
    'Devam',
    'Sarı Kart',
    'Faul',
    'Elle Oynama',
  ];

  final Map<String, List<String>> leagues = {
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

  int nextEventMinute = 0;
  bool waitingForDecision = false;

  @override
  void initState() {
    super.initState();

    ScenarioStorage.warmUp();

    final numDecisions = 2 + random.nextInt(2);
    while (decisionMoments.length < numDecisions) {
      final moment = 10 + random.nextInt(80);
      if (!decisionMoments.contains(moment)) decisionMoments.add(moment);
    }
    decisionMoments.sort();

    if (widget.data['resume'] == true) {
      currentMinute = (widget.data['minute'] as num?)?.toInt() ?? 0;
      events = List<String>.from(widget.data['events'] ?? []);
      decisionCount = (widget.data['decisionCount'] as num?)?.toInt() ?? 0;

      homeScore = (widget.data['homeScore'] as num?)?.toInt() ?? 0;
      awayScore = (widget.data['awayScore'] as num?)?.toInt() ?? 0;

      homeTeam = (widget.data['homeTeam'] ?? 'Ev Sahibi').toString();
      awayTeam = (widget.data['awayTeam'] ?? 'Deplasman').toString();

      decisionMoments = List<int>.from(widget.data['decisionMoments'] ?? decisionMoments);
      nextEventMinute = (widget.data['nextEventMinute'] as num?)?.toInt() ?? _randomEventGap();

      matchCorrect = (widget.data['matchCorrect'] as num?)?.toInt() ?? 0;
      matchWrong = (widget.data['matchWrong'] as num?)?.toInt() ?? 0;
    } else {
      final selectedLeague = (widget.data['selectedLeague'] ?? 'Amatör Lig').toString();

      var teams = List<String>.from(leagues[selectedLeague] ?? const []);
      if (teams.length < 2) teams = List<String>.from(leagues['Amatör Lig'] ?? const []);
      teams.shuffle();

      homeTeam = teams[0];
      awayTeam = teams[1];

      nextEventMinute = _randomEventGap();
    }

    timer = Timer.periodic(const Duration(milliseconds: 333), (_) => simulateMinute());
  }

  // ✅ Bir tık yavaş: 2–4 dk aralığı
  int _randomEventGap() => currentMinute + [2, 3, 4][random.nextInt(3)];

  List<String> _buildOptions({
    required List<String> correctAnswers,
    required List<String> wrongCandidates,
  }) {
    final set = <String>{};
    for (final c in correctAnswers) {
      final s = c.trim();
      if (s.isNotEmpty) set.add(s);
    }

    final wrong = wrongCandidates
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList()
      ..shuffle();

    while (set.length < 4 && wrong.isNotEmpty) {
      set.add(wrong.removeLast());
    }

    final pool = allOptionsPool.where((x) => !set.contains(x)).toList()..shuffle();
    while (set.length < 4 && pool.isNotEmpty) {
      set.add(pool.removeLast());
    }

    final list = set.toList()..shuffle();
    return list;
  }

  Future<void> _handleDecisionMoment() async {
    if (waitingForDecision) return;
    waitingForDecision = true;

    timer?.cancel();
    timer = null;

    decisionCount += 1;

    widget.data['minute'] = currentMinute;
    widget.data['homeScore'] = homeScore;
    widget.data['awayScore'] = awayScore;
    widget.data['events'] = events;
    widget.data['decisionCount'] = decisionCount;

    widget.data['homeTeam'] = homeTeam;
    widget.data['awayTeam'] = awayTeam;

    widget.data['decisionMoments'] = decisionMoments;
    widget.data['nextEventMinute'] = nextEventMinute;
    widget.data['resume'] = true;

    widget.data['matchCorrect'] = matchCorrect;
    widget.data['matchWrong'] = matchWrong;

    final raw = await ScenarioStorage.getRandomActiveScenario();
    final normalized = ScenarioStorage.normalizeScenario(raw ?? {});

    final scenarioId = (normalized['scenarioId'] ?? '').toString();
    final videoUrl = normalized['videoUrl'] as String?;
    final prompt = (normalized['prompt'] ?? '').toString();

    final correctAnswers = List<String>.from(normalized['correctAnswers'] ?? const <String>[]);
    final wrongCandidates = List<String>.from(normalized['wrongAnswers'] ?? const <String>[]);

    final isMultiSelect = (normalized['isMultiSelect'] == true);
    final maxSelection = (normalized['maxSelection'] as num?)?.toInt() ?? (isMultiSelect ? 2 : 1);

    final pointsCorrect = (normalized['pointsCorrect'] as num?)?.toInt() ?? 10;
    final pointsWrong = (normalized['pointsWrong'] as num?)?.toInt() ?? -5;

    final options = _buildOptions(correctAnswers: correctAnswers, wrongCandidates: wrongCandidates);

    widget.data['scenarioId'] = scenarioId;
    widget.data['scenarioVideoUrl'] = videoUrl;
    widget.data['scenarioPrompt'] = prompt;

    widget.data['scenarioCorrectAnswers'] = correctAnswers;
    widget.data['scenarioOptions'] = options;

    widget.data['scenarioIsMultiSelect'] = isMultiSelect;
    widget.data['scenarioMaxSelection'] = maxSelection;

    widget.data['scenarioPointsCorrect'] = pointsCorrect;
    widget.data['scenarioPointsWrong'] = pointsWrong;

    widget.data['scenarioMinute'] = currentMinute;

    if (!mounted) return;

    Navigator.pushNamed(context, '/match', arguments: widget.data).then((result) {
      if (result is Map) {
        final map = result.cast<String, dynamic>();
        matchCorrect += (map['correct'] as num?)?.toInt() ?? 0;
        matchWrong += (map['wrong'] as num?)?.toInt() ?? 0;
      }

      if (!mounted) return;
      timer = Timer.periodic(const Duration(milliseconds: 333), (_) => simulateMinute());
      waitingForDecision = false;
    });
  }

  void simulateMinute() {
    if (waitingForDecision || currentMinute >= 90) return;

    bool triggerDecision = false;

    setState(() {
      currentMinute++;

      if (currentMinute >= nextEventMinute) {
        final event = "$currentMinute. dakikada ${_generateRandomEvent()}";
        events.insert(0, event);
        nextEventMinute = _randomEventGap();
      } else {
        // ✅ mini olay: biraz azaltsın diye 10% -> 6%
        if (random.nextInt(100) < 6) {
          final mini = "$currentMinute. dakikada ${_generateMiniEvent()}";
          events.insert(0, mini);
        }
      }

      if (decisionCount < decisionMoments.length && decisionMoments.contains(currentMinute)) {
        triggerDecision = true;
      }

      if (!triggerDecision && random.nextInt(100) < 3) {
        final home = random.nextBool();
        if (home) {
          homeScore++;
        } else {
          awayScore++;
        }
        final goalEvent =
            "Gooool! $currentMinute. dakikada ${home ? homeTeam : awayTeam} gol attı!";
        events.insert(0, goalEvent);
      }
    });

    if (triggerDecision) {
      _handleDecisionMoment();
      return;
    }
  }

  String _generateRandomEvent() {
    const sampleEvents = [
      "sert bir faul yapıldı",
      "tartışmalı bir ofsayt pozisyonu yaşandı",
      "ceza sahasında karambol oldu",
      "hakeme yoğun itiraz geldi",
      "top direkten döndü",
      "kaleci kritik bir kurtarış yaptı",
      "korner sonrası karışıklık çıktı",
      "hızlı kontra atağa çıkıldı",
      "orta sahada ikili mücadele sertleşti",
      "tehlikeli bir serbest vuruş kazanıldı",
      "VAR kontrolü beklendi",
      "oyun kısa süre durdu (sakatlık)",
    ];
    return sampleEvents[random.nextInt(sampleEvents.length)];
  }

  String _generateMiniEvent() {
    const miniEvents = [
      "pas hatası yapıldı",
      "kanat bindirmesi geldi",
      "şut denemesi savunmadan döndü",
      "taç çizgisinde mücadele yaşandı",
      "kaleci oyunu çabuk başlattı",
      "tribünler tempo yaptı",
      "hakem avantaj oynattı",
      "orta açıldı, savunma uzaklaştırdı",
    ];
    return miniEvents[random.nextInt(miniEvents.length)];
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Map<String, String> _splitEvent(String text) {
    // "Gooool! 35. dakikada X..." veya "35. dakikada ..."
    final m = RegExp(r'(\d+)\.\s*dakikada\s*(.*)$').firstMatch(text);
    if (m == null) return {'min': '', 'body': text};

    final min = m.group(1) ?? '';
    final tail = (m.group(2) ?? '').trim();

    // Gooool! varsa başta bırak
    if (text.startsWith('Gooool!')) {
      return {'min': min, 'body': 'Gooool! $tail'};
    }
    return {'min': min, 'body': tail};
  }

  @override
  Widget build(BuildContext context) {
    final matchFinished = currentMinute >= 90;
    final minuteProgress = (currentMinute.clamp(0, 90)) / 90.0;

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
                opacity: 0.45,
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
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

                  Row(
                    children: [
                      const SizedBox(width: 42),
                      const Spacer(),
                      Text(
                        "Maç Simülasyonu",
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

                  const SizedBox(height: 14),

                  _glassCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                homeTeam,
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                              child: Text(
                                "$homeScore  -  $awayScore",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                awayTeam,
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // ✅ Dakika ortada (tek pill)
                        Center(
                          child: _pill(icon: Icons.timer_rounded, text: "$currentMinute. dakika"),
                        ),

                        const SizedBox(height: 12),

                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: minuteProgress.clamp(0.0, 1.0),
                            minHeight: 10,
                            backgroundColor: Colors.white.withValues(alpha: 0.10),
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFF3B30)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  Expanded(
                    child: ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.only(bottom: 12),
                      itemCount: events.length,
                      itemBuilder: (context, i) {
                        final e = events[i];
                        final isGoal = e.startsWith("Gooool!");
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: _eventCard(text: e, isGoal: isGoal),
                        );
                      },
                    ),
                  ),

                  if (matchFinished) ...[
                    const SizedBox(height: 10),
                    _primaryButton(
                      text: "SONRAKİ HAFTAYA GEÇ",
                      icon: Icons.fast_forward_rounded,
                      onTap: () {
                        Navigator.pop(context, {
                          'correct': matchCorrect,
                          'wrong': matchWrong,
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===== UI =====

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
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }

  // ✅ SOL KUTU: dakika (renkli), sağ: olay metni
  Widget _eventCard({required String text, required bool isGoal}) {
    final parts = _splitEvent(text);
    final min = parts['min'] ?? '';
    final body = parts['body'] ?? text;

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: isGoal ? 0.13 : 0.09),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: (isGoal ? const Color(0xFFFF3B30) : Colors.white)
                  .withValues(alpha: isGoal ? 0.30 : 0.12),
            ),
            boxShadow: [
              BoxShadow(
                color: (isGoal ? const Color(0xFFFF3B30) : Colors.black)
                    .withValues(alpha: isGoal ? 0.12 : 0.10),
                blurRadius: 18,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 38,
                width: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: isGoal
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFFF3B30), Color(0xFFB00020)],
                        )
                      : LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white.withValues(alpha: 0.14),
                            Colors.white.withValues(alpha: 0.06),
                          ],
                        ),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                ),
                alignment: Alignment.center,
                child: Text(
                  min.isEmpty ? "-" : "$min'",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  body,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
        ),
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
}