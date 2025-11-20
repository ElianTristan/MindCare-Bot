# Ejemplo de uso de Lottie en MindCare-Bot

Ya tienes Lottie instalado y animaciones en `assets/lottie/`. Aquí algunos ejemplos de uso en diferentes pantallas:

## 1. Splash Screen (ya implementado)
```dart
import 'package:lottie/lottie.dart';

Lottie.asset(
  'assets/lottie/loading.json',
  width: 120,
  height: 120,
  fit: BoxFit.contain,
)
```

## 2. Empty states en otras pantallas

### Chat vacío
```dart
// En lib/features/chat/chat_screen.dart cuando no hay mensajes
Center(
  child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Lottie.asset(
        'assets/lottie/empty_chat.json',
        width: 200,
        height: 200,
      ),
      const SizedBox(height: 16),
      Text(
        'No hay conversaciones aún',
        style: AppTextStyles.bodySecondary,
      ),
    ],
  ),
)
```

### Medicamentos vacío
```dart
// En lib/features/medication/medication_screen.dart
Lottie.asset(
  'assets/lottie/empty_medication.json',
  width: 180,
  height: 180,
)
```

### Mood tracker vacío
```dart
// En lib/features/mood/mood_screen.dart
Lottie.asset(
  'assets/lottie/empty_mood.json',
  width: 180,
  height: 180,
)
```

### Búsqueda sin resultados
```dart
// En cualquier pantalla con búsqueda
Lottie.asset(
  'assets/lottie/empty_search.json',
  width: 150,
  height: 150,
)
```

## 3. Controlar la animación

### Loop infinito (por defecto)
```dart
Lottie.asset('assets/lottie/loading.json')
```

### Reproducir solo una vez
```dart
Lottie.asset(
  'assets/lottie/loading.json',
  repeat: false,
)
```

### Con controller para control manual
```dart
late final AnimationController _lottieController;

@override
void initState() {
  super.initState();
  _lottieController = AnimationController(vsync: this);
}

@override
void dispose() {
  _lottieController.dispose();
  super.dispose();
}

// En el widget
Lottie.asset(
  'assets/lottie/loading.json',
  controller: _lottieController,
  onLoaded: (composition) {
    _lottieController.duration = composition.duration;
    _lottieController.forward();
  },
)
```

## 4. Lottie desde red (opcional)
```dart
Lottie.network(
  'https://lottiefiles.com/download/public/12345',
  width: 200,
  height: 200,
)
```

## 5. Añadir más animaciones Lottie
1. Descarga animaciones gratis de:
   - https://lottiefiles.com/
   - https://lordicon.com/
2. Guarda archivos .json en `assets/lottie/`
3. Úsalos con `Lottie.asset('assets/lottie/tu_animacion.json')`

## Animaciones recomendadas para MindCare-Bot
- Meditación/respiración: animación de círculo que crece/decrece
- Éxito/check: checkmark animado al completar onboarding
- Error: animación de alerta para errores de login
- Cargando mensajes: burbuja de chat animada
- Corazón latiendo: para mood tracking positivo
