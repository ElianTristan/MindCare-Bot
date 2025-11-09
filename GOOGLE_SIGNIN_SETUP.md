# 🔐 Configuración de Google Sign-In

## ✅ Estado Actual

El botón de Google Sign-In ya está implementado con:
- ✅ Logo oficial de Google (pintado con CustomPainter)
- ✅ Colores oficiales de Google (#4285F4, #34A853, #FBBC05, #EA4335)
- ✅ Diseño según [Google Branding Guidelines](https://developers.google.com/identity/branding-guidelines)
- ✅ Soporte para Web (popup) y Mobile (native)

## 🚀 Configuración Necesaria

### 1️⃣ Web - OAuth Client ID

**Archivo:** `web/index.html`

```html
<head>
  <!-- ... otros tags ... -->
  
  <!-- Google Sign-In Client ID -->
  <meta name="google-signin-client_id" 
        content="749631836973-o68ns3vh3rtnk8nc4bgppsb76k8go7n9.apps.googleusercontent.com">
</head>
```

**Importante:** Reemplaza con tu propio Client ID si es diferente.

### 2️⃣ Google Cloud Console - Orígenes Autorizados

Ve a [Google Cloud Console](https://console.cloud.google.com/) → APIs & Services → Credentials

**Orígenes JavaScript autorizados:**
```
http://localhost:8080
http://127.0.0.1:8080
https://tu-dominio.com
```

**URIs de redireccionamiento autorizados:**
```
http://localhost:8080/__/auth/handler
http://127.0.0.1:8080/__/auth/handler
https://tu-dominio.com/__/auth/handler
```

### 3️⃣ Android - SHA-1 Certificate

```bash
cd android
./gradlew signingReport
```

Copia el **SHA-1** y **SHA-256** y agrégalos en:
- Firebase Console → Project Settings → Your apps → Android app

### 4️⃣ iOS - URL Scheme

El archivo `ios/Runner/Info.plist` debe incluir:

```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleTypeRole</key>
    <string>Editor</string>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>com.googleusercontent.apps.YOUR-REVERSED-CLIENT-ID</string>
    </array>
  </dict>
</array>
```

## 🎨 Componente del Botón

**Archivo:** `lib/features/auth/widgets/google_sign_in_button.dart`

El botón sigue las guías oficiales de Google:

### Características:
- ✅ Logo "G" multicolor pintado con Canvas
- ✅ Fondo blanco (#FFFFFF)
- ✅ Borde gris (#DADCE0)
- ✅ Texto gris oscuro (#3C4043)
- ✅ Estados hover/pressed con colores oficiales
- ✅ Altura de 50px
- ✅ Border radius de 8px
- ✅ Estado de carga (loading)

### Uso:

```dart
import 'widgets/google_sign_in_button.dart';

GoogleSignInButton(
  onPressed: _loginGoogle,
  isLoading: _loading,
)
```

## 🔍 Troubleshooting

### Error: "Popup blocked"

**Solución:** 
1. Verifica que el `client_id` esté en `web/index.html`
2. Permite popups en tu navegador para localhost
3. Revisa que los orígenes estén autorizados en Google Cloud Console

### Error: "ClientId not set"

**Solución:**
```html
<!-- Agrega esto en web/index.html -->
<meta name="google-signin-client_id" 
      content="TU-CLIENT-ID.apps.googleusercontent.com">
```

### Error: "API key not valid"

**Solución:**
1. Ve a Google Cloud Console → Credentials
2. Verifica que la API Key tenga restricciones correctas
3. Asegúrate de que Google Sign-In API esté habilitada

### Android: "Error 10" o "Developer Error"

**Solución:**
1. Obtén el SHA-1: `cd android && ./gradlew signingReport`
2. Agrégalo en Firebase Console
3. Descarga el nuevo `google-services.json`
4. Reemplaza `android/app/google-services.json`
5. Reconstruye: `flutter clean && flutter pub get`

## 📱 Testing

### Web
```bash
flutter run -d chrome
```

### Android
```bash
flutter run -d <device-id>
```

### iOS
```bash
cd ios && pod install
flutter run -d <device-id>
```

## 🎯 Resultado Esperado

Al presionar el botón "Continuar con Google":

1. **Web:** Se abre un popup de Google
2. **Mobile:** Se abre la pantalla nativa de Google
3. El usuario selecciona su cuenta
4. Se autentica y regresa a la app
5. Si es nuevo: va a onboarding
6. Si ya completó onboarding: va a Home

## 📚 Referencias

- [Google Sign-In Branding Guidelines](https://developers.google.com/identity/branding-guidelines)
- [Firebase Auth - Google Sign-In](https://firebase.google.com/docs/auth/flutter/federated-auth)
- [FlutterFire Documentation](https://firebase.flutter.dev/docs/auth/social)

---

**Última actualización:** Octubre 2025
