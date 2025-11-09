# MindCare Bot - Sistema de Diseño Minimalista

## 🎨 Paleta de Colores

### Colores Principales
- **Primary**: `#5B7C99` - Azul-gris suave y calmante
- **Secondary**: `#7BA8A0` - Verde azulado sutil para acentos

### Fondos
- **Background**: `#FAFAFA` - Gris ultra claro para fondos
- **Surface**: `#FFFFFF` - Blanco puro para tarjetas
- **Surface Variant**: `#F5F5F5` - Gris muy claro

### Textos
- **Text Primary**: `#1A1A1A` - Carbón oscuro para legibilidad
- **Text Secondary**: `#6B6B6B` - Gris medio para texto secundario
- **Text Hint**: `#9E9E9E` - Gris claro para hints

### Bordes
- **Border**: `#E0E0E0` - Gris sutil para bordes
- **Border Light**: `#EEEEEE` - Gris muy claro para bordes suaves

### Semánticos
- **Success**: `#81C784` - Verde suave
- **Error**: `#E57373` - Rojo suave
- **Warning**: `#FFB74D` - Naranja suave

## 📝 Tipografía

**Fuente**: Inter (Google Fonts)

### Jerarquía de Texto
- **Display**: 32px, weight 300, letter-spacing -0.5 - Títulos grandes
- **Headline**: 24px, weight 400, letter-spacing -0.3 - Títulos de sección
- **Title**: 18px, weight 500 - Títulos de tarjetas/componentes
- **Body**: 15px, weight 400, letter-spacing 0.1, line-height 1.5 - Texto principal
- **Body Secondary**: 15px, weight 400, color secundario - Texto de apoyo
- **Caption**: 13px, weight 400, letter-spacing 0.2 - Etiquetas pequeñas
- **Button**: 15px, weight 500, letter-spacing 0.5 - Etiquetas de botones
- **Overline**: 11px, weight 600, letter-spacing 1.2, uppercase - Etiquetas superiores

## 🎯 Componentes Actualizados

### Pantallas de Autenticación
- **Login**: Diseño centrado con logo circular, inputs con iconos, botón de Google con logo
- **Registro**: Confirmación de contraseña, validación, diseño limpio
- **Recuperar Contraseña**: Ícono de lock reset, instrucciones claras

### Onboarding
- **Welcome**: Ícono hero circular, título grande, descripción clara
- **Name**: Barra de progreso (25%), input con autofocus
- **Goals**: Barra de progreso (50%), textarea para objetivos
- **Routine**: Barra de progreso (75%), card con switch para notificaciones
- **Finish**: Animación de check, mensaje de completado

### Home
- **Header**: Saludo dinámico basado en hora del día
- **Mood Tracking**: Chips seleccionables con iconos de emociones
- **Daily Suggestion**: Card con gradiente sutil y ícono
- **FAB**: Botón flotante para abrir chat

### Chat
- **Header**: Avatar del bot con estado "En línea"
- **Bubbles**: Burbujas redondeadas, diferentes colores para usuario/bot
- **Input**: Campo redondeado con botón circular de envío
- **Empty State**: Ícono circular con mensaje de bienvenida

## 🔧 Widgets Reutilizables

### AuthButton
- Soporte para loading state
- Variante outlined
- Altura fija de 50px
- Sin elevación (flat design)

### MoodChip (HomeScreen)
- Estado seleccionado/no seleccionado
- Ícono + texto
- Bordes redondeados
- Colores adaptativos

## 📐 Espaciados y Dimensiones

### Padding Estándar
- Pantallas: 24px horizontal
- Cards internas: 20px
- Elementos pequeños: 16px
- Spacing entre elementos: 8px, 12px, 16px, 24px, 32px, 48px

### Border Radius
- Botones: 8px
- Cards: 12-16px
- Input fields: 8px
- Chips/badges: 8px
- Bubbles de chat: 16px (con esquinas asimétricas)

### Elevaciones
- Sin sombras (elevation: 0)
- Bordes sutiles en su lugar (1px, color border/borderLight)

## 🎨 Principios de Diseño

1. **Minimalismo**: Interfaces limpias sin elementos innecesarios
2. **Espacios Generosos**: Breathing room entre elementos
3. **Tipografía Clara**: Jerarquía visual mediante tamaño y peso
4. **Colores Sutiles**: Paleta neutral con acentos calmantes
5. **Bordes Suaves**: Sin sombras, usar bordes de 1px
6. **Interacciones Suaves**: Estados hover/pressed sutiles
7. **Consistencia**: Mismos espaciados y radios en toda la app

## 🚀 Próximos Pasos

- [ ] Añadir modo oscuro
- [ ] Implementar animaciones de transición entre pantallas
- [ ] Añadir micro-interacciones (ripples, hover states)
- [ ] Optimizar para tablets y web
- [ ] Añadir ilustraciones personalizadas

---

**Fecha de actualización**: 16 de octubre de 2025
**Versión**: 1.0.0
