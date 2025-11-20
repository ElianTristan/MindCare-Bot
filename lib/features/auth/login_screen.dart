import 'package:flutter/material.dart';
import '../../core/services/firebase_auth_service.dart';
import '../../core/services/google_sign_in_service.dart';
import '../../core/services/firestore_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'widgets/auth_button.dart';
import 'widgets/google_sign_in_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _auth = FirebaseAuthService();
  final _google = GoogleSignInService();
  bool _loading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _loginEmail() async {
    setState(() => _loading = true);
    try {
      final cred =
          await _auth.signInWithEmail(_emailCtrl.text.trim(), _passCtrl.text);
      final uid = cred.user?.uid;
      if (uid != null) {
        final fire = FirestoreService();
        try {
          final doc = await fire.getUserDocument(uid);
          final onboarding = doc.data()?['onboardingCompleted'] ?? false;
          if (onboarding == true) {
            if (mounted) {
              Navigator.pushNamedAndRemoveUntil(context, '/app', (r) => false);
            }
          } else {
            if (mounted) {
              Navigator.pushNamedAndRemoveUntil(
                  context, '/onboarding/welcome', (r) => false);
            }
          }
        } catch (e) {
          // Firestore read error (permissions) — fallback to onboarding with notice
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text(
                  'Advertencia: no se pudo leer datos de usuario en Firestore. Procediendo al onboarding')));
          if (mounted) {
            Navigator.pushNamedAndRemoveUntil(
                context, '/onboarding/welcome', (r) => false);
          }
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _loginGoogle() async {
    setState(() => _loading = true);
    try {
      // Try sign-in (popup-only on web). If it returns null it may indicate
      // popup was blocked or the flow failed; show a clear dialog instead of
      // letting the browser redirect away.
      final cred = await _google.signInWithGoogle();
      if (cred == null) {
        if (mounted) {
          await showDialog(
            context: context,
            builder: (c) => AlertDialog(
              title: const Text('No se pudo completar Google Sign-In'),
              content: const Text(
                  'El inicio con Google no pudo completarse. Esto puede deberse a que el popup fue bloqueado o que el client_id de web no está configurado. Prueba habilitar el inicio con Google desde ajustes o usa el ingreso por correo.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(c),
                    child: const Text('Cerrar'))
              ],
            ),
          );
        }
        return;
      }

      if (cred.user != null) {
        final uid = cred.user?.uid;
        if (uid != null) {
          final fire = FirestoreService();
          try {
            final doc = await fire.getUserDocument(uid);
            final onboarding = doc.data()?['onboardingCompleted'] ?? false;
            if (onboarding == true) {
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(
                    context, '/app', (r) => false);
              }
            } else {
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(
                    context, '/onboarding/welcome', (r) => false);
              }
            }
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text(
                    'Advertencia: no se pudo leer datos de usuario en Firestore. Procediendo al onboarding')));
            if (mounted) {
              Navigator.pushNamedAndRemoveUntil(
                  context, '/onboarding/welcome', (r) => false);
            }
          }
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo/Title section
                Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.psychology_outlined,
                        size: 32,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Bienvenido',
                      style: AppTextStyles.display,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Inicia sesión para continuar',
                      style: AppTextStyles.bodySecondary,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),
                  ],
                ),

                // Email field
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    hintText: 'tu@email.com',
                    prefixIcon: Icon(Icons.email_outlined, size: 20),
                  ),
                ),

                const SizedBox(height: 16),

                // Password field
                TextField(
                  controller: _passCtrl,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    hintText: '••••••••',
                    prefixIcon: const Icon(Icons.lock_outline, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Forgot password link
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/forgot'),
                    child: Text(
                      'Olvidé mi contraseña',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.primary),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Login button
                AuthButton(
                  label: 'Entrar',
                  // Morado muy tenue tirando a rosa, opaco
                  backgroundColor: const Color(0xFFE1BEE7),
                  foregroundColor: AppColors.textPrimary,
                  onPressed: _loginEmail,
                  isLoading: _loading,
                ),

                const SizedBox(height: 16),

                // Divider with "o"
                Row(
                  children: [
                    const Expanded(child: Divider(color: AppColors.border)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text('O', style: AppTextStyles.caption),
                    ),
                    const Expanded(child: Divider(color: AppColors.border)),
                  ],
                ),

                const SizedBox(height: 16),

                // Google sign-in button (only if enabled)
                if (_google.enableGoogleSignIn)
                  GoogleSignInButton(
                    onPressed: _loginGoogle,
                    isLoading: _loading,
                  ),

                const SizedBox(height: 32),

                // Register link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '¿No tienes cuenta? ',
                      style: AppTextStyles.bodySecondary,
                    ),
                    TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/register'),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Regístrate',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
