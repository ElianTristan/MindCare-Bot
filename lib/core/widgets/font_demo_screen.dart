import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Pantalla de demostración de fuentes
/// Úsala para ver cómo se ven todas tus fuentes personalizadas
///
/// Para navegar a esta pantalla:
/// Navigator.push(context, MaterialPageRoute(builder: (_) => FontDemoScreen()));
class FontDemoScreen extends StatelessWidget {
  const FontDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demostración de Fuentes'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection('Fuentes de Google Fonts (ya disponibles)'),
          _buildFontExample('Inter', 'Inter'),
          _buildFontExample('Montserrat', 'Montserrat'),
          _buildFontExample('Outfit', 'Outfit'),
          _buildFontExample('Plus Jakarta Sans', 'PlusJakartaSans'),
          _buildFontExample('Manrope', 'Manrope'),
          _buildFontExample('DM Sans', 'DMSans'),
          _buildFontExample('Space Grotesk', 'SpaceGrotesk'),
          _buildFontExample('Quicksand', 'Quicksand'),
          _buildFontExample('Work Sans', 'WorkSans'),
          _buildFontExample('Rubik', 'Rubik'),
          _buildFontExample('JetBrains Mono', 'JetBrainsMono'),
          _buildFontExample('Lexend', 'Lexend'),
          _buildFontExample('Sora', 'Sora'),

          const SizedBox(height: 32),
          _buildSection('Fuentes Personalizadas (configura en pubspec.yaml)'),

          // Descomenta estas cuando agregues tus fuentes personalizadas
          _buildCustomFontExample('Comfortaa', 'Comfortaa'),
          _buildCustomFontExample(
              'Lato', 'Lato'),
          _buildCustomFontExample('Mi Fuente', 'MiFuentePersonalizada'),

          const SizedBox(height: 32),
          _buildUsageInstructions(),
        ],
      ),
    );
  }

  Widget _buildSection(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildFontExample(String name, String fontFamily) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'El rápido zorro marrón salta sobre el perro perezoso',
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 18,
                fontWeight: FontWeight.w400,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'The quick brown fox jumps over the lazy dog',
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '0123456789 !@#\$%^&*()',
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w300,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomFontExample(String name, String fontFamily) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.primary.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Requiere configuración',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: AppColors.warning,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Descarga esta fuente y configura pubspec.yaml',
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Ver CUSTOM_FONTS_GUIDE.md para instrucciones',
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w300,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsageInstructions() {
    return Card(
      color: AppColors.primary.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📖 Cómo usar estas fuentes',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            _buildInstructionStep(
              '1',
              'En cualquier Text widget',
              "Text('Hola', style: TextStyle(fontFamily: 'Comfortaa'))",
            ),
            _buildInstructionStep(
              '2',
              'En AppTextStyles.dart',
              "static final custom = TextStyle(fontFamily: 'Lato', ...)",
            ),
            _buildInstructionStep(
              '3',
              'En ThemeProvider.dart',
              "textTheme: TextTheme(displayLarge: TextStyle(fontFamily: 'Quicksand'))",
            ),
            const SizedBox(height: 12),
            const Text(
              '💡 Tip: Las fuentes de Google Fonts ya están disponibles.\nPara fuentes personalizadas, lee CUSTOM_FONTS_GUIDE.md',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionStep(String number, String title, String code) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    code,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
