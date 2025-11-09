import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Minimalist typography system
/// Clean hierarchy with generous line heights and restrained weights
class AppTextStyles {
  // Display: Large, impactful headings
  static final display = GoogleFonts.poppins(
    fontSize: 32,
    fontWeight: FontWeight.w300,
    letterSpacing: -0.5,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  // Headline: Section titles
  static final headline = GoogleFonts.poppins(
    fontSize: 24,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.3,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  // Title: Card/component titles
  static final title = GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  // Body: Primary content text
  static final body = GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.1,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  // Body secondary: Supporting text
  static final bodySecondary = GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.1,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  // Caption: Small labels, metadata
  static final caption = GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.2,
    height: 1.4,
    color: AppColors.textSecondary,
  );

  // Button: Button labels
  static final button = GoogleFonts.poppins(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.2,
  );

  // Overline: Uppercase small labels
  static final overline = GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
    height: 1.3,
    color: AppColors.textSecondary,
  );

  // === ESTILOS ESPECÍFICOS POR PANTALLA ===
  
  // Chat Screen: Más legible y casual
  static final chatMessage = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textPrimary,
  );
  
  static final chatTime = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  // Onboarding: Más elegante y grande
  static final onboardingTitle = GoogleFonts.playfairDisplay(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  static final onboardingSubtitle = GoogleFonts.inter(
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  // Home Screen: Warm y acogedora
  static final homeGreeting = GoogleFonts.nunito(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // Profile: Professional y clean
  static final profileName = GoogleFonts.sourceSans3(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static final profileDetail = GoogleFonts.sourceSans3(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  // Medication/Routine: Medical y clara
  static final medicationName = GoogleFonts.roboto(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static final medicationTime = GoogleFonts.robotoMono(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.primary,
  );

  // === EJEMPLO DE FUENTE PERSONALIZADA ===
  // Descomenta cuando tengas los archivos .ttf en assets/fonts/
  /*
  static const customFont = TextStyle(
    fontFamily: 'MyCustomFont',  // Nombre del pubspec.yaml
    fontSize: 16,
    fontWeight: FontWeight.w400,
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
      default:
        return body;
    }
  }
}
