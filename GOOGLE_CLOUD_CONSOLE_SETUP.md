# 🔐 Guía: Dónde Configurar los Orígenes Autorizados en Google Cloud Console

## 📍 **Respuesta Rápida:**

**Ve a:** `ID DE CLIENTES DE OAUTH 2.0` ← **AQUÍ es donde debes agregar los orígenes**

---

## 📋 Paso a Paso Detallado

### 1️⃣ Ir a Google Cloud Console

1. Ve a: [console.cloud.google.com](https://console.cloud.google.com)
2. Selecciona tu proyecto (el que usas para Firebase)

### 2️⃣ Navegar a Credenciales

```
Menú hamburguesa (☰) 
  → APIs y servicios 
    → Credenciales
```

### 3️⃣ Identificar las 3 Secciones

Verás 3 tipos de credenciales:

```
┌─────────────────────────────────────────────────────┐
│  📋 CLAVES API                                      │
│  ├─ API key 1                                       │
│  └─ API key 2                                       │
│                                                     │
│  ❌ NO TOQUES ESTA SECCIÓN                         │
│  (Las API keys son para servicios backend)         │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│  🔑 ID DE CLIENTES DE OAUTH 2.0                     │
│  ├─ Cliente web                                     │
│  ├─ Cliente iOS                                     │
│  └─ Cliente Android                                 │
│                                                     │
│  ✅ AQUÍ ES DONDE DEBES AGREGAR LOS ORÍGENES       │
│  (Esta es la sección correcta)                     │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│  🤖 CUENTAS DE SERVICIO                             │
│  ├─ Service account 1                               │
│  └─ Service account 2                               │
│                                                     │
│  ❌ NO TOQUES ESTA SECCIÓN                         │
│  (Las service accounts son para backend/server)    │
└─────────────────────────────────────────────────────┘
```

### 4️⃣ Seleccionar el Cliente Web Correcto

Dentro de **"ID DE CLIENTES DE OAUTH 2.0"**, busca:

```
Cliente para aplicación web
Nombre: "Web client (auto created by Google Service)"
ID de cliente: 749631836973-o68ns3vh3rtnk8nc4bgppsb76k8go7n9.apps.googleusercontent.com
```

👆 **Este es el que tienes configurado en `web/index.html`**

**Haz click en el lápiz ✏️ (editar)** al lado de este cliente.

### 5️⃣ Agregar los Orígenes Autorizados

Una vez dentro del cliente web, verás dos secciones:

#### **Sección 1: Orígenes de JavaScript autorizados**
```
┌─────────────────────────────────────────────────────┐
│  Orígenes de JavaScript autorizados                │
│  ┌───────────────────────────────────────────────┐ │
│  │ + AGREGAR URI                                 │ │
│  └───────────────────────────────────────────────┘ │
│                                                     │
│  Agrega estos 3:                                   │
│  ✅ http://localhost:8080                          │
│  ✅ http://127.0.0.1:8080                          │
│  ✅ https://tu-dominio.com (cuando tengas)         │
└─────────────────────────────────────────────────────┘
```

**Cómo agregar:**
1. Click en `+ AGREGAR URI`
2. Pega: `http://localhost:8080`
3. Click en `+ AGREGAR URI` de nuevo
4. Pega: `http://127.0.0.1:8080`
5. Si tienes dominio de producción, agrégalo también

#### **Sección 2: URIs de redireccionamiento autorizados**
```
┌─────────────────────────────────────────────────────┐
│  URIs de redireccionamiento autorizados            │
│  ┌───────────────────────────────────────────────┐ │
│  │ + AGREGAR URI                                 │ │
│  └───────────────────────────────────────────────┘ │
│                                                     │
│  Agrega estos 2:                                   │
│  ✅ http://localhost:8080/__/auth/handler          │
│  ✅ http://127.0.0.1:8080/__/auth/handler          │
└─────────────────────────────────────────────────────┘
```

**Nota:** El `/__/auth/handler` es la ruta que Firebase usa automáticamente.

### 6️⃣ Guardar Cambios

Click en **"GUARDAR"** en la parte inferior.

---

## 🎯 Resumen Visual

```
Google Cloud Console
    │
    ├─ APIs y servicios
    │   │
    │   └─ Credenciales
    │       │
    │       ├─ 📋 Claves API (❌ No tocar)
    │       │
    │       ├─ 🔑 ID de clientes de OAuth 2.0 ✅ AQUÍ
    │       │   │
    │       │   └─ Cliente web (749631836973-o68ns...)
    │       │       │
    │       │       ├─ Orígenes de JavaScript autorizados
    │       │       │   ├─ http://localhost:8080
    │       │       │   └─ http://127.0.0.1:8080
    │       │       │
    │       │       └─ URIs de redireccionamiento
    │       │           ├─ http://localhost:8080/__/auth/handler
    │       │           └─ http://127.0.0.1:8080/__/auth/handler
    │       │
    │       └─ 🤖 Cuentas de servicio (❌ No tocar)
```

---

## ✅ Checklist de Configuración

- [ ] 1. Ir a Google Cloud Console
- [ ] 2. Seleccionar tu proyecto
- [ ] 3. Ir a "APIs y servicios" → "Credenciales"
- [ ] 4. Buscar en **"ID DE CLIENTES DE OAUTH 2.0"**
- [ ] 5. Editar el cliente web (749631836973-...)
- [ ] 6. En "Orígenes de JavaScript autorizados":
  - [ ] Agregar `http://localhost:8080`
  - [ ] Agregar `http://127.0.0.1:8080`
- [ ] 7. En "URIs de redireccionamiento autorizados":
  - [ ] Agregar `http://localhost:8080/__/auth/handler`
  - [ ] Agregar `http://127.0.0.1:8080/__/auth/handler`
- [ ] 8. Click en "GUARDAR"
- [ ] 9. Esperar 1-2 minutos para que se propague
- [ ] 10. Probar: `flutter run -d chrome`

---

## 🔍 Cómo Identificar el Cliente Correcto

Tu cliente web debe tener:

```
ID de cliente: 749631836973-o68ns3vh3rtnk8nc4bgppsb76k8go7n9.apps.googleusercontent.com
```

👆 Este es el mismo que está en tu `web/index.html`:

```html
<meta name="google-signin-client_id" 
      content="749631836973-o68ns3vh3rtnk8nc4bgppsb76k8go7n9.apps.googleusercontent.com">
```

---

## 🚨 Errores Comunes

### ❌ Error: "Origin mismatch"
**Causa:** No agregaste `http://localhost:8080` en los orígenes

**Solución:** Agrégalo en "Orígenes de JavaScript autorizados"

### ❌ Error: "redirect_uri_mismatch"
**Causa:** No agregaste la URI con `/__/auth/handler`

**Solución:** Agrégala en "URIs de redireccionamiento autorizados"

### ❌ Error: "Invalid client"
**Causa:** El client_id en `web/index.html` no coincide

**Solución:** Verifica que sea el mismo (749631836973-...)

---

## 📸 Captura de Pantalla de Referencia

Lo que deberías ver en Google Cloud Console:

```
┌──────────────────────────────────────────────────────────────┐
│  Editar ID de cliente de OAuth 2.0                          │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  Nombre: Web client (auto created by Google Service)        │
│                                                              │
│  ID de cliente:                                             │
│  749631836973-o68ns3vh3rtnk8nc4bgppsb76k8go7n9.apps...      │
│                                                              │
│  ┌────────────────────────────────────────────────────────┐ │
│  │ Orígenes de JavaScript autorizados                     │ │
│  │                                                        │ │
│  │ 1. http://localhost:8080                              │ │
│  │ 2. http://127.0.0.1:8080                              │ │
│  │                                                        │ │
│  │ [+ AGREGAR URI]                                       │ │
│  └────────────────────────────────────────────────────────┘ │
│                                                              │
│  ┌────────────────────────────────────────────────────────┐ │
│  │ URIs de redireccionamiento autorizados                 │ │
│  │                                                        │ │
│  │ 1. http://localhost:8080/__/auth/handler              │ │
│  │ 2. http://127.0.0.1:8080/__/auth/handler              │ │
│  │                                                        │ │
│  │ [+ AGREGAR URI]                                       │ │
│  └────────────────────────────────────────────────────────┘ │
│                                                              │
│  [CANCELAR]                              [GUARDAR]          │
└──────────────────────────────────────────────────────────────┘
```

---

## 🎓 Explicación de las 3 Secciones

### 1. 📋 CLAVES API
**Para qué sirven:**
- Acceso a APIs de Google (Maps, Places, etc.)
- No se usan para autenticación de usuarios
- **NO las necesitas para Google Sign-In**

### 2. 🔑 ID DE CLIENTES DE OAUTH 2.0 ✅
**Para qué sirven:**
- **Autenticación de usuarios** (esto es lo que usas)
- Google Sign-In en Web, iOS, Android
- **AQUÍ configuras los orígenes autorizados**

### 3. 🤖 CUENTAS DE SERVICIO
**Para qué sirven:**
- Autenticación server-to-server
- Backend que accede a Google APIs
- **NO las necesitas para tu app Flutter**

---

## ✨ Después de Configurar

Una vez que hayas guardado los orígenes autorizados:

1. **Espera 1-2 minutos** (Google necesita propagar los cambios)

2. **Prueba la app:**
   ```bash
   flutter run -d chrome
   ```

3. **Click en "Continuar con Google"**
   - Debería abrir el popup de Google
   - Seleccionar tu cuenta
   - Regresar a la app autenticado

4. **Si sigue fallando:**
   - Refresca la página (F5)
   - Limpia la caché del navegador
   - Cierra y abre Chrome de nuevo

---

**TL;DR:** Ve a la sección **"ID DE CLIENTES DE OAUTH 2.0"** y edita el cliente web con ID `749631836973-...` 🎯
