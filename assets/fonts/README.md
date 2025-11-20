# 🎨 Fuentes Personalizadas para MindCare Bot

## 📁 Esta Carpeta
Aquí van tus archivos de fuentes personalizadas (.ttf o .otf)

## 🚀 Inicio Rápido

### 1. Descarga una fuente
- **Google Fonts**: https://fonts.google.com/ (descarga el .ttf)
- **DaFont**: https://www.dafont.com/
- **Font Squirrel**: https://www.fontsquirrel.com/

### 2. Coloca los archivos aquí
```
assets/fonts/
├── MiFuente-Regular.ttf    ← Archivo que descargaste
├── MiFuente-Bold.ttf        ← Archivo que descargaste
└── README.md                ← Este archivo
```

### 3. Edita pubspec.yaml
Abre `pubspec.yaml` y descomenta/edita la sección de fuentes:

```yaml
fonts:
  - family: MiFuente
    fonts:
      - asset: assets/fonts/MiFuente-Regular.ttf
        weight: 400
      - asset: assets/fonts/MiFuente-Bold.ttf
        weight: 700
```

### 4. Ejecuta estos comandos
```bash
flutter pub get
flutter clean
flutter run
```

### 5. Úsala en tu código
```dart
Text(
  'Hola MindCare',
  style: TextStyle(
    fontFamily: 'MiFuente',
    fontSize: 24,
  ),
)
```

## 📖 Guía Completa
Ver **CUSTOM_FONTS_GUIDE.md** en la raíz del proyecto para instrucciones detalladas.

## 🌟 Fuentes Recomendadas para Salud Mental

### Para títulos (amigable, cálida):
- **Comfortaa** - Redondeada, suave
- **Quicksand** - Moderna, geométrica
- **Nunito** - Balanceada, profesional

### Para cuerpo de texto (legible):
- **Lato** - Humanista, cálida
- **Source Sans Pro** - Diseñada para UI
- **Open Sans** - Universal, accesible

### Para elementos médicos/técnicos:
- **IBM Plex Sans** - Corporativa
- **Roboto** - Familiar (Android)
- **JetBrains Mono** - Monospace (horarios)

## ⚠️ Recuerda
- Los nombres de archivo distinguen mayúsculas/minúsculas
- Necesitas al menos Regular (weight: 400)
- Después de agregar fuentes, haz hot restart (R mayúscula), no hot reload

## ✅ Verificar que funciona
Si ves tu fuente aplicada en la app, ¡funcionó! 🎉
Si no, revisa:
1. ¿Está el archivo .ttf en esta carpeta?
2. ¿Editaste pubspec.yaml correctamente?
3. ¿Ejecutaste `flutter pub get`?
4. ¿Hiciste hot restart (R mayúscula)?