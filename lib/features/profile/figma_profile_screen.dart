import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/animations/figma_widgets.dart';
import '../../core/animations/figma_transitions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class FigmaProfileScreen extends StatefulWidget {
  const FigmaProfileScreen({super.key});

  @override
  State<FigmaProfileScreen> createState() => _FigmaProfileScreenState();
}

class _FigmaProfileScreenState extends State<FigmaProfileScreen> with TickerProviderStateMixin {
  late AnimationController _profileController;

  @override
  void initState() {
    super.initState();
    _profileController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _profileController.forward();
  }

  @override
  void dispose() {
    _profileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      body: FigmaAnimatedPage(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header con avatar grande
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 60, 24, 40),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primary.withOpacity(0.1),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    // Avatar principal con animación
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Círculos de fondo animados
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary.withOpacity(0.1),
                          ),
                        )
                            .animate(delay: 300.ms)
                            .scale(
                              begin: const Offset(0.5, 0.5),
                              duration: 800.ms,
                              curve: Curves.easeInOutCubicEmphasized,
                            ),
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [AppColors.primary, AppColors.secondary],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.4),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 48,
                          ),
                        )
                            .animate(delay: 500.ms)
                            .fadeIn(duration: 800.ms)
                            .scale(
                              begin: const Offset(0.3, 0.3),
                              duration: 800.ms,
                              curve: Curves.easeInOutCubicEmphasized,
                            ),
                        // Indicador de edición
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.edit,
                              color: AppColors.primary,
                              size: 18,
                            ),
                          )
                              .animate(delay: 1000.ms)
                              .fadeIn(duration: 400.ms)
                              .scale(
                                begin: const Offset(0.5, 0.5),
                                duration: 400.ms,
                                curve: Curves.easeInOutCubicEmphasized,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    FigmaText(
                      text: user?.displayName ?? 'Usuario',
                      style: AppTextStyles.profileName.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      delay: 700.ms,
                    ),
                    const SizedBox(height: 8),
                    FigmaText(
                      text: user?.email ?? 'usuario@ejemplo.com',
                      style: AppTextStyles.profileDetail.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      delay: 800.ms,
                    ),
                  ],
                ),
              ),
            ),

            // Estadísticas con animaciones
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Días activos',
                        '24',
                        Icons.calendar_today,
                        Colors.blue,
                        0,
                        900.ms,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildStatCard(
                        'Evaluaciones',
                        '8',
                        Icons.psychology,
                        Colors.green,
                        1,
                        1000.ms,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildStatCard(
                        'Adherencia',
                        '92%',
                        Icons.trending_up,
                        Colors.orange,
                        2,
                        1100.ms,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),

            // Opciones del perfil
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildProfileOption(
                    'Información personal',
                    'Edita tu perfil y preferencias',
                    Icons.person_outline,
                    Colors.blue,
                    0,
                    1200.ms,
                    onTap: () {},
                  ),
                  _buildProfileOption(
                    'Notificaciones',
                    'Configura tus recordatorios',
                    Icons.notifications,
                    Colors.orange,
                    1,
                    1300.ms,
                    onTap: () => Navigator.pushNamed(context, '/settings/notifications'),
                  ),
                  _buildProfileOption(
                    'Privacidad y seguridad',
                    'Gestiona tu información',
                    Icons.security_outlined,
                    Colors.purple,
                    2,
                    1400.ms,
                    onTap: () {},
                  ),
                  _buildProfileOption(
                    'Exportar datos',
                    'Descarga tu información',
                    Icons.download_outlined,
                    Colors.green,
                    3,
                    1500.ms,
                    onTap: () {},
                  ),
                  _buildProfileOption(
                    'Ayuda y soporte',
                    'Obtén ayuda o reporta problemas',
                    Icons.help_outline,
                    Colors.teal,
                    4,
                    1600.ms,
                    onTap: () {},
                  ),
                  _buildProfileOption(
                    'Acerca de',
                    'Información de la aplicación',
                    Icons.info_outline,
                    Colors.grey,
                    5,
                    1700.ms,
                    onTap: () {},
                  ),

                  const SizedBox(height: 32),

                  // Botón de cerrar sesión
                  FigmaCard(
                    index: 6,
                    delay: 1800.ms,
                    backgroundColor: Colors.red.shade50,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _showSignOutDialog(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.logout,
                                color: Colors.red,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                            child: Text(
                              'Cerrar sesión',
                              style: AppTextStyles.title.copyWith(
                                color: Colors.red,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.red.withOpacity(0.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
    int index,
    Duration delay,
  ) {
    return AnimationConfiguration.staggeredList(
      position: index,
      duration: const Duration(milliseconds: 600),
      delay: delay,
      child: SlideAnimation(
        verticalOffset: 30.0,
        curve: Curves.easeInOutCubicEmphasized,
        child: FadeInAnimation(
          curve: Curves.easeInOutCubicEmphasized,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: color.withOpacity(0.2),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  icon,
                  color: color,
                  size: 28,
                ),
                const SizedBox(height: 12),
                Text(
                  value,
                  style: AppTextStyles.headline.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileOption(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    int index,
    Duration delay, {
    VoidCallback? onTap,
  }) {
    return AnimationConfiguration.staggeredList(
      position: index,
      duration: const Duration(milliseconds: 600),
      delay: delay,
      child: SlideAnimation(
        horizontalOffset: 30.0,
        curve: Curves.easeInOutCubicEmphasized,
        child: FadeInAnimation(
          curve: Curves.easeInOutCubicEmphasized,
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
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
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          icon,
                          color: color,
                          size: 20,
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
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: AppColors.textHint,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Cerrar sesión'),
        content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Cerrar sesión'),
          ),
        ],
      )
          .animate()
          .fadeIn(duration: 300.ms)
          .scale(
            begin: const Offset(0.8, 0.8),
            duration: 300.ms,
            curve: Curves.easeInOutCubicEmphasized,
          ),
    );
  }
}