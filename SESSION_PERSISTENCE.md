# Persistencia de Sesión - MindCare Bot

## 🔐 Cómo Funciona

La app ahora mantiene la sesión del usuario automáticamente. Cuando un usuario inicia sesión o se registra, **no necesitará volver a ingresar sus credenciales** en futuras aperturas de la app.

## 🚀 Flujo de Autenticación

### Primera vez (Usuario nuevo)
1. Usuario abre la app → **Splash Screen**
2. No hay sesión → Redirige a **Login**
3. Usuario se registra o inicia sesión
4. Firebase Auth guarda la sesión automáticamente
5. Usuario completa onboarding
6. Va a **Home**

### Aperturas posteriores (Sesión guardada)
1. Usuario abre la app → **Splash Screen**
2. ✅ Detecta sesión activa (`FirebaseAuth.instance.currentUser`)
3. Verifica estado del onboarding en Firestore
4. Si onboarding completado → **Home** (directo)
5. Si onboarding pendiente → **Onboarding** (continúa donde quedó)

### Cerrar sesión
1. Usuario va a **Perfil**
2. Toca "Cerrar sesión"
3. Confirmación con diálogo
4. Se cierra sesión en Firebase Auth y Google
5. Regresa a **Login**
6. Próxima apertura pedirá credenciales nuevamente

## 📱 Implementación Técnica

### Splash Screen (`splash_screen.dart`)
```dart
Future<void> _decideNext() async {
  // Firebase Auth mantiene la sesión automáticamente
  final user = FirebaseAuth.instance.currentUser;
  
  if (user == null) {
    // No hay sesión → Login
    Navigator.pushReplacementNamed(context, '/login');
  } else {
    // Hay sesión → Verificar onboarding
    final doc = await FirestoreService().getUserDocument(user.uid);
    final onboarding = doc.data()?['onboardingCompleted'] ?? false;
    
    if (onboarding) {
      Navigator.pushReplacementNamed(context, '/app');  // ← Directo a Home
    } else {
      Navigator.pushReplacementNamed(context, '/onboarding/welcome');
    }
  }
}
```

### Pantalla de Perfil (`profile_screen.dart`)
- Muestra información del usuario (nombre, email, foto)
- Botón de "Cerrar sesión" que:
  - Muestra diálogo de confirmación
  - Cierra sesión en Firebase y Google
  - Limpia el stack de navegación
  - Regresa al login

### Bottom Navigation Bar
- Ahora incluye 4 pestañas: Inicio, Chat, Explorar, Perfil
- Diseño minimalista con iconos outline/filled
- Colores adaptados al tema

## 🔒 Seguridad

- Firebase Auth maneja tokens de sesión automáticamente
- Los tokens se refrescan de forma segura en segundo plano
- La sesión persiste en el almacenamiento local del dispositivo
- Al cerrar sesión, se limpian todos los datos de autenticación

## ✅ Beneficios para el Usuario

1. **Comodidad**: No necesita recordar/ingresar contraseña cada vez
2. **Rapidez**: Acceso instantáneo a la app
3. **Seguridad**: Puede cerrar sesión cuando desee
4. **Experiencia fluida**: Continuidad entre sesiones

## 🧪 Cómo Probar

### Probar persistencia de sesión
1. Registra un usuario nuevo o inicia sesión
2. Completa el onboarding
3. **Cierra completamente la app** (no solo minimizar)
4. **Abre la app nuevamente**
5. ✅ Debería ir directo al Home sin pedir login

### Probar cierre de sesión
1. Ve a la pestaña "Perfil" (última en el bottom nav)
2. Toca "Cerrar sesión"
3. Confirma en el diálogo
4. ✅ Debería regresar al Login
5. Cierra y abre la app
6. ✅ Debería pedir login nuevamente

## 📝 Notas Técnicas

- Firebase Auth usa `SharedPreferences` (Android/iOS) o `localStorage` (Web) para persistir la sesión
- La sesión expira automáticamente después de cierto tiempo de inactividad (configurable en Firebase Console)
- En web, la sesión persiste por dominio (cookies/localStorage)
- En mobile, la sesión persiste por app (almacenamiento local seguro)

## 🔄 Flujo Visual

```
┌─────────────┐
│   Splash    │
└──────┬──────┘
       │
       ├─ No hay sesión ──────────┐
       │                          ▼
       │                    ┌──────────┐
       │                    │  Login   │
       │                    └────┬─────┘
       │                         │
       │                         ▼
       │                    ┌──────────┐
       │                    │ Register │
       │                    └────┬─────┘
       │                         │
       ├─ Hay sesión ─────┐      │
       │                  │      │
       ▼                  ▼      ▼
┌─────────────┐      ┌──────────────┐
│ Onboarding  │◄─────│ Firestore    │
│ (pendiente) │      │ Check        │
└──────┬──────┘      └──────┬───────┘
       │                    │
       │                    │ onboarding
       │                    │ completado
       ▼                    ▼
     ┌─────────────────────────┐
     │        Home            │
     │  ┌─────────────────┐   │
     │  │ Bottom Nav Bar  │   │
     │  │ Inicio│Chat│... │   │
     │  └─────────────────┘   │
     └─────────────────────────┘
              │
              ▼ (Perfil → Cerrar sesión)
         ┌──────────┐
         │  Login   │
         └──────────┘
```

---

**Última actualización**: 16 de octubre de 2025
