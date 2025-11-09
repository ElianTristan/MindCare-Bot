import 'package:flutter/material.dart';
import 'navigation/app_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme/theme_provider.dart';
import 'firebase_options.dart';
import 'core/avatar/avatar_controller.dart';
import 'core/avatar/avatar_scope.dart';
import 'core/theme/theme_controller.dart';
import 'core/theme/theme_scope.dart';
import 'core/services/notification_service.dart';
import 'core/animations/figma_scroll_behavior.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Initialize notifications before building the app to avoid race conditions
  await NotificationService.instance.initialize();
  final themeController = ThemeController();
  await themeController.load();
  runApp(MindCareApp(themeController: themeController));
}

class MindCareApp extends StatelessWidget {
  const MindCareApp({super.key, required this.themeController});
  final ThemeController themeController;
  static final AvatarController _avatarController = AvatarController();

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: themeController,
      child: AvatarScope(
        controller: _avatarController,
        child: Builder(
          builder: (context) {
            final mode = ThemeScope.of(context).mode;
            return MaterialApp(
              title: 'MindCare Bot',
              navigatorKey: AppRouter.navigatorKey,
              theme: ThemeProvider.lightTheme,
              darkTheme: ThemeProvider.darkTheme,
              themeMode: mode,
              onGenerateRoute: AppRouter.generate,
              initialRoute: '/',
              debugShowCheckedModeBanner: false,
              // Configuraciones tipo Figma
              themeAnimationCurve: Curves.easeInOutCubicEmphasized,
              themeAnimationDuration: const Duration(milliseconds: 600),
              scrollBehavior: FigmaScrollBehavior(),
            );
          },
        ),
      ),
    );
  }
}
