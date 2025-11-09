import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/animations/figma_notifications.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class FigmaShowcaseScreen extends StatefulWidget {
  const FigmaShowcaseScreen({super.key});

  @override
  State<FigmaShowcaseScreen> createState() => _FigmaShowcaseScreenState();
}

class _FigmaShowcaseScreenState extends State<FigmaShowcaseScreen>
    with TickerProviderStateMixin {
  int _selectedTab = 0;

  void _showNotification(FigmaNotificationType type) {
    String title = '';
    String subtitle = '';

    switch (type) {
      case FigmaNotificationType.success:
        title = '¡Éxito!';
        subtitle = 'La operación se completó correctamente';
        break;
      case FigmaNotificationType.error:
        title = 'Error';
        subtitle = 'Algo salió mal, inténtalo de nuevo';
        break;
      case FigmaNotificationType.warning:
        title = 'Advertencia';
        subtitle = 'Revisa la información antes de continuar';
        break;
      case FigmaNotificationType.info:
        title = 'Información';
        subtitle = 'Aquí tienes algunos datos importantes';
        break;
    }

    FigmaNotificationService.show(
      context: context,
      title: title,
      subtitle: subtitle,
      type: type,
    );
  }

  void _showToast(FigmaNotificationType type) {
    String message = '';
    switch (type) {
      case FigmaNotificationType.success:
        message = '¡Operación exitosa!';
        break;
      case FigmaNotificationType.error:
        message = 'Error en la operación';
        break;
      case FigmaNotificationType.warning:
        message = 'Advertencia importante';
        break;
      case FigmaNotificationType.info:
        message = 'Información relevante';
        break;
    }

    FigmaToast.show(
      context: context,
      message: message,
      type: type,
    );
  }

  void _showDialog() {
    FigmaDialog.show(
      context: context,
      title: '¿Estás seguro?',
      content: 'Esta acción no se puede deshacer. ¿Deseas continuar?',
      primaryButtonText: 'Continuar',
      secondaryButtonText: 'Cancelar',
      onPrimaryPressed: () {
        Navigator.of(context).pop();
        FigmaToast.show(
          context: context,
          message: 'Acción confirmada',
          type: FigmaNotificationType.success,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Figma Showcase',
          style: AppTextStyles.display.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _selectedTab = 0;
              });
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          // Tab bar
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                _buildTab('Notificaciones', 0),
                _buildTab('Toasts', 1),
                _buildTab('Dialogs', 2),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 200.ms, duration: 600.ms)
              .slideY(
                begin: 0.2,
                delay: 200.ms,
                duration: 600.ms,
                curve: Curves.easeInOutCubicEmphasized,
              ),

          // Content
          Expanded(
            child: IndexedStack(
              index: _selectedTab,
              children: [
                _buildNotificationsTab(),
                _buildToastsTab(),
                _buildDialogsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOutCubicEmphasized,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            title,
            style: AppTextStyles.button.copyWith(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Notificaciones Animadas',
            style: AppTextStyles.display.copyWith(
              fontWeight: FontWeight.bold,
            ),
          )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideX(begin: -0.2, duration: 400.ms),

          const SizedBox(height: 24),

          _buildNotificationCard(
            'Éxito',
            'Muestra una notificación de éxito',
            Colors.green,
            Icons.check_circle,
            () => _showNotification(FigmaNotificationType.success),
          ),

          const SizedBox(height: 16),

          _buildNotificationCard(
            'Error',
            'Muestra una notificación de error',
            Colors.red,
            Icons.error,
            () => _showNotification(FigmaNotificationType.error),
          ),

          const SizedBox(height: 16),

          _buildNotificationCard(
            'Advertencia',
            'Muestra una notificación de advertencia',
            Colors.orange,
            Icons.warning,
            () => _showNotification(FigmaNotificationType.warning),
          ),

          const SizedBox(height: 16),

          _buildNotificationCard(
            'Información',
            'Muestra una notificación informativa',
            AppColors.primary,
            Icons.info,
            () => _showNotification(FigmaNotificationType.info),
          ),
        ],
      ),
    );
  }

  Widget _buildToastsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Toast Messages',
            style: AppTextStyles.display.copyWith(
              fontWeight: FontWeight.bold,
            ),
          )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideX(begin: -0.2, duration: 400.ms),

          const SizedBox(height: 24),

          _buildNotificationCard(
            'Toast de Éxito',
            'Muestra un toast de éxito en la parte inferior',
            Colors.green,
            Icons.check_circle,
            () => _showToast(FigmaNotificationType.success),
          ),

          const SizedBox(height: 16),

          _buildNotificationCard(
            'Toast de Error',
            'Muestra un toast de error en la parte inferior',
            Colors.red,
            Icons.error,
            () => _showToast(FigmaNotificationType.error),
          ),

          const SizedBox(height: 16),

          _buildNotificationCard(
            'Toast de Advertencia',
            'Muestra un toast de advertencia en la parte inferior',
            Colors.orange,
            Icons.warning,
            () => _showToast(FigmaNotificationType.warning),
          ),

          const SizedBox(height: 16),

          _buildNotificationCard(
            'Toast de Info',
            'Muestra un toast informativo en la parte inferior',
            AppColors.primary,
            Icons.info,
            () => _showToast(FigmaNotificationType.info),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Diálogos Animados',
            style: AppTextStyles.display.copyWith(
              fontWeight: FontWeight.bold,
            ),
          )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideX(begin: -0.2, duration: 400.ms),

          const SizedBox(height: 24),

          _buildNotificationCard(
            'Diálogo de Confirmación',
            'Muestra un diálogo con animaciones suaves',
            Colors.blue,
            Icons.chat_bubble_outline,
            _showDialog,
          ),

          const SizedBox(height: 16),

          _buildNotificationCard(
            'Diálogo Personalizado',
            'Ejemplo de diálogo con contenido personalizado',
            Colors.purple,
            Icons.settings,
            () {
              FigmaDialog.show(
                context: context,
                title: 'Configuración',
                content: 'Aquí puedes ajustar las preferencias de la aplicación.',
                primaryButtonText: 'Guardar',
                secondaryButtonText: 'Cancelar',
                onPrimaryPressed: () {
                  Navigator.of(context).pop();
                  _showToast(FigmaNotificationType.success);
                },
              );
            },
          ),

          const SizedBox(height: 24),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.1),
                  AppColors.secondary.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primary.withOpacity(0.2),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.auto_awesome,
                  size: 48,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  'Sistema Completo',
                  style: AppTextStyles.title.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Este showcase demuestra el sistema completo de notificaciones animadas con transiciones suaves y efectos visuales modernos.',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 500.ms, duration: 600.ms)
              .slideY(
                begin: 0.3,
                delay: 500.ms,
                duration: 600.ms,
                curve: Curves.easeInOutCubicEmphasized,
              ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(
    String title,
    String description,
    Color color,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.title.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: AppColors.textSecondary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 600.ms)
        .slideX(
          begin: 0.2,
          duration: 600.ms,
          curve: Curves.easeInOutCubicEmphasized,
        );
  }
}