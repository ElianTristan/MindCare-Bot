# 🔍 Diagnóstico del Error de Google Sign-In

## ❌ Error Mostrado:
```
No se pudo completar Google Sign-In

El inicio con Google no pudo completarse. Esto puede deberse a que 
el popup fue bloqueado o que el client_id de web no está configurado.
```

## 🔎 Pasos de Diagnóstico

### Paso 1: Verificar la URL de la App

**Mira la barra de direcciones de Chrome. ¿Qué URL ves?**

Ejemplos posibles:
- `http://localhost:XXXXX`
- `http://127.0.0.1:XXXXX`

**El puerto (XXXXX) es importante!** Anótalo.

---

### Paso 2: Verificar el Popup

**¿Viste un popup de Google abrirse?**

#### ❌ NO se abrió ningún popup
**Causa:** Chrome bloqueó el popup

**Solución:**
1. Busca el ícono 🚫 en la barra de direcciones (derecha)
2. Click en el ícono
3. Selecciona "Permitir siempre popups de este sitio"
4. Refresca la página (F5)
5. Intenta de nuevo

#### ✅ SÍ se abrió un popup pero mostró error
**Causa:** Problema con el origen autorizado

**¿Qué error mostró el popup?**
- "Origin mismatch"
- "redirect_uri_mismatch"
- Otro error (¿cuál?)

---

### Paso 3: Verificar el Origen en Google Cloud Console

Ve a [Google Cloud Console](https://console.cloud.google.com)

**Ruta:** APIs y servicios → Credenciales → ID de clientes de OAuth 2.0 → Tu cliente web

**Verifica que en "Orígenes de JavaScript autorizados" tengas:**

La URL EXACTA que viste en el Paso 1.

**Ejemplos:**
- Si tu app está en `http://localhost:54321` → Debes tener `http://localhost:54321`
- Si tu app está en `http://localhost:8080` → Debes tener `http://localhost:8080`

**⚠️ IMPORTANTE:**
- El puerto debe coincidir EXACTAMENTE
- `http` NO es lo mismo que `https`
- `localhost` NO es lo mismo que `127.0.0.1` (agrega ambos para estar seguro)

---

### Paso 4: Verificar la Consola del Navegador

1. Presiona **F12** para abrir DevTools
2. Ve a la pestaña **Console**
3. Busca mensajes de error en rojo

**Errores comunes:**

#### `popup_closed_by_user`
- El usuario cerró el popup manualmente
- Solución: Intenta de nuevo sin cerrar el popup

#### `popup_blocked`
- Chrome bloqueó el popup
- Solución: Permite popups (ver Paso 2)

#### `auth/unauthorized-domain`
- El origen no está autorizado en Google Cloud
- Solución: Agrega el origen exacto en Google Cloud Console

#### `auth/operation-not-allowed`
- Google Sign-In no está habilitado en Firebase
- Solución: Ve a Firebase Console → Authentication → Sign-in method → Google → Enable

---

## 🛠️ Soluciones Rápidas

### Solución 1: Permitir Popups
```
1. Click en 🚫 en la barra de direcciones
2. "Permitir popups"
3. F5 para recargar
4. Intentar de nuevo
```

### Solución 2: Agregar el Origen Correcto
```
1. Anotar la URL exacta de la app (ej: http://localhost:54321)
2. Ir a Google Cloud Console
3. Credenciales → OAuth 2.0 → Editar cliente web
4. Agregar el origen EXACTO
5. Guardar
6. Esperar 2 minutos
7. Recargar la app (F5)
```

### Solución 3: Usar un Puerto Fijo
```bash
# Detener la app actual (presiona 'q' en la terminal)
# Ejecutar con puerto fijo:
flutter run -d chrome --web-port=8080
```

Luego asegúrate de tener `http://localhost:8080` en Google Cloud Console.

---

## 📋 Checklist de Verificación

- [ ] Verifiqué la URL exacta en la barra de direcciones
- [ ] Anoté el puerto (ej: 54321, 8080, etc.)
- [ ] Verifiqué si Chrome bloqueó el popup (ícono 🚫)
- [ ] Abrí la consola del navegador (F12) y revisé errores
- [ ] Verifiqué que el origen esté en Google Cloud Console
- [ ] El origen en Google Cloud coincide EXACTAMENTE con la URL de la app
- [ ] Esperé 2 minutos después de guardar cambios en Google Cloud
- [ ] Refresqué la página (F5)
- [ ] Intenté de nuevo

---

## 🎯 Siguiente Paso

**Dime:**
1. ¿Qué URL ves en la barra de direcciones? (ej: `http://localhost:54321`)
2. ¿Se abrió un popup de Google o Chrome lo bloqueó?
3. ¿Qué errores ves en la consola del navegador (F12 → Console)?

Con esta información te puedo ayudar exactamente qué configurar.

---

## 💡 Tip Pro: Usar Puerto Fijo

Para evitar este problema en el futuro, siempre ejecuta con puerto fijo:

```bash
flutter run -d chrome --web-port=8080
```

Y configura SOLO estos orígenes en Google Cloud:
- `http://localhost:8080`
- `http://127.0.0.1:8080`

---

**¿Qué URL tiene tu app en la barra de direcciones?** 🔍
