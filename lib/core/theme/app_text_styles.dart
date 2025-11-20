import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Minimalist typography system
/// Clean hierarchy with generous line heights and restrained weights
class AppTextStyles {
  static const String appleFontFamily = 'SF Pro Text';
  static const List<String> appleFontFallback = <String>[
    'SF Pro Display',
    '.SF Pro Text',
    '.SF Pro Display',
    'San Francisco',
    'Helvetica Neue',
    'Helvetica',
    'Arial',
    'sans-serif',
  ];

  static TextStyle _apple({
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w400,
    double letterSpacing = 0.1,
    double height = 1.5,
    Color color = AppColors.textPrimary,
  }) {
    return TextStyle(
      fontFamily: appleFontFamily,
      fontFamilyFallback: appleFontFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      height: height,
      color: color,
    );
  }

  // Display: Large, impactful headings
  static final display = _apple(
    fontSize: 36,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    height: 1.2,
  );

  // Splash/logo center stage
  static final splashLogo = _apple(
    fontSize: 48,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.0,
    height: 1.05,
  );

  static final splashTagline = _apple(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textSecondary,
  );

  // Auth hero copy
  static final authWelcome = _apple(
    fontSize: 42,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.8,
    height: 1.05,
  );

  static final authSubtitle = _apple(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: AppColors.textSecondary,
  );

  // Headline: Section titles (Apple SF)
  static final headline = _apple(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    height: 1.3,
  );

  // Title: Card/component titles (Apple SF)
  static final title = _apple(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.4,
  );

  // Body: Primary content text (Apple SF)
  static final body = _apple();

  // Body secondary: Supporting text
  static final bodySecondary = _apple(color: AppColors.textSecondary);

  // Caption: Small labels, metadata
  static final caption = _apple(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.2,
    height: 1.4,
    color: AppColors.textSecondary,
  );

  // Button: Button labels (Apple SF)
  static final button = _apple(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.2,
  );

  // Overline: Uppercase small labels
  static final overline = _apple(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
    height: 1.3,
    color: AppColors.textSecondary,
  );

  // === ESTILOS ESPECÍFICOS POR PANTALLA ===

  // Chat Screen: Más legible y casual (Apple SF)
  static final chatMessage = _apple(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static final chatTime = _apple(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.3,
    color: AppColors.textSecondary,
  );

  // Onboarding: Más elegante y grande
  static final onboardingTitle = display.copyWith(
    fontSize: 30,
    fontWeight: FontWeight.w700,
  );

  static final onboardingSubtitle = _apple(
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  // Home Screen: Warm y acogedora
  static final homeGreeting = _apple(
    fontSize: 22,
    fontWeight: FontWeight.w600,
  );

  // Profile: Professional y clean
  static final profileName = _apple(
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );

  static final profileDetail = _apple(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  // Medication/Routine: Medical y clara
  static final medicationName = _apple(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  static final medicationTime = GoogleFonts.jetBrainsMono(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.primary,
  );

  // Assessment Screen: Profesional y confiable
  static final assessmentTitle = _apple(
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );

  static final assessmentQuestion = _apple(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  // Tools Screen: Técnica y moderna
  static final toolTitle = _apple(
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );

  static final toolDescription = _apple(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textSecondary,
  );

  // === FUENTES PERSONALIZADAS ===
  // Lamoric Rowen y SF Pro necesitan que agregues sus archivos .ttf en assets/fonts/
  // Revisa CUSTOM_FONTS_GUIDE.md para instrucciones y licencias.

  /*
  // Ejemplo: Registrar la fuente Lamoric Rowen
  static const lamoricDisplay = TextStyle(
    fontFamily: 'LamoricRowen',
    fontSize: 36,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    color: AppColors.textPrimary,
  );

  // Ejemplo: Registrar SF Pro Text oficial de Apple
  static const sfProBody = TextStyle(
    fontFamily: 'SF Pro Text',
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textPrimary,
  );
  */

  // === UTILIDADES ===
  // Función para cambiar la fuente de toda una pantalla:
  static TextStyle getScreenTextStyle(String screenName) {
    switch (screenName) {
      case 'home':
        return homeGreeting;
      case 'chat':
        return chatMessage;
      case 'onboarding':
        return onboardingTitle;
      case 'profile':
        return profileName;
      case 'medication':
        return medicationName;
      case 'assessment':
        return assessmentTitle;
      case 'tools':
        return toolTitle;
      default:
        return body;
    }
  }
}
