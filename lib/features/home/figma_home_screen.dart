import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/animations/figma_widgets.dart';
import '../../core/animations/figma_transitions.dart';
import '../../core/animations/figma_carousel.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/widgets/coach_fab.dart';

class FigmaHomeScreen extends StatefulWidget {
  const FigmaHomeScreen({super.key});

  @override
  State<FigmaHomeScreen> createState() => _FigmaHomeScreenState();
}

class _FigmaHomeScreenState extends State<FigmaHomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late AnimationController _cardController;
  late Animation<double> _headerAnimation;
  late Animation<Offset> _headerSlideAnimation;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _cardController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _headerAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeInOutCubicEmphasized,
    ));

    _headerSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeInOutCubicEmphasized,
    ));

    // Iniciar animaciones
    _headerController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      _cardController.forward();
    });
  }

  @override
  void dispose() {
    _headerController.dispose();
    _cardController.dispose();
    super.dispose();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Buenos días';
    if (hour < 18) return 'Buenas tardes';
    return 'Buenas noches';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName ?? 'Usuario';

    return Scaffold(
      body: FigmaAnimatedPage(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header animado tipo Figma
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 60, 24, 32),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary.withOpacity(0.1),
                      AppColors.secondary.withOpacity(0.05),
                    ],
                  ),
                ),
                child: SlideTransition(
                  position: _headerSlideAnimation,
                  child: FadeTransition(
                    opacity: _headerAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  FigmaText(
                                    text: _getGreeting(),
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                    delay: 100.ms,
                                  ),
                                  const SizedBox(height: 8),
                                  FigmaText(
                                    text: displayName,
                                    style: AppTextStyles.homeGreeting.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                    delay: 200.ms,
                                  ),
                                ],
                              ),
                            ),
                            // Avatar con animación
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.secondary
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.3),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.person,
                                color: Colors.white,
                                size: 28,
                              ),
                            )
                                .animate(delay: 300.ms)
                                .fadeIn(duration: 600.ms)
                                .scale(
                                  begin: const Offset(0.5, 0.5),
                                  duration: 600.ms,
                                  curve: Curves.easeInOutCubicEmphasized,
                                ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Cards con animaciones escalonadas
            SliverPadding(
              padding: const EdgeInsets.all(24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Quick Actions Card
                  FigmaCard(
                    index: 0,
                    delay: 400.ms,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.dashboard_outlined,
                                color: AppColors.primary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            FigmaText(
                              text: 'Acciones rápidas',
                              style: AppTextStyles.title.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              delay: 500.ms,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Carousel de acciones rápidas (horizontal)
                        FigmaCarousel(
                          axis: Axis.horizontal,
                          viewportFraction: 0.7,
                          children: [
                            // Reutilizamos el builder de botones para mantener el estilo
                            _buildQuickActionButton(
                              context,
                              icon: Icons.mood,
                              label: 'Estado de ánimo',
                              color: AppColors.secondary,
                              onTap: () =>
                                  Navigator.pushNamed(context, '/mood/entry'),
                              delay: 600.ms,
                            ),
                            _buildQuickActionButton(
                              context,
                              icon: Icons.medication,
                              label: 'Medicamentos',
                              color: Colors.blue,
                              onTap: () => Navigator.pushNamed(
                                  context, '/medication/daily'),
                              delay: 700.ms,
                            ),
                            _buildQuickActionButton(
                              context,
                              icon: Icons.psychology,
                              label: 'Evaluación',
                              color: Colors.purple,
                              onTap: () => Navigator.pushNamed(
                                  context, '/assessments/phq9'),
                              delay: 800.ms,
                            ),
                            _buildQuickActionButton(
                              context,
                              icon: Icons.insights,
                              label: 'Estadísticas',
                              color: Colors.green,
                              onTap: () => Navigator.pushNamed(
                                  context, '/medication/stats'),
                              delay: 900.ms,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Showcase rápido
                        _buildQuickActionButton(
                          context,
                          icon: Icons.auto_awesome,
                          label: 'Ver Showcase Figma',
                          color: Colors.deepPurple,
                          onTap: () =>
                              Navigator.pushNamed(context, '/showcase'),
                          delay: 1000.ms,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Daily Insights Card
                  FigmaCard(
                    index: 1,
                    delay: 600.ms,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.secondary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.auto_awesome,
                                color: AppColors.secondary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            FigmaText(
                              text: 'Insights del día',
                              style: AppTextStyles.title.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              delay: 700.ms,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        FigmaText(
                          text:
                              'Recuerda tomar un momento para respirar y reflexionar sobre tu día. Pequeños pasos hacen grandes diferencias.',
                          style: AppTextStyles.body,
                          delay: 800.ms,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Progress Card
                  FigmaCard(
                    index: 2,
                    delay: 800.ms,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.trending_up,
                                color: Colors.green,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            FigmaText(
                              text: 'Tu progreso',
                              style: AppTextStyles.title.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              delay: 900.ms,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildProgressIndicator('Adherencia medicamentos', 0.85,
                            Colors.blue, 1000.ms),
                        const SizedBox(height: 12),
                        _buildProgressIndicator('Seguimiento de ánimo', 0.72,
                            Colors.orange, 1100.ms),
                        const SizedBox(height: 12),
                        _buildProgressIndicator(
                            'Evaluaciones', 0.60, Colors.purple, 1200.ms),
                      ],
                    ),
                  ),

                  const SizedBox(height: 100), // Espacio para FAB
                ]),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: CoachFab(
        onQuickMood: () {
          Navigator.pushNamed(context, '/mood/entry');
        },
      ).animate(delay: 1500.ms).fadeIn(duration: 600.ms).scale(
            begin: const Offset(0.5, 0.5),
            duration: 600.ms,
            curve: Curves.easeInOutCubicEmphasized,
          ),
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    required Duration delay,
  }) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate(delay: delay).fadeIn(duration: 600.ms).slideY(
          begin: 0.2,
          duration: 600.ms,
          curve: Curves.easeInOutCubicEmphasized,
        );
  }

  Widget _buildProgressIndicator(
      String label, double value, Color color, Duration delay) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${(value * 100).toInt()}%',
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(4),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ).animate(delay: delay).scaleX(
                  begin: 0,
                  duration: 800.ms,
                  curve: Curves.easeInOutCubicEmphasized,
                ),
          ),
        ),
      ],
    );
  }
}
