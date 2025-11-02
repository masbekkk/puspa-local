import 'package:flutter/material.dart';
import 'package:local_flora_app/screens/home_screen.dart';
import 'package:local_flora_app/screens/qr_scanner_screen.dart';
import 'package:local_flora_app/screens/ar_webview_screen.dart';
import 'package:local_flora_app/screens/flora_content_screen.dart';
import 'package:local_flora_app/screens/quiz_results_screen.dart';
import 'package:local_flora_app/screens/create_room_screen.dart';
import 'package:local_flora_app/screens/join_room_screen.dart';
import 'package:local_flora_app/screens/waiting_room_screen.dart';
import 'package:local_flora_app/screens/leaderboard_screen.dart';
import 'package:local_flora_app/providers/quiz_provider.dart';
import 'package:local_flora_app/models/flora.dart';
import 'package:local_flora_app/models/leaderboard.dart';

/// Route name constants
class Routes {
  static const String home = '/';
  static const String qrScanner = '/qr-scanner';
  static const String arView = '/ar-view';
  static const String quiz = '/quiz';
  static const String quizResults = '/quiz-results';
  static const String createRoom = '/create-room';
  static const String joinRoom = '/join-room';
  static const String waitingRoom = '/waiting-room';
  static const String multiplayerQuiz = '/multiplayer-quiz';
  static const String leaderboard = '/leaderboard';
}

/// App route configuration
class AppRoutes {
  static Map<String, WidgetBuilder> get routes {
    return {
      Routes.home: (context) => const HomeScreen(),
      Routes.qrScanner: (context) => const QRScannerScreen(),
      Routes.arView: (context) {
        final url = ModalRoute.of(context)?.settings.arguments as String?;
        if (url == null) {
          return const Scaffold(
            body: Center(child: Text('No URL provided')),
          );
        }
        return ARWebViewScreen(url: url);
      },
      Routes.quiz: (context) {
        final flora = ModalRoute.of(context)?.settings.arguments as Flora?;
        if (flora == null) {
          return const Scaffold(
            body: Center(child: Text('No flora data provided')),
          );
        }
        return FloraContentScreen(flora: flora);
      },
      Routes.quizResults: (context) {
        final quizState = ModalRoute.of(context)?.settings.arguments as QuizState?;
        if (quizState == null) {
          return const Scaffold(
            body: Center(child: Text('No quiz results provided')),
          );
        }
        return QuizResultsScreen(quizState: quizState);
      },
      Routes.createRoom: (context) => const CreateRoomScreen(),
      Routes.joinRoom: (context) => const JoinRoomScreen(),
      Routes.waitingRoom: (context) => const WaitingRoomScreen(),
      Routes.multiplayerQuiz: (context) {
        // Multiplayer quiz screen will be implemented
        return const Scaffold(
          body: Center(child: Text('Multiplayer Quiz - Coming Soon')),
        );
      },
      Routes.leaderboard: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        Leaderboard? leaderboard;
        String? currentPlayerId;
        
        // Handle different argument types
        if (args is Leaderboard) {
          leaderboard = args;
        } else if (args is Map<String, dynamic>) {
          leaderboard = args['leaderboard'] as Leaderboard?;
          currentPlayerId = args['currentPlayerId'] as String?;
        }
        
        return LeaderboardScreen(
          leaderboard: leaderboard,
          currentPlayerId: currentPlayerId,
          useDummyData: leaderboard == null, // Use dummy data if none provided
        );
      },
    };
  }
}

