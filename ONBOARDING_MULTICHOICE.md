# 🧭 Onboarding con Opciones Múltiples

Este documento describe el nuevo flujo de onboarding con selección de objetivos, retos y preferencias para personalizar el acompañamiento.

## 🎯 Secciones

1. ¿Qué te gustaría mejorar?
   - Reducir estrés
   - Ansiedad
   - Dormir mejor
   - Estado de ánimo
   - Hábitos saludables
   - Concentración

2. ¿Qué te está costando hoy?
   - Preocupaciones constantes
   - Falta de motivación
   - Pensamientos repetitivos
   - Dificultad para dormir
   - Estrés laboral/escolar
   - Emociones intensas

3. ¿Cómo prefieres trabajar?
   - Respiración guiada
   - Mindfulness
   - Diario/Reflexión
   - Ejercicios CBT
   - Psicoeducación
   - Rutinas breves

4. Rutina
   - Recordatorios: on/off
   - Hora de check-in: Mañana | Tarde | Noche
   - Frecuencia: Diario | 3 veces por semana | Semanal

## 💾 Estructura guardada en Firestore

```json
{
  "name": "María",
  "goals": ["Reducir estrés", "Dormir mejor"],
  "challenges": ["Preocupaciones constantes"],
  "preferences": ["Respiración guiada", "Mindfulness"],
  "notifications": true,
  "checkInTime": "Mañana",
  "cadence": "Diario",
  "onboardingCompleted": true,
  "updatedAt": "2025-10-16T12:34:56.000Z"
}
```

## 🧑‍🚀 Avatar Guía (CoachAvatar)

Componente reusable que muestra un avatar amigable y un mensaje contextual.
Ubicación: `lib/core/widgets/coach_avatar.dart`

Uso:

```dart
const CoachAvatar(
  message: 'Elige algunas opciones. Luego podrás ajustarlas.',
  icon: Icons.assistant,
)
```

## 🔎 Archivos tocados

- `lib/core/services/onboarding_service.dart` (nuevos campos)
- `lib/features/onboarding/screens/goals_screen.dart` (chips multi-selección)
- `lib/features/onboarding/screens/routine_screen.dart` (hora y frecuencia)
- `lib/features/onboarding/screens/finish_screen.dart` (persistencia extendida)
- `lib/core/widgets/coach_avatar.dart` (nuevo)
- `lib/core/widgets/selectable_chip.dart` (nuevo)

## ✅ Cómo probar

1. Inicia sesión
2. Sigue el onboarding: elige varias opciones
3. Finaliza
4. Verifica en Firestore que el documento del usuario contiene los campos anteriores
5. Reinicia la app: debe saltar el onboarding una vez completado
