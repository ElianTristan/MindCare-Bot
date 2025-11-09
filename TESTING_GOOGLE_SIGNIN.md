# ✅ Testing del Botón de Google Sign-In

## 🎯 Estado Actual

La app está corriendo en Chrome. Ahora vamos a probar el botón de Google Sign-In.

## 🧪 Pasos para Probar

### 1. Verificar que Chrome se abrió
- ✅ Debe abrirse automáticamente en `http://localhost:XXXX`
- ✅ Verás la pantalla de Splash primero
- ✅ Luego te llevará a Login (si no estás autenticado)

### 2. Verificar el Botón de Google
En la pantalla de Login deberías ver:

```
┌─────────────────────────────────────────┐
│                                         │
│            [🧠 Logo]                    │
│                                         │
│           Bienvenido                    │
│    Inicia sesión para continuar        │
│                                         │
│  ┌───────────────────────────────────┐ │
│  │ 📧 Correo electrónico             │ │
│  └───────────────────────────────────┘ │
│                                         │
│  ┌───────────────────────────────────┐ │
│  │ 🔒 Contraseña                 👁️  │ │
│  └───────────────────────────────────┘ │
│                                         │
│           Olvidé mi contraseña          │
│                                         │
│  ┌───────────────────────────────────┐ │
│  │          Entrar                   │ │  ← Botón azul
│  └───────────────────────────────────┘ │
│                                         │
│            ───── O ─────                │
│                                         │
│  ┌───────────────────────────────────┐ │
│  │ [G] Continuar con Google          │ │  ← ESTE ES EL NUEVO BOTÓN
│  └───────────────────────────────────┘ │
│                                         │
│    ¿No tienes cuenta? Regístrate       │
│                                         │
└─────────────────────────────────────────┘
```

### 3. Verificar el Logo "G"
El logo "G" debe verse así:
- ✅ Cuarto superior izquierdo: ROJO
- ✅ Cuarto superior derecho: AZUL
- ✅ Cuarto inferior izquierdo: AMARILLO
- ✅ Cuarto inferior derecho: VERDE
- ✅ Centro: BLANCO

### 4. Verificar el Diseño del Botón
- ✅ Fondo: Blanco
- ✅ Borde: Gris claro
- ✅ Texto: "Continuar con Google" en gris oscuro
- ✅ Alto: 50px (similar al botón "Entrar")
- ✅ Bordes redondeados (8px)

### 5. Probar el Hover (Pasar el Mouse)
- ✅ Al pasar el mouse, el fondo cambia a gris muy claro
- ✅ El cursor cambia a "pointer" (manita)

### 6. Probar el Click
**Click en "Continuar con Google":**

#### ✅ Escenario 1: Todo Configurado Correctamente
1. Se abre un popup de Google
2. Ves la pantalla de selección de cuenta
3. Seleccionas tu cuenta de Google
4. Permisos (si es primera vez)
5. El popup se cierra
6. La app te lleva a Onboarding (si es nuevo) o Home (si ya completaste)

#### ❌ Escenario 2: Popup Bloqueado
1. No pasa nada o ves un mensaje del navegador
2. **Solución:** Permitir popups para localhost en Chrome:
   - Click en el ícono de popup bloqueado (🚫) en la barra de direcciones
   - Click en "Permitir siempre popups de este sitio"
   - Intenta de nuevo

#### ❌ Escenario 3: Error de Origen
1. Se abre popup pero muestra error "Origin mismatch" o "redirect_uri_mismatch"
2. **Solución:** 
   - Verifica que agregaste `http://localhost:XXXX` en Google Cloud Console
   - Espera 2 minutos y refresca (F5)

### 7. Verificar Estado de Loading
Mientras espera la respuesta de Google:
- ✅ El botón debe mostrar un spinner (círculo girando)
- ✅ El botón debe estar deshabilitado (no clickeable)

## 🐛 Troubleshooting

### Error: "Popup was blocked"
**Síntoma:** Click en el botón no hace nada

**Solución:**
1. Click en el ícono 🚫 en la barra de direcciones
2. "Permitir popups de localhost"
3. Refresca la página (F5)
4. Intenta de nuevo

### Error: "Origin mismatch"
**Síntoma:** Popup se abre pero muestra error

**Solución:**
1. Ve a Google Cloud Console
2. ID de clientes de OAuth 2.0
3. Edita tu cliente web
4. Agrega el origen exacto (ej: `http://localhost:54321`)
5. Guarda y espera 2 minutos
6. Refresca la página

### Error: "Client ID not found"
**Síntoma:** Error inmediato al click

**Solución:**
1. Verifica `web/index.html` tenga:
   ```html
   <meta name="google-signin-client_id" 
         content="749631836973-o68ns3vh3rtnk8nc4bgppsb76k8go7n9.apps.googleusercontent.com">
   ```
2. Recompila: `flutter run -d chrome`

### El Logo "G" no se ve bien
**Síntoma:** Logo borroso o sin colores

**Solución:**
- Esto no debería pasar porque está pintado con Canvas
- Si pasa, verifica que no haya errores en la consola del navegador
- Abre DevTools (F12) y revisa la pestaña Console

## 📊 Checklist de Prueba

- [ ] La app se abrió en Chrome
- [ ] Veo la pantalla de Login
- [ ] El botón "Continuar con Google" está visible
- [ ] El logo "G" tiene 4 colores (rojo, azul, amarillo, verde)
- [ ] El botón tiene fondo blanco y borde gris
- [ ] Al hacer hover cambia el color de fondo
- [ ] Al hacer click se abre el popup de Google
- [ ] Puedo seleccionar mi cuenta de Google
- [ ] La app me redirige correctamente después de autenticar

## 🎨 Comparación Visual

### Antes (con Image.network)
```
[📦 Cargando...] o [❌ Error] o [G simple]
```
- Dependía de internet
- Podía fallar
- Icono genérico de fallback

### Ahora (con CustomPainter)
```
[🔴🔵🟡🟢 G multicolor perfecto]
```
- Siempre funciona
- Colores exactos
- Rendering perfecto

## 📝 Notas Importantes

1. **Puerto dinámico:** Flutter usa un puerto aleatorio (ej: 54321, 62138, etc.)
   - Verifica cuál puerto usó en la terminal
   - Agrégalo en Google Cloud Console si es diferente

2. **Primera vez:** Si es tu primera vez usando Google Sign-In:
   - Te pedirá permisos (normal)
   - Acepta los permisos
   - La siguiente vez será más rápido

3. **Caché del navegador:** Si ves cambios raros:
   - Abre modo incógnito (Ctrl/Cmd + Shift + N)
   - Prueba ahí primero

4. **DevTools:** Para debugging:
   - F12 para abrir DevTools
   - Pestaña "Console" para errores
   - Pestaña "Network" para ver requests

## ✅ Resultado Esperado

Después de autenticarte con Google:

1. **Usuario nuevo:**
   ```
   Login → Google → Onboarding Welcome → Name → Goals → Routine → Finish → Home
   ```

2. **Usuario existente:**
   ```
   Login → Google → Home (directo)
   ```

3. **Sesión persistente:**
   - Cierra la app (cierra Chrome)
   - Vuelve a ejecutar: `flutter run -d chrome`
   - Debe ir directo a Home (sin pedir login)

---

## 🚀 Comandos Útiles

```bash
# Ejecutar en Chrome
flutter run -d chrome

# Detener la app
# En la terminal presiona: q

# Recargar cambios (hot reload)
# En la terminal presiona: r

# Recargar completo (hot restart)
# En la terminal presiona: R

# Limpiar y reconstruir
flutter clean
flutter pub get
flutter run -d chrome
```

---

**¡Todo listo para probar!** 🎉

Revisa el navegador Chrome que debería haberse abierto automáticamente.
