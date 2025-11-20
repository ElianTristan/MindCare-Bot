import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'firestore_service.dart';

import 'web_client_id_stub.dart' if (dart.library.html) 'web_client_id.dart';

class GoogleSignInService {
  final GoogleSignIn? _googleSignIn;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Feature flag to let the app hide the Google button if it causes issues.
  bool enableGoogleSignIn = true;

  GoogleSignInService() : _googleSignIn = kIsWeb ? null : GoogleSignIn() {
    // On web, check the presence of client id meta tag. If missing, keep
    // enableGoogleSignIn true but the login flow will show helpful dialog.
    if (kIsWeb) {
      try {
        enableGoogleSignIn = hasGoogleClientId();
      } catch (_) {
        enableGoogleSignIn = false;
      }
    }
  }

  /// Sign in with Google and return UserCredential
  Future<UserCredential?> signInWithGoogle() async {
    try {
      UserCredential userCred;

      if (kIsWeb) {
        // On web: use popup-only. We purposely DO NOT fallback to redirect
        // to avoid the app being navigated away unexpectedly. If popup fails
        // (blocked or misconfigured), return null and let UI handle it.
        final provider = GoogleAuthProvider();
        try {
          userCred = await _auth.signInWithPopup(provider);
        } catch (e) {
          final msg = e.toString().toLowerCase();
          if (msg.contains('clientid') || msg.contains('client_id')) {
            throw Exception(
                'Google Sign-In (web) requiere configurar el client_id en web/index.html. Añade: <meta name="google-signin-client_id" content="YOUR_CLIENT_ID">');
          }
          // Popup blocked or other error — let UI decide how to proceed.
          return null;
        }
      } else {
        final account = await _googleSignIn!.signIn();
        if (account == null) return null; // user cancelled

        final auth = await account.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: auth.accessToken,
          idToken: auth.idToken,
        );

        userCred = await _auth.signInWithCredential(credential);
      }

      // Crear documento en Firestore si es usuario nuevo
      final user = userCred.user;
      if (user != null) {
        final fire = FirestoreService();
        try {
          final doc = await fire.getUserDocument(user.uid);
          if (!doc.exists) {
            await fire.createUserDocument(user.uid, {
              'email': user.email,
              'onboardingCompleted': false,
              'createdAt': DateTime.now().toIso8601String(),
            });
          }
        } catch (_) {
          // Firestore permission/read error: ignore here, UI should handle and continue
        }
      }
      return userCred;
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('ClientId') ||
          msg.contains('clientId') ||
          msg.contains('client_id')) {
        throw Exception(
            'Google Sign-In (web) requiere configurar el client_id en web/index.html. Añade: <meta name="google-signin-client_id" content="YOUR_CLIENT_ID">');
      }
      rethrow;
    }
  }

  /// Intenta detectar si hay un problema con client_id en web sin abrir el popup.
  /// Retorna true si parece faltar client id (o si la inicialización web falló).
  Future<bool> isWebClientIdMissing() async {
    if (!kIsWeb) return false;
    try {
      final provider = GoogleAuthProvider();
      // Intentamos iniciar y cerrar inmediatamente; si falla por clientId lo capturamos.
      await _auth.signInWithPopup(provider);
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('ClientId') ||
          msg.contains('clientId') ||
          msg.contains('client_id')) {
        return true;
      }
    }
    return false;
  }

  Future<void> signOut() async {
    if (!kIsWeb) await _googleSignIn?.signOut();
    await _auth.signOut();
  }
}
