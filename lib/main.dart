import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'pages/home_page.dart';
import 'pages/referee_creation_page.dart';
import 'pages/league_selection_page.dart';
import 'pages/season_page.dart';
import 'pages/promotion_page.dart';
import 'pages/match_simulation_page.dart';
import 'pages/match_page.dart';
import 'pages/season_summary_page.dart';
import 'pages/career_select_page.dart';
import 'pages/career_cinematic_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const RefereeGameApp());
}

class RefereeGameApp extends StatelessWidget {
  const RefereeGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hakem Kariyeri',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      initialRoute: '/', // ✅ iOS beyaz ekran fix
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(builder: (_) => const HomePage());

          case '/createCareer':
            return MaterialPageRoute(builder: (_) => const RefereeCreationPage());

          // ✅ NEW: Cinematic route
          case '/careerCinematic':
            final data = settings.arguments;
            if (data is! Map<String, dynamic>) return _errorPage();
            return MaterialPageRoute(
              builder: (_) => CareerCinematicPage(data: data),
            );
          
          

          case '/selectLeague':
            final data = settings.arguments;
            if (data is! Map<String, dynamic>) return _errorPage();
            return MaterialPageRoute(builder: (_) => LeagueSelectionPage(data: data));

          case '/season':
            final data = settings.arguments;
            if (data is! Map<String, dynamic>) return _errorPage();
            return MaterialPageRoute(builder: (_) => SeasonPage(data: data));

          case '/promotion':
            final data = settings.arguments;
            if (data is! Map<String, dynamic>) return _errorPage();
            return MaterialPageRoute(builder: (_) => PromotionPage(data: data));

          case '/simulation':
            final data = settings.arguments;
            if (data is! Map<String, dynamic>) return _errorPage();
            return MaterialPageRoute(builder: (_) => MatchSimulationPage(data: data));

          case '/match':
            final data = settings.arguments;
            if (data is! Map<String, dynamic>) return _errorPage();
            return MaterialPageRoute(builder: (_) => MatchPage(data: data));

          case '/selectCareer':
            return MaterialPageRoute(builder: (_) => const CareerSelectPage());

          case '/season_summary':
            final args = settings.arguments;

            Map<String, dynamic> data = {};
            int totalMatches = 0, correct = 0, wrong = 0;

            if (args is Map<String, dynamic>) {
              data = Map<String, dynamic>.from(args['data'] ?? args);
              totalMatches = (args['totalMatches'] as num?)?.toInt() ?? 0;
              correct = (args['correctDecisions'] as num?)?.toInt() ?? 0;
              wrong = (args['wrongDecisions'] as num?)?.toInt() ?? 0;
            }

            return MaterialPageRoute(
              builder: (_) => SeasonSummaryPage(
                totalMatches: totalMatches,
                correctDecisions: correct,
                wrongDecisions: wrong,
                data: data,
              ),
            );

          default:
            return _errorPage();
        }
      },
    );
  }

  MaterialPageRoute _errorPage() {
    return MaterialPageRoute(
      builder: (_) => const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            'Geçersiz veri iletildi',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }
}