# Redsocial

Aplicación móvil de red social para jóvenes de 16 a 30 años, con minijuegos integrados. El objetivo es que la app aporte valor real a sus usuarios y a la sociedad, y no solo entretenimiento.

> **Estado:** en desarrollo

## Características

- Registro, inicio de sesión y recuperación de contraseña con correo electrónico.
- Perfil propio con edición, y perfil público visible para otros usuarios.
- Feed de publicaciones.
- Búsqueda de usuarios.
- Comunidades temáticas (en desarrollo).
- Chats privados.
- Minijuegos, incluido el 3 en raya en tiempo real (en desarrollo).
- Notificaciones push con Firebase Cloud Messaging (pendiente).

## Tecnologías

| Capa | Tecnología |
|---|---|
| Aplicación móvil | Flutter (Dart), Android |
| Autenticación | Firebase Authentication (correo y contraseña) |
| Base de datos | Cloud Firestore |
| Notificaciones | Firebase Cloud Messaging (FCM) |
| Configuración | FlutterFire CLI y Firebase CLI |
| Pruebas | flutter_test, integration_test y Firebase Emulator Suite |

## Diseño

Paleta de colores: blanco (`#F5F5F7`), negro (`#0B0B0F`), gris plomo y naranja como color de acento (`#F97316`). La referencia visual es el estilo de las capturas de GroupMe.

## Estructura del proyecto

```
redsocial/
├── android/              # Proyecto Android (módulo redsocial_android)
├── assets/               # Imágenes y recursos
├── docs/                 # Documentación del proyecto
├── integration_test/     # Pruebas de integración (usan el Firebase Emulator Suite)
├── ios/                  # Proyecto iOS
├── lib/
│   ├── db/               # Acceso a datos
│   ├── models/           # Modelos de datos
│   ├── screens/          # Pantallas de la aplicación
│   ├── services/         # Servicios de autenticación y validación
│   ├── widgets/          # Componentes reutilizables
│   ├── firebase_options.dart   # Generado por FlutterFire CLI
│   └── main.dart         # Punto de entrada; inicializa Firebase
├── test/                 # Pruebas unitarias
├── firebase.json         # Puertos del Firebase Emulator Suite
└── .firebaserc           # Proyecto de Firebase asociado
```

Pantallas actuales en `lib/screens/`: inicio de sesión, registro, recuperación de contraseña, feed, perfil, editar perfil, perfil público, buscar usuarios, comunidades, chats, juegos y sedes.

## Requisitos

- Flutter SDK [TODO: versión utilizada]
- Dart SDK (incluido con Flutter)
- Android Studio o VS Code con el plugin de Flutter
- Node.js (necesario para instalar Firebase CLI)
- Una cuenta de Google con un proyecto de Firebase
- Un dispositivo Android físico o un emulador

## Instalación

Clona el repositorio e instala las dependencias:

```bash
git clone [TODO: URL del repositorio]
cd redsocial
flutter pub get
```

### Configurar Firebase

1. Instala las herramientas de Firebase:

```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli
```

2. Vincula el proyecto. Este comando genera `lib/firebase_options.dart`:

```bash
flutterfire configure
```

3. En la consola de Firebase, activa:
    - **Authentication**, con el método de acceso correo electrónico y contraseña.
    - **Cloud Firestore**.
    - **Cloud Messaging**.

4. Si `google-services.json` no se generó automáticamente, descárgalo desde la consola de Firebase y colócalo en `android/app/`. El `applicationId` de `android/app/build.gradle` debe coincidir con la app Android registrada en Firebase.

### Ejecutar

```bash
flutter run
```

## Emulador de Firebase (desarrollo local)

El archivo `firebase.json` define los puertos del Emulator Suite: 9099 para Authentication y 8080 para Firestore. Para levantarlo:

```bash
firebase emulators:start
```

En la ejecución normal, la app se conecta al proyecto real de Firebase. Los emuladores solo se usan en las pruebas de integración. [TODO: activar el emulador en modo debug para no escribir datos reales durante el desarrollo.]

## Pruebas

Pruebas unitarias:

```bash
flutter test
```

Pruebas de integración (requieren el emulador activo y un dispositivo o emulador conectado):

```bash
firebase emulators:start
flutter test integration_test/app_cp_test.dart
```

## Compilar APK

```bash
flutter build apk --release
```

El archivo se genera en `build/app/outputs/flutter-apk/app-release.apk`.

## Capturas de pantalla

[TODO: agregar capturas en `docs/capturas/`, por ejemplo la pantalla de inicio de sesión.]

## Pendientes

- [ ] Completar el módulo de comunidades (rama `feature/communities`).
- [ ] Terminar el minijuego 3 en raya en tiempo real.
- [ ] Notificaciones push con FCM y envío desde Cloud Functions.
- [ ] Definir y publicar las reglas de seguridad de Cloud Firestore.
- [ ] Usar el emulador de Firebase en desarrollo.
- [ ] Documentar el modelo de datos (colecciones y campos de Firestore).
- [ ] Revisar el `applicationId` y el nombre de la app antes de publicar.

## Modelo de datos

[TODO: documentar las colecciones de Firestore, sus campos y sus relaciones.]

## Autor

Desarrollado por Edward [TODO: apellidos]. Proyecto de la unidad didáctica *Implementación de soluciones para plataformas móviles* (CERTUS).

## Licencia

[TODO: definir la licencia del proyecto.]
 