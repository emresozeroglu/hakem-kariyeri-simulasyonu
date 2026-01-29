import 'dart:ui';
import 'package:flutter/material.dart';
import '../storage/career_storage.dart';

class CareerSelectPage extends StatefulWidget {
  const CareerSelectPage({super.key});

  @override
  State<CareerSelectPage> createState() => _CareerSelectPageState();
}

class _CareerSelectPageState extends State<CareerSelectPage> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = CareerStorage.getCareers();
  }

  int _asInt(dynamic v) {
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  Future<void> _confirmAndDelete(Map<String, dynamic> career) async {
    final careerId = career['careerId'];
    final name = (career['name'] ?? 'Hakem').toString();

    final ok = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.55),
      builder: (_) => Material(
        type: MaterialType.transparency, // ✅ sarı çizgi/focus underline fix
        child: Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                width: 300,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.14)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Kariyer Silinecek",
                      style: TextStyle(
                        decoration: TextDecoration.none, // ✅ underline kapat
                        color: Colors.white.withOpacity(0.90),
                        fontWeight: FontWeight.w800,
                        fontSize: 15.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "$name kariyerini silmek istediğine emin misin?",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        decoration: TextDecoration.none, // ✅ underline kapat
                        color: Colors.white.withOpacity(0.72),
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _dialogButton(
                            text: "Vazgeç",
                            danger: false,
                            onTap: () => Navigator.pop(context, false),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _dialogButton(
                            text: "Sil",
                            danger: true,
                            onTap: () => Navigator.pop(context, true),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (ok == true) {
      await CareerStorage.deleteCareer(careerId);
      if (!mounted) return;
      setState(() {
        _future = CareerStorage.getCareers();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  const SizedBox(height: 12),

                  // ÜST BAR
                  Row(
                    children: [
                      _backButton(),
                      const Spacer(),
                      Text(
                        "Kariyer Seçimi",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.92),
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 42),
                    ],
                  ),

                  const SizedBox(height: 22),

                  Expanded(
                    child: FutureBuilder<List<Map<String, dynamic>>>(
                      future: _future,
                      builder: (context, snap) {
                        if (!snap.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(color: Colors.white),
                          );
                        }

                        final careers = snap.data!;
                        if (careers.isEmpty) {
                          return Center(
                            child: Text(
                              "Kayıtlı kariyer yok",
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.75),
                                fontSize: 16,
                              ),
                            ),
                          );
                        }

                        return ListView.separated(
                          itemCount: careers.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 14),
                          itemBuilder: (context, i) {
                            final c = careers[i];

                            final name = (c['name'] ?? 'Hakem').toString();
                            final league =
                                (c['selectedLeague'] ?? 'Lig seçilmedi').toString();
                            final week = _asInt(c['currentWeek'] ?? 1);
                            final seasonStart =
                                _asInt(c['currentSeasonStartYear'] ?? 2024);
                            final seasonText = "$seasonStart-${seasonStart + 1}";

                            return _glassCard(
                              child: InkWell(
                                onTap: () {
                                  Navigator.pushReplacementNamed(
                                    context,
                                    '/season',
                                    arguments: c,
                                  );
                                },
                                child: Row(
                                  children: [
                                    _trophyBadge(),
                                    const SizedBox(width: 14),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            name,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 17,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            "$league • $seasonText • Hafta $week/34",
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.65),
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    IconButton(
                                      icon: const Icon(Icons.delete_outline,
                                          color: Colors.redAccent),
                                      onPressed: () => _confirmAndDelete(c),
                                    ),
                                    Icon(Icons.chevron_right,
                                        color: Colors.white.withOpacity(0.6)),
                                  ],
                                ),
                              ),
                            );
                          },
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

  // ==== WIDGETLER ====

  Widget _backButton() {
    return GestureDetector(
      onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
      child: Container(
        height: 42,
        width: 42,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.14)),
        ),
        child: Icon(
          Icons.arrow_back_rounded,
          color: Colors.white.withOpacity(0.9),
        ),
      ),
    );
  }

  Widget _trophyBadge() {
    return Container(
      height: 50,
      width: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFFFF3B30), Color(0xFFB00020)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF3B30).withOpacity(0.40),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.emoji_events_rounded,
        color: Colors.white,
        size: 22,
      ),
    );
  }

  Widget _dialogButton({
    required String text,
    required bool danger,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: danger
              ? const Color(0xFFFF3B30)
              : Colors.white.withOpacity(0.12),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            decoration: TextDecoration.none, // ✅ underline kapat
            color: danger ? Colors.white : Colors.white.withOpacity(0.85),
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.10),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withOpacity(0.14)),
          ),
          child: child,
        ),
      ),
    );
  }
}