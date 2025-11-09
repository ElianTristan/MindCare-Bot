import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/animations/figma_widgets.dart';
import '../../core/animations/figma_form_widgets.dart';
import '../../core/animations/figma_loading_widgets.dart';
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
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  bool _isChecked = false;
  bool _isSwitch = false;
  bool _isLoading = false;
  int _selectedTab = 0;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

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

  void _simulateLoading() {
    setState(() {
      _isLoading = true;
    });

    Future.delayed(const Duration(seconds: 3), () {
      setState(() {
        _isLoading = false;
      });
      _showToast(FigmaNotificationType.success);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            FigmaAppBar(
              title: 'Figma Showcase',
              showBackButton: true,
              actions: [
                FigmaIconButton(
                  icon: Icons.refresh,
                  onPressed: () {
                    setState(() {
                      _selectedTab = 0;
                      _isChecked = false;
                      _isSwitch = false;
                      _emailController.clear();
                      _passwordController.clear();
                    });
                  },
                ),
              ],
            )
                .animate()
                .fadeIn(duration: 600.ms)
                .slideY(
                  begin: -0.2,
                  duration: 600.ms,
                  curve: Curves.easeInOutCubicEmphasized,
                ),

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
                  _buildTab('Widgets', 0),
                  _buildTab('Forms', 1),
                  _buildTab('States', 2),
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
                  _buildWidgetsTab(),
                  _buildFormsTab(),
                  _buildStatesTab(),
                ],
              ),
            ),
          ],
        ),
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

  Widget _buildWidgetsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cards Section
          FigmaText(
            'Cards y Contenedores',
            style: AppTextStyles.title.copyWith(
              fontWeight: FontWeight.bold,
            ),
          )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideX(begin: -0.2, duration: 400.ms),

          const SizedBox(height: 16),

          FigmaCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.secondary],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.star,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tarjeta Animada',
                            style: AppTextStyles.title.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Con efectos visuales',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Esta es una tarjeta con animaciones suaves y efectos visuales modernos que mejoran la experiencia del usuario.',
                  style: AppTextStyles.body,
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Buttons Section
          FigmaText(
            'Botones Animados',
            style: AppTextStyles.title.copyWith(
              fontWeight: FontWeight.bold,
            ),
          )
              .animate()
              .fadeIn(delay: 200.ms, duration: 400.ms)
              .slideX(begin: -0.2, delay: 200.ms, duration: 400.ms),

          const SizedBox(height: 16),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FigmaButton(
                text: 'Primario',
                onPressed: () => _showToast(FigmaNotificationType.success),
                icon: Icons.check,
              ),
              FigmaButton(
                text: 'Secundario',
                onPressed: () => _showToast(FigmaNotificationType.info),
                isOutlined: true,
                icon: Icons.info,
              ),
              FigmaButton(
                text: 'Cargando...',
                onPressed: null,
                isLoading: true,
                backgroundColor: AppColors.secondary,
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Notifications Section
          FigmaText(
            'Notificaciones',
            style: AppTextStyles.title.copyWith(
              fontWeight: FontWeight.bold,
            ),
          )
              .animate()
              .fadeIn(delay: 400.ms, duration: 400.ms)
              .slideX(begin: -0.2, delay: 400.ms, duration: 400.ms),

          const SizedBox(height: 16),

          FigmaGridView(
            crossAxisCount: 2,
            children: [
              FigmaCard(
                onTap: () => _showNotification(FigmaNotificationType.success),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Éxito',
                      style: AppTextStyles.button.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              FigmaCard(
                onTap: () => _showNotification(FigmaNotificationType.error),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.error,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Error',
                      style: AppTextStyles.button.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              FigmaCard(
                onTap: () => _showNotification(FigmaNotificationType.warning),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.warning,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Advertencia',
                      style: AppTextStyles.button.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              FigmaCard(
                onTap: () => _showNotification(FigmaNotificationType.info),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.info,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Info',
                      style: AppTextStyles.button.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FigmaText(
            'Formularios Animados',
            style: AppTextStyles.title.copyWith(
              fontWeight: FontWeight.bold,
            ),
          )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideX(begin: -0.2, duration: 400.ms),

          const SizedBox(height: 24),

          FigmaTextField(
            label: 'Email',
            hint: 'Ingresa tu email',
            controller: _emailController,
            focusNode: _emailFocus,
            prefixIcon: Icons.email,
            keyboardType: TextInputType.emailAddress,
            helperText: 'Usaremos tu email para enviarte notificaciones',
          ),

          const SizedBox(height: 20),

          FigmaTextField(
            label: 'Contraseña',
            hint: 'Ingresa tu contraseña',
            controller: _passwordController,
            focusNode: _passwordFocus,
            prefixIcon: Icons.lock,
            suffixIcon: Icons.visibility,
            obscureText: true,
            onSuffixTap: () {
              FigmaToast.show(
                context: context,
                message: 'Mostrar/Ocultar contraseña',
                type: FigmaNotificationType.info,
              );
            },
          ),

          const SizedBox(height: 32),

          FigmaText(
            'Controles Interactivos',
            style: AppTextStyles.title.copyWith(
              fontWeight: FontWeight.bold,
            ),
          )
              .animate()
              .fadeIn(delay: 200.ms, duration: 400.ms)
              .slideX(begin: -0.2, delay: 200.ms, duration: 400.ms),

          const SizedBox(height: 16),

          FigmaCard(
            child: Column(
              children: [
                FigmaCheckbox(
                  value: _isChecked,
                  onChanged: (value) => setState(() => _isChecked = value!),
                  label: 'Acepto los términos y condiciones',
                ),
                const SizedBox(height: 16),
                FigmaSwitch(
                  value: _isSwitch,
                  onChanged: (value) => setState(() => _isSwitch = value),
                  label: 'Recibir notificaciones',
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: FigmaButton(
              text: _isLoading ? 'Procesando...' : 'Iniciar Sesión',
              onPressed: _isLoading ? null : _simulateLoading,
              isLoading: _isLoading,
              icon: _isLoading ? null : Icons.login,
            ),
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: FigmaButton(
              text: 'Mostrar Diálogo',
              onPressed: _showDialog,
              isOutlined: true,
              icon: Icons.chat_bubble_outline,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FigmaText(
            'Estados y Feedback',
            style: AppTextStyles.title.copyWith(
              fontWeight: FontWeight.bold,
            ),
          )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideX(begin: -0.2, duration: 400.ms),

          const SizedBox(height: 24),

          // Loading States
          FigmaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estados de Carga',
                  style: AppTextStyles.title.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                const FigmaLoader(),
                const SizedBox(height: 16),
                const FigmaLoader(
                  text: 'Cargando datos...',
                  size: 32,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Empty State
          FigmaCard(
            child: FigmaEmptyState(
              icon: Icons.inbox,
              title: 'No hay elementos',
              subtitle: 'Cuando agregues elementos, aparecerán aquí',
              actionLabel: 'Agregar elemento',
              onAction: () => _showToast(FigmaNotificationType.info),
            ),
          ),

          const SizedBox(height: 20),

          // Error State
          FigmaCard(
            child: FigmaErrorWidget(
              title: 'Error de conexión',
              subtitle: 'No se pudo conectar al servidor',
              onRetry: () => _showToast(FigmaNotificationType.success),
            ),
          ),

          const SizedBox(height: 24),

          FigmaText(
            'Toast Messages',
            style: AppTextStyles.title.copyWith(
              fontWeight: FontWeight.bold,
            ),
          )
              .animate()
              .fadeIn(delay: 200.ms, duration: 400.ms)
              .slideX(begin: -0.2, delay: 200.ms, duration: 400.ms),

          const SizedBox(height: 16),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FigmaButton(
                text: 'Éxito',
                onPressed: () => _showToast(FigmaNotificationType.success),
                backgroundColor: Colors.green,
                width: 100,
              ),
              FigmaButton(
                text: 'Error',
                onPressed: () => _showToast(FigmaNotificationType.error),
                backgroundColor: Colors.red,
                width: 100,
              ),
              FigmaButton(
                text: 'Alerta',
                onPressed: () => _showToast(FigmaNotificationType.warning),
                backgroundColor: Colors.orange,
                width: 100,
              ),
              FigmaButton(
                text: 'Info',
                onPressed: () => _showToast(FigmaNotificationType.info),
                backgroundColor: AppColors.primary,
                width: 100,
              ),
            ],
          ),
        ],
      ),
    );
  }
}