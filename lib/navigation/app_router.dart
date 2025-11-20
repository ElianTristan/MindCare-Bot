import 'package:flutter/material.dart';
import '../features/splash/splash_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/onboarding/screens/welcome_screen.dart';
import '../features/onboarding/screens/name_screen.dart';
import '../features/onboarding/screens/goals_screen.dart';
import '../features/onboarding/screens/routine_screen.dart';
import '../features/onboarding/screens/finish_screen.dart';
import '../navigation/bottom_nav_bar.dart';
import '../features/profile/notifications_screen.dart';
import '../features/assessments/phq9/phq9_screen.dart';
import '../features/assessments/phq9/phq9_history_screen.dart';
import '../features/assessments/gad7/gad7_screen.dart';
import '../features/assessments/gad7/gad7_history_screen.dart';
import '../features/mood/screens/mood_entry_screen.dart';
import '../features/mood/screens/mood_history_screen.dart';
import '../features/medication/screens/add_medication_screen.dart';
import '../features/medication/screens/medication_list_screen.dart';
import '../features/medication/screens/daily_pillbox_screen.dart';
import '../features/medication/screens/medication_stats_screen.dart';
import '../features/showcase/simple_showcase_screen.dart';
import '../features/chat/gemini_test_screen.dart';
import '../core/animations/figma_transitions.dart';

class AppRouter {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  static Route<dynamic> generate(RouteSettings settings) {
    Widget page;
    switch (settings.name) {
      case '/':
        page = const SplashScreen();
        break;
      case '/login':
        page = const LoginScreen();
        break;
      case '/register':
        page = const RegisterScreen();
        break;
      case '/forgot':
        page = const ForgotPasswordScreen();
        break;
      case '/onboarding/welcome':
        page = const WelcomeScreen();
        break;
      case '/onboarding/name':
        page = const NameScreen();
        break;
      case '/onboarding/goals':
        page = const GoalsScreen();
        break;
      case '/onboarding/routine':
        page = const RoutineScreen();
        break;
      case '/onboarding/finish':
        page = const FinishScreen();
        break;
      case '/app':
        page = const BottomNavBar();
        break;
      case '/settings/notifications':
        page = const NotificationsScreen();
        break;
      case '/assessments/phq9':
        page = const Phq9Screen();
        break;
      case '/assessments/phq9/history':
        page = const Phq9HistoryScreen();
        break;
      case '/assessments/gad7':
        page = const Gad7Screen();
        break;
      case '/assessments/gad7/history':
        page = const Gad7HistoryScreen();
        break;
      case '/mood/entry':
        page = const MoodEntryScreen();
        break;
      case '/mood/history':
        page = const MoodHistoryScreen();
        break;
      case '/medication/add':
        page = const AddMedicationScreen();
        break;
      case '/medication/list':
        page = const MedicationListScreen();
        break;
      case '/medication/daily':
        page = const DailyPillboxScreen();
        break;
      case '/medication/stats':
        page = const MedicationStatsScreen();
        break;
      case '/showcase':
        page = const FigmaShowcaseScreen();
        break;
      case '/debug/gemini':
        page = const GeminiTestScreen();
        break;
      default:
        page = const Scaffold(body: Center(child: Text('Ruta no encontrada')));
    }

    // Aplicar transiciones tipo Figma según el tipo de pantalla
    if (settings.name == '/') {
      // Splash sin transición
      return MaterialPageRoute(builder: (_) => page, settings: settings);
    } else if (settings.name?.startsWith('/onboarding/') == true ||
               settings.name?.startsWith('/auth/') == true) {
      // Onboarding y auth con slide desde la derecha
      return FigmaPageTransitions.slideFromRight(page, settings: settings);
    } else if (settings.name?.contains('/entry') == true ||
               settings.name?.contains('/add') == true) {
      // Pantallas de entrada/creación con slide desde abajo
      return FigmaPageTransitions.slideFromBottom(page, settings: settings);
    } else {
      // Resto de pantallas con transición figma suave
      return FigmaPageTransitions.figmaStyle(page, settings: settings);
    }
  }
}
