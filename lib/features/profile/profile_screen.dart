import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/services/google_sign_in_service.dart';
import '../../core/widgets/coach_avatar.dart';
import '../../core/widgets/coach_fab.dart';
import '../../core/services/profile_photo_service.dart';
import 'dart:io';
import '../../core/theme/theme_scope.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/services/firestore_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _localPhotoPath;
  final _photoService = ProfilePhotoService();
  final _fire = FirestoreService();

  @override
  void initState() {
    super.initState();
    _photoService.loadPath().then((p) {
      if (!mounted) return;
      setState(() => _localPhotoPath = p);
    });
  }

  Future<void> _pickPhoto() async {
    final file = await _photoService.pickFromGallery();
    if (file == null) return;
    await _photoService.savePath(file.path);
    if (!mounted) return;
    setState(() => _localPhotoPath = file.path);
  }

  Future<void> _signOut(BuildContext context) async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cerrar sesión', style: AppTextStyles.title),
        content: Text(
          '¿Estás seguro de que quieres cerrar sesión?',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancelar', style: AppTextStyles.button),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Cerrar sesión',
                style: AppTextStyles.button.copyWith(color: Colors.white)),
          ),
        ],
      ),
    );

    if (shouldSignOut == true && context.mounted) {
      // Sign out from Firebase and Google
      await GoogleSignInService().signOut();
      await FirebaseAuth.instance.signOut();

      if (context.mounted) {
        // Navigate to login and clear navigation stack
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final themeCtrl = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),

              // Header
              Text('Perfil', style: AppTextStyles.display),

              const SizedBox(height: 8),
              const CoachAvatar(
                message:
                    'Aquí puedes ajustar tu experiencia y gestionar tu cuenta. Estoy para ayudarte.',
                icon: Icons.tag_faces_outlined,
              ),

              const SizedBox(height: 32),

              // User info card
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderLight),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Avatar (tap to change)
                    GestureDetector(
                      onTap: _pickPhoto,
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child: _localPhotoPath != null
                                  ? Image.file(
                                      File(_localPhotoPath!),
                                      fit: BoxFit.cover,
                                      errorBuilder: (c, e, s) =>
                                          _networkOrIcon(user),
                                    )
                                  : _networkOrIcon(user),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: const Icon(Icons.camera_alt, size: 16),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // User name
                    Text(
                      user?.displayName ?? 'Usuario',
                      style: AppTextStyles.title,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 4),

                    // User email
                    Text(
                      user?.email ?? 'Sin correo',
                      style: AppTextStyles.caption,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Settings section
              Text('CONFIGURACIÓN', style: AppTextStyles.overline),

              const SizedBox(height: 12),

              // Settings options
              _SettingsTile(
                icon: Icons.notifications_outlined,
                title: 'Notificaciones',
                onTap: () =>
                    Navigator.pushNamed(context, '/settings/notifications'),
              ),

              const SizedBox(height: 8),

              _SettingsTile(
                icon: Icons.assessment_outlined,
                title: 'Evaluación PHQ-9',
                subtitle: 'Seguimiento de estado de ánimo (2 semanas)',
                onTap: () =>
                    Navigator.pushNamed(context, '/assessments/phq9/history'),
              ),

              const SizedBox(height: 8),

              _SettingsTile(
                icon: Icons.analytics_outlined,
                title: 'Evaluación GAD-7',
                subtitle: 'Seguimiento de ansiedad (2 semanas)',
                onTap: () =>
                    Navigator.pushNamed(context, '/assessments/gad7/history'),
              ),

              const SizedBox(height: 8),

              _SettingsTile(
                icon: Icons.mood_outlined,
                title: 'Estado de Ánimo Diario',
                subtitle: 'Registro y tendencias de humor',
                onTap: () => Navigator.pushNamed(context, '/mood/history'),
              ),

              const SizedBox(height: 8),

              _SettingsTile(
                icon: Icons.person_outline,
                title: 'Nombre',
                subtitle: user?.displayName ?? 'Usuario',
                onTap: () => _editName(context),
              ),

              const SizedBox(height: 8),

              _SettingsTile(
                icon: Icons.language_outlined,
                title: 'Idioma',
                subtitle: 'Español',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Funcionalidad próximamente')),
                  );
                },
              ),

              const SizedBox(height: 8),

              _SettingsTile(
                icon: Icons.dark_mode_outlined,
                title: 'Tema',
                subtitle: themeCtrl.modeLabel,
                onTap: () => _showThemePicker(context, themeCtrl),
              ),

              const SizedBox(height: 24),

              // Account section
              Text('CUENTA', style: AppTextStyles.overline),

              const SizedBox(height: 12),

              _SettingsTile(
                icon: Icons.info_outline,
                title: 'Acerca de',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('MindCare Bot v1.0.0')),
                  );
                },
              ),

              const SizedBox(height: 8),

              _SettingsTile(
                icon: Icons.logout,
                title: 'Cerrar sesión',
                textColor: AppColors.error,
                onTap: () => _signOut(context),
              ),

              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
      floatingActionButton: const CoachFab(),
    );
  }

  Future<void> _updateAuthAndFirestoreName(
      BuildContext context, String newName) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await user.updateDisplayName(newName);
    await _fire.updateOnboardingData(user.uid, {'name': newName});
    await user.reload();
    if (!mounted) return;
    setState(() {});
  }

  void _editName(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final controller = TextEditingController(text: user?.displayName ?? '');
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Editar nombre', style: AppTextStyles.title),
          content: TextField(
            controller: controller,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nombre',
              hintText: 'Ej: María',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancelar', style: AppTextStyles.button),
            ),
            ElevatedButton(
              onPressed: () async {
                final value = controller.text.trim();
                if (value.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('El nombre no puede estar vacío')),
                  );
                  return;
                }
                try {
                  await _updateAuthAndFirestoreName(context, value);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Nombre actualizado')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('No se pudo actualizar el nombre')),
                    );
                  }
                }
              },
              child: Text('Guardar',
                  style: AppTextStyles.button.copyWith(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}

Widget _networkOrIcon(User? user) {
  if (user?.photoURL != null) {
    return Image.network(
      user!.photoURL!,
      fit: BoxFit.cover,
      errorBuilder: (c, e, s) => const Icon(
        Icons.person,
        size: 40,
        color: AppColors.primary,
      ),
    );
  }
  return const Icon(
    Icons.person,
    size: 40,
    color: AppColors.primary,
  );
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? textColor;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderLight),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: textColor ?? AppColors.textPrimary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.body.copyWith(
                      color: textColor ?? AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: AppTextStyles.caption),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }
}

void _showThemePicker(BuildContext context, ThemeController themeCtrl) {
  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      final mode = themeCtrl.mode;
      Widget radio(String label, ThemeMode value, IconData icon) {
        final selected = mode == value;
        return ListTile(
          leading: Icon(icon,
              color: selected ? AppColors.primary : AppColors.textSecondary),
          title: Text(label, style: AppTextStyles.body),
          trailing: Radio<ThemeMode>(
            value: value,
            groupValue: mode,
            onChanged: (v) async {
              if (v == null) return;
              await themeCtrl.setMode(v);
              if (context.mounted) Navigator.pop(context);
            },
          ),
          onTap: () async {
            await themeCtrl.setMode(value);
            if (context.mounted) Navigator.pop(context);
          },
        );
      }

      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Text('Apariencia', style: AppTextStyles.title),
            const SizedBox(height: 8),
            radio('Claro', ThemeMode.light, Icons.light_mode_outlined),
            radio('Oscuro', ThemeMode.dark, Icons.dark_mode_outlined),
            radio('Automático (según sistema)', ThemeMode.system,
                Icons.brightness_auto_outlined),
            const SizedBox(height: 12),
          ],
        ),
      );
    },
  );
}
