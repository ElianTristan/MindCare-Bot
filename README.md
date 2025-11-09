# MindCare Bot — Mental Health Companion

> 🧠 **Una aplicación minimalista de salud mental con seguimiento de estado de ánimo, chat inteligente y persistencia de sesión.**

## ✨ Características

- 🎨 **Diseño Minimalista**: Interfaz limpia con paleta de colores cuidadosamente seleccionada
- 🔐 **Autenticación Completa**: Login con email/contraseña y Google Sign-In
- 💾 **Sesión Persistente**: Los usuarios permanecen autenticados entre sesiones
- 😊 **Seguimiento de Ánimo**: Monitoreo diario del estado emocional
- 💬 **Chat Inteligente**: Conversaciones con respuestas automáticas
- 📱 **Cross-Platform**: iOS, Android y Web
- 🔥 **Firebase Backend**: Auth, Firestore y Cloud Storage

## 🚀 Inicio Rápido

### Requisitos Previos

- Flutter SDK >= 3.5.3
- Firebase project configurado (Android/iOS/Web)
- Dart SDK >= 3.5.3

### 1️⃣ Instalar Dependencias

```bash
flutter pub get
```

### 2️⃣ Configurar Firebase

**Opción A: FlutterFire CLI (Recomendado)**

```bash
# Instalar CLI
dart pub global activate flutterfire_cli

# Configurar proyecto
flutterfire configure
```

Esto generará automáticamente `lib/firebase_options.dart`.

**Opción B: Manual**

Exporta la configuración desde Firebase Console y crea `lib/firebase_options.dart` manualmente.

### 3️⃣ Configurar Google Sign-In (Web)

Edita `web/index.html` y agrega tu OAuth client ID:

```html
<meta name="google-signin-client_id" 
      content="TU-CLIENT-ID.apps.googleusercontent.com">
```

**Importante**: Configura los orígenes autorizados en Google Cloud Console:
- `http://localhost:8080`
- `http://127.0.0.1:8080`
- Tu dominio de producción

### 4️⃣ Ejecutar la App

```bash
# Modo desarrollo
flutter run

# Web en Chrome
flutter run -d chrome

# Build de producción (web)
flutter build web --release
python3 -m http.server 8080 -d build/web
```

## 📁 Estructura del Proyecto

```
lib/
├── core/
│   ├── services/        # Auth, Firestore, Google Sign-In
│   └── theme/          # Colores, tipografía, tema Material
├── features/
│   ├── auth/           # Login, registro, recuperación
│   ├── onboarding/     # Flujo de bienvenida
│   ├── home/           # Pantalla principal
│   ├── chat/           # Mensajería
│   ├── profile/        # Perfil y configuración
│   └── splash/         # Pantalla inicial
└── navigation/         # Rutas y bottom nav bar
```

## 🎨 Sistema de Diseño

Ver [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) para detalles completos.

### Colores Principales

- **Primary**: `#5B7C99` (Azul-gris suave)
- **Secondary**: `#7BA8A0` (Teal apagado)
- **Background**: `#FAFAFA` (Gris muy claro)
- **Surface**: `#FFFFFF` (Blanco)

### Tipografía

- **Font Family**: Inter (Google Fonts)
- **Display**: 32px, Weight 300
- **Headline**: 24px, Weight 400
- **Body**: 15px, Weight 400

## 🔐 Persistencia de Sesión

Ver [SESSION_PERSISTENCE.md](SESSION_PERSISTENCE.md) para documentación técnica completa.

### ¿Cómo Funciona?

1. **Primera vez**: Usuario se registra/inicia sesión → Firebase guarda token
2. **Siguientes veces**: App verifica token automáticamente → Entra directo al Home
3. **Cerrar sesión**: Usuario presiona "Sign out" en perfil → Token se elimina

### Testing

```bash
# 1. Registrarse o iniciar sesión
# 2. Cerrar la app completamente
# 3. Volver a abrir → Debe entrar automáticamente al Home
# 4. Ir a Profile → Sign out
# 5. Cerrar y abrir → Debe pedir login
```

## 🔧 Configuración Adicional

### Android (Google Sign-In)

Configura SHA-1 y SHA-256 en Firebase Console:

```bash
# Obtener SHA-1
cd android
./gradlew signingReport
```

### iOS (Google Sign-In)

Asegúrate de que `ios/Runner/Info.plist` incluya el URL scheme de Google.

### Firestore Rules

Para desarrollo inicial, puedes usar reglas abiertas (**SOLO PARA PRUEBAS**):

```json
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

**Reglas seguras para producción** (usuarios autenticados):

```json
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /chats/{userId}/messages/{messageId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## 🐛 Troubleshooting

### "Missing or insufficient permissions" en Firestore

- Verifica que las reglas permitan acceso a usuarios autenticados
- Revisa que `request.auth != null` en tus reglas
- Asegúrate de que los IDs coincidan con la estructura de la colección

### "Popup blocked" en Google Sign-In (Web)

- Verifica que el `client_id` esté configurado en `web/index.html`
- Agrega orígenes autorizados en Google Cloud Console
- Permite popups en tu navegador para localhost

### Session no persiste

- Verifica que Firebase Auth esté inicializado correctamente
- Revisa que `splash_screen.dart` verifique `FirebaseAuth.instance.currentUser`
- Asegúrate de no llamar `signOut()` accidentalmente

## 📚 Recursos

- [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) - Sistema completo de diseño minimalista
- [SESSION_PERSISTENCE.md](SESSION_PERSISTENCE.md) - Documentación de persistencia de sesión
- [GOOGLE_SIGNIN_SETUP.md](GOOGLE_SIGNIN_SETUP.md) - Configuración completa de Google Sign-In
- [GOOGLE_BUTTON_DESIGN.md](GOOGLE_BUTTON_DESIGN.md) - Diseño del botón de Google
- [Firebase Documentation](https://firebase.google.com/docs)
- [Flutter Documentation](https://docs.flutter.dev/)

## 🤝 Contribuir

1. Fork el proyecto
2. Crea tu feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push al branch (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📝 Licencia

Este proyecto es de uso educativo.

---

**Desarrollado con** ❤️ **usando Flutter & Firebase**
