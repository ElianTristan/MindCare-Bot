# Pastillero Digital - Guía Completa de Implementación

## 📋 Resumen del Sistema

El **Pastillero Digital** es un sistema completo de gestión de medicamentos integrado en la aplicación de salud mental MindCareBot. Proporciona recordatorios automáticos, seguimiento de adherencia, análisis estadísticos y correlación con el estado de ánimo del usuario.

## 🏗️ Arquitectura del Sistema

### Modelos de Datos

#### 1. Medication (`/lib/features/medication/medication_model.dart`)
- **Propósito**: Modelo principal para representar un medicamento
- **Campos principales**:
  - `name`: Nombre del medicamento
  - `dosage`: Dosis (ej: "500mg", "2 tabletas")
  - `times`: Lista de horarios de toma
  - `frequency`: Frecuencia (diaria, semanal, mensual)
  - `isActive`: Estado activo/inactivo
  - `startDate`, `endDate`: Período de tratamiento

#### 2. MedicationTime 
- **Propósito**: Representa un horario específico de toma
- **Campos**:
  - `timeOfDay`: Enum (morning, afternoon, evening)
  - `specificTime`: Hora exacta (TimeOfDay)

#### 3. MedicationTake
- **Propósito**: Registro de una toma específica
- **Campos**:
  - `medicationId`: ID del medicamento
  - `scheduledTime`: Hora programada
  - `isTaken`: Si fue tomado o no
  - `takenTime`: Hora real de toma

### Servicios Backend

#### FirestoreService (Extensión)
**Archivo**: `/lib/core/services/firestore_service.dart`

**Métodos agregados**:
```dart
// CRUD de medicamentos
Future<void> saveMedication(String uid, Medication medication)
Future<List<Medication>> getMedications(String uid)
Future<void> updateMedication(String uid, Medication medication)
Future<void> deleteMedication(String uid, String medicationId)

// Gestión de tomas
Future<void> saveMedicationTake(String uid, MedicationTake take)
Future<List<MedicationTake>> getMedicationTakes(String uid, {DateTime? date})
Future<void> updateMedicationTake(String uid, MedicationTake take)
```

#### MedicationNotificationService
**Archivo**: `/lib/features/medication/services/medication_notification_service.dart`

**Características**:
- Programación automática de recordatorios
- Manejo inteligente de frecuencias
- Cancelación selectiva de notificaciones
- Integración con el sistema de notificaciones existente

## 🖥️ Pantallas del Usuario

### 1. ToolsScreen (`/lib/features/tools/tools_screen.dart`)
- **Propósito**: Punto de acceso principal al pastillero digital
- **Ubicación**: Pestaña "Explorar" en la navegación principal
- **Funciones**: Grid de acceso rápido a todas las funcionalidades

### 2. DailyPillboxScreen (`/lib/features/medication/screens/daily_pillbox_screen.dart`)
- **Propósito**: Vista diaria del pastillero
- **Características**:
  - Organización por horarios (🌅 mañana, ☀️ tarde, 🌙 noche)
  - Marcado de tomas completadas
  - Colores temáticos por período
  - Actualización en tiempo real

### 3. MedicationListScreen (`/lib/features/medication/screens/medication_list_screen.dart`)
- **Propósito**: Gestión completa de la lista de medicamentos
- **Funciones**:
  - Vista de todos los medicamentos
  - Edición rápida
  - Activar/desactivar medicamentos
  - Eliminación con confirmación

### 4. AddMedicationScreen (`/lib/features/medication/screens/add_medication_screen.dart`)
- **Propósito**: Formulario para agregar/editar medicamentos
- **Validaciones**:
  - Campos obligatorios
  - Formato de dosis
  - Selección de horarios
  - Fechas de tratamiento

### 5. MedicationStatsScreen (`/lib/features/medication/screens/medication_stats_screen.dart`)
- **Propósito**: Análisis visual de adherencia
- **Visualizaciones**:
  - Porcentaje general de adherencia
  - Progreso diario (calendar view)
  - Desglose por medicamento
  - Estadísticas por horario
  - Insights personalizados

### 6. MoodMedicationCorrelationScreen (`/lib/features/correlation/mood_medication_correlation_screen.dart`)
- **Propósito**: Análisis de correlación entre medicamentos y estado de ánimo
- **Análisis**:
  - Coeficiente de correlación de Pearson
  - Visualización de patrones diarios
  - Recomendaciones personalizadas
  - Días significativos

## 📊 Análisis y Estadísticas

### AdherenceStats (`/lib/features/medication/models/adherence_stats.dart`)
**Métricas calculadas**:
- Porcentaje de adherencia general
- Adherencia por medicamento
- Adherencia por día
- Adherencia por horario
- Tendencias temporales

### MoodMedicationCorrelation (`/lib/features/correlation/mood_medication_correlation.dart`)
**Análisis disponibles**:
- Correlación positiva/negativa/neutral
- Fuerza de la correlación (débil/moderada/fuerte)
- Días con patrones significativos
- Insights automatizados
- Recomendaciones accionables

## 🔗 Integración con la App Principal

### Navegación
- **Acceso principal**: Pestaña "Explorar" → Grid de herramientas
- **Acceso rápido**: Dashboard principal → Widget de pastillero
- **Rutas configuradas**: Todas las pantallas tienen rutas nombradas

### Notificaciones
- Integración con `NotificationService` existente
- IDs únicos para evitar conflictos (rango 2000-2999)
- Programación inteligente basada en frecuencias
- Actualización automática tras tomas

### Estado de Ánimo
- Correlación automática con registros de mood existentes
- Análisis estadístico de relaciones
- Recomendaciones basadas en patrones identificados

## ⚙️ Configuración Técnica

### Dependencias Requeridas
```yaml
dependencies:
  flutter_local_notifications: ^17.2.1
  timezone: ^0.9.3
  cloud_firestore: ^5.1.0
  firebase_auth: ^5.3.0
```

### Permisos
- **Android**: Notificaciones en `android/app/src/main/AndroidManifest.xml`
- **iOS**: Notificaciones en `ios/Runner/Info.plist`

### Base de Datos (Firestore)
Estructura de colecciones:
```
users/{userId}/
  ├── medications/         # Medicamentos del usuario
  ├── medication_takes/    # Registros de tomas
  └── moods/              # Estados de ánimo (existente)
```

## 🚀 Instrucciones de Uso

### Para Desarrolladores

1. **Inicialización**:
   ```dart
   await MedicationNotificationService.initialize();
   ```

2. **Programar notificaciones**:
   ```dart
   await MedicationNotificationService.scheduleAllMedicationNotifications(userId);
   ```

3. **Procesar toma de medicamento**:
   ```dart
   await MedicationNotificationService.updateNotificationAfterTaken(
     medication, time, userId
   );
   ```

### Para Usuarios Finales

1. **Agregar medicamento**:
   - Ir a "Explorar" → "Agregar Medicamento"
   - Completar formulario (nombre, dosis, horarios)
   - Los recordatorios se programan automáticamente

2. **Registrar toma diaria**:
   - Usar "Pastillero de Hoy" desde la pantalla principal
   - Marcar medicamentos tomados por horario
   - El sistema actualiza estadísticas automáticamente

3. **Ver progreso**:
   - "Estadísticas" para adherencia general
   - "Correlación Ánimo" para análisis avanzado

## 🎨 Diseño Visual

### Paleta de Colores
- **Mañana**: Naranja/Amarillo (🌅)
- **Tarde**: Azul (☀️)  
- **Noche**: Púrpura (🌙)
- **Adherencia**: Verde (alta), Naranja (media), Rojo (baja)

### Iconografía
- 💊 Pastillero/Medicamentos
- 📅 Vista diaria
- 📋 Lista/Gestión
- ➕ Agregar
- 📊 Estadísticas
- 🔗 Correlación

## 🔧 Resolución de Problemas

### Notificaciones no funcionan
1. Verificar permisos de notificación
2. Comprobar que el servicio esté inicializado
3. Revisar que los horarios sean válidos

### Datos no se sincronizan
1. Verificar conexión a Firebase
2. Comprobar autenticación del usuario
3. Revisar reglas de Firestore

### Estadísticas incorrectas
1. Verificar que las tomas estén registradas
2. Comprobar rangos de fechas
3. Asegurar datos suficientes para análisis

## 📈 Futuras Mejoras

### Características Planeadas
- Notificaciones push remotas
- Sincronización con smartwatch
- Recordatorios por geolocalización
- Exportación de reportes PDF
- Integración con sistemas médicos

### Optimizaciones Técnicas
- Cache local para mejor performance
- Sincronización offline
- Compresión de datos históricos
- Machine learning para predicciones

## 📞 Soporte

Para problemas técnicos o mejoras, contactar al equipo de desarrollo con:
- Logs específicos del error
- Pasos para reproducir el problema  
- Información del dispositivo y versión de la app

---

**Versión del documento**: 1.0  
**Fecha**: Diciembre 2024  
**Autor**: GitHub Copilot AI Assistant