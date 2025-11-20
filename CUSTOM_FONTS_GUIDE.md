# 📝 Guía para Agregar Fuentes Personalizadas a MindCare Bot

## 🎯 Paso 1: Descargar las Fuentes

### Fuentes Recomendadas (Gratis):

#### **Opción A: Google Fonts (ya instaladas via paquete)**
Las fuentes de Google Fonts ya están disponibles sin necesidad de descargar archivos.

#### **Opción B: DaFont.com (Fuentes personalizadas)**
1. Ve a [DaFont.com](https://www.dafont.com/)
2. Busca fuentes gratuitas para uso personal/comercial
3. Descarga el archivo .zip

#### **Opción C: Font Squirrel**
1. Ve a [FontSquirrel.com](https://www.fontsquirrel.com/)
2. Todas las fuentes son 100% gratis para uso comercial

### 🌟 Fuentes Recomendadas para MindCare:

**Para títulos/headings:**
- **Comfortaa** - Redondeada, amigable, perfecta para bienestar mental
- **Quicksand** - Moderna, geométrica, suave
- **Josefin Sans** - Elegante, delgada, sofisticada

**Para cuerpo de texto:**
- **Lato** - Humanista, cálida pero muy legible
- **Raleway** - Elegante, profesional
- **Source Sans Pro** - Diseñada para interfaces

**Para elementos médicos/técnicos:**
- **IBM Plex Sans** - Corporativa, confiable
- **Roboto** - Android, familiar para usuarios móviles

---

## 📦 Paso 2: Preparar los Archivos de Fuente

### Tipos de archivo aceptados:
- `.ttf` (TrueType Font) - ✅ Recomendado
- `.otf` (OpenType Font) - ✅ También funciona

### Estructura recomendada:
```
assets/fonts/
├── Comfortaa-Regular.ttf
├── Comfortaa-Bold.ttf
├── Comfortaa-Light.ttf
├── Lato-Regular.ttf
├── Lato-Bold.ttf
├── Lato-Italic.ttf
└── README.md
```

### ⚠️ Importante:
- Los nombres de archivo deben coincidir exactamente (case-sensitive)
- Descarga al menos Regular y Bold de cada fuente
- Los archivos deben estar en la carpeta `assets/fonts/`

---

## 🔧 Paso 3: Configurar pubspec.yaml

Una vez que tengas tus archivos .ttf en `assets/fonts/`, edita el archivo `pubspec.yaml`:

```yaml
flutter:
  uses-material-design: true

  assets:
    - assets/logo.png
    - assets/icons/
    - assets/avatars/

  fonts:
    # Fuente 1: Comfortaa (Para títulos y elementos amigables)
    - family: Comfortaa
      fonts:
        - asset: assets/fonts/Comfortaa-Regular.ttf
          weight: 400
        - asset: assets/fonts/Comfortaa-Bold.ttf
          weight: 700
        - asset: assets/fonts/Comfortaa-Light.ttf
          weight: 300

    # Fuente 2: Lato (Para cuerpo de texto)
    - family: Lato
      fonts:
        - asset: assets/fonts/Lato-Regular.ttf
          weight: 400
        - asset: assets/fonts/Lato-Bold.ttf
          weight: 700
        - asset: assets/fonts/Lato-Italic.ttf
          weight: 400
          style: italic
        - asset: assets/fonts/Lato-Light.ttf
          weight: 300

    # Fuente 3: Tu fuente personalizada
    - family: MiFuentePersonalizada
      fonts:
        - asset: assets/fonts/MiFuentePersonalizada-Regular.ttf
          weight: 400
        - asset: assets/fonts/MiFuentePersonalizada-Bold.ttf
          weight: 700
```

### Pesos comunes:
- `100` - Thin
- `300` - Light
- `400` - Regular (normal)
- `500` - Medium
- `600` - SemiBold
- `700` - Bold
- `900` - Black

---

## 💻 Paso 4: Usar las Fuentes en el Código

### Opción 1: Directamente en un Widget
```dart
Text(
  'Hola MindCare',
  style: TextStyle(
    fontFamily: 'Comfortaa',
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: Colors.blue,
  ),
)
```

### Opción 2: En AppTextStyles.dart (Recomendado)
El archivo ya está preparado. Solo descomenta y edita:

```dart
// En lib/core/theme/app_text_styles.dart
static const customHeadline = TextStyle(
  fontFamily: 'Comfortaa',
  fontSize: 28,
  fontWeight: FontWeight.w700,
  color: AppColors.textPrimary,
);

static const customBody = TextStyle(
  fontFamily: 'Lato',
  fontSize: 16,
  fontWeight: FontWeight.w400,
  color: AppColors.textPrimary,
);
```

### Opción 3: Aplicar a toda la app
En `lib/core/theme/theme_provider.dart`:

```dart
textTheme: TextTheme(
  displayLarge: TextStyle(
    fontFamily: 'Comfortaa',
    fontSize: 32,
    fontWeight: FontWeight.w700,
  ),
  bodyLarge: TextStyle(
    fontFamily: 'Lato',
    fontSize: 16,
    fontWeight: FontWeight.w400,
  ),
)
```

---

## 🔄 Paso 5: Aplicar los Cambios

Después de agregar las fuentes y editar `pubspec.yaml`:

```bash
# 1. Detener la app si está corriendo
# 2. Ejecutar:
flutter pub get

# 3. Si ya estaba corriendo, hacer hot restart (no hot reload)
# En el terminal: presiona 'R' (mayúscula) o 'Shift + R'

# 4. Si no funciona, hacer clean:
flutter clean
flutter pub get
flutter run
```

---

## 🎨 Ejemplos de Uso por Pantalla

### Splash Screen
```dart
Text(
  'MindCare Bot',
  style: TextStyle(
    fontFamily: 'Comfortaa',
    fontSize: 36,
    fontWeight: FontWeight.bold,
  ),
)
```

### Home Screen
```dart
Text(
  '¡Hola, Alex! 👋',
  style: TextStyle(
    fontFamily: 'Comfortaa',
    fontSize: 24,
    fontWeight: FontWeight.w600,
  ),
)
```

### Chat Messages
```dart
Text(
  mensaje.text,
  style: TextStyle(
    fontFamily: 'Lato',
    fontSize: 16,
    fontWeight: FontWeight.w400,
  ),
)
```

---

## 🐛 Solución de Problemas

### Error: "Font family not found"
- ✅ Verifica que el nombre en `fontFamily` coincida EXACTAMENTE con `family` en pubspec.yaml
- ✅ Ejecuta `flutter pub get`
- ✅ Haz hot restart (no hot reload)

### La fuente no cambia
- ✅ Asegúrate de haber hecho hot restart (R mayúscula) no solo hot reload (r minúscula)
- ✅ Intenta `flutter clean` y vuelve a correr la app

### Archivos no encontrados
- ✅ Verifica que los archivos .ttf estén en `assets/fonts/`
- ✅ Los nombres de archivo son case-sensitive (distinguen mayúsculas)
- ✅ La ruta debe ser exacta: `assets/fonts/NombreFuente-Peso.ttf`

---

## 📚 Recursos Adicionales

- [Google Fonts](https://fonts.google.com/) - Miles de fuentes gratis
- [DaFont](https://www.dafont.com/) - Fuentes únicas y creativas
- [Font Squirrel](https://www.fontsquirrel.com/) - 100% gratis para comercial
- [1001 Fonts](https://www.1001fonts.com/) - Variedad de estilos
- [Flutter Typography Guide](https://docs.flutter.dev/cookbook/design/fonts)

---

## ✅ Checklist Rápido

- [ ] Descargar archivos .ttf de la fuente
- [ ] Colocar en `assets/fonts/`
- [ ] Editar `pubspec.yaml` con la configuración de la fuente
- [ ] Ejecutar `flutter pub get`
- [ ] Actualizar `app_text_styles.dart` si quieres
- [ ] Hot restart (R mayúscula)
- [ ] ¡Disfrutar de tus fuentes personalizadas! 🎉

---

**¿Necesitas ayuda?** Revisa los ejemplos en `lib/core/theme/app_text_styles.dart`
