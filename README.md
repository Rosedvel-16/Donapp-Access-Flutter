# Donapp Access — Flutter

Frontend de **Donapp Access** en Flutter (demo local, sin backend). Proyecto para Práctica de Campo 12+.

## Requisitos

| Herramienta | Versión | Notas |
|-------------|---------|--------|
| [Flutter SDK](https://docs.flutter.dev/get-started/install) | 3.16+ | Canal stable |
| Android SDK | Incluido con Android Studio | `ANDROID_HOME` configurado |
| Git | Cualquiera reciente | Para clonar el repo |
| Celular Android (opcional) | USB debugging activo | Para probar en dispositivo |

### Instalar Flutter en Windows

1. Clonar o descargar Flutter en `C:\src\flutter` (o similar).
2. Agregar al PATH de usuario: `C:\src\flutter\bin`
3. Cerrar y abrir la terminal.
4. Verificar:

```powershell
flutter doctor
```

Aceptar licencias Android si lo pide:

```powershell
flutter doctor --android-licenses
```

## Clonar y primera configuración

```powershell
git clone <URL_DEL_REPO>
cd donapp_access_flutter
flutter pub get
```

Si faltan carpetas de plataforma (`android/`, etc.):

```powershell
flutter create . --project-name donapp_access
flutter pub get
```

## Ejecutar en celular (recomendado)

1. Conecta el celular por USB.
2. Activa **Opciones de desarrollador** → **Depuración USB**.
3. En la carpeta del proyecto:

```powershell
.\run_phone.ps1
```

El script usa el dispositivo configurado en `run_phone.ps1` (`deviceId`). Para ver tus dispositivos:

```powershell
flutter devices
```

Si `flutter` no se reconoce, usa la ruta completa:

```powershell
C:\src\flutter\bin\flutter.bat devices
```

### Sin ver cambios en el celular

- Deja la terminal **abierta** mientras pruebas (no abras solo el icono del menú).
- Pulsa **`R`** (mayúscula) en la terminal para reiniciar la app.
- Reinstalar desde cero:

```powershell
.\run_phone.ps1 -Rebuild
```

## Ejecutar en emulador o Chrome

```powershell
flutter pub get
flutter run
```

## Login demo

Cualquier correo y contraseña **no vacíos** permiten entrar.

| Correo | Contraseña | Rol |
|--------|------------|-----|
| `usuario@test.com` | `123` | Cliente |
| `comerciante@test.com` | `123` | Comerciante |

También funciona si el correo contiene `vendedor` o `bodega` → rol comerciante.

## Estructura del proyecto

```
lib/
├── main.dart
├── router/          # Rutas (go_router)
├── screens/         # Pantallas auth, cliente, comerciante
├── services/        # AppState, auth, prefs, notificaciones
├── data/            # mock_data.dart
├── models/
├── theme/
└── widgets/
assets/images/       # Logo e iconos
run_phone.ps1        # Script para instalar en el Samsung del equipo
```

## Funcionalidades (demo local)

- Filtros y búsqueda de ofertas
- Reservas y estadísticas en perfil
- Accesibilidad (fuente, contraste) guardada en el dispositivo
- Notificaciones locales en Android
- Comerciante: publicar/editar lotes → visibles en ofertas del cliente (misma sesión)
- Mapa con [OpenStreetMap](https://www.openstreetmap.org) (requiere internet)

**No incluye:** Supabase, captcha, pagos ni persistencia en servidor.

## Generar APK

```powershell
flutter build apk --debug
```

Salida: `build\app\outputs\flutter-apk\app-debug.apk`

## Problemas frecuentes

| Problema | Solución |
|----------|----------|
| `flutter` no reconocido | Agregar `C:\src\flutter\bin` al PATH y abrir terminal nueva |
| Build Kotlin falla (proyecto en D:) | Ya está `kotlin.incremental=false` en `android/gradle.properties` |
| Dispositivo no aparece | Cable USB, depuración USB, `flutter devices` |
| App vieja en el celular | Usar `.\run_phone.ps1 -Rebuild`, no el icono guardado |

## Equipo

Desarrollador: Rosedvel — Curso: Desarrollo de Aplicaciones Móviles.
