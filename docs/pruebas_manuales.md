# Pruebas manuales

Las mediciones se registran en un dispositivo real de gama media. Anota el
modelo, versión del sistema, fecha y resultados; no mezcles resultados de
emulador con los de dispositivos físicos.

## Ejecutar las pruebas automatizadas

En una terminal inicia los emuladores:

```powershell
firebase emulators:start --only auth,firestore,database
```

En otra terminal ejecuta las pruebas REST de CP-FB-01 a CP-FB-06 y la prueba
widget de CP-APP-02:

```powershell
flutter test test\firebase_emulator_test.dart
flutter test test\login_screen_test.dart
```

Ejecuta CP-APP-01 y CP-APP-03 a CP-APP-06 en un Android Emulator o iOS Simulator:

```powershell
flutter test integration_test\app_cp_test.dart -d <id-del-dispositivo>
```

Por defecto, Android Emulator usa `10.0.2.2` y iOS Simulator usa `127.0.0.1` para
conectarse a los emuladores Firebase. En un dispositivo físico, configura
`FIREBASE_EMULATOR_HOST` con una dirección alcanzable desde ese dispositivo y
asegura que los emuladores escuchen en esa dirección.

## CP-APP-07: tiempo de inicio menor a 3 segundos

1. Instala la compilación que se va a evaluar en un teléfono Android de gama
   media.
2. Fuerza el cierre de ApexVerse y espera cinco segundos.
3. Inicia un cronómetro al tocar el icono de la aplicación y detenlo cuando la
   pantalla principal esté visible y se pueda interactuar con ella.
4. Repite cinco veces y calcula el promedio. El promedio debe ser menor a
   3 segundos.
5. Repite el procedimiento en cada dispositivo Android de gama media incluido
   en la evaluación.

| Dispositivo / versión Android | Intentos (segundos) | Promedio | ¿Menor a 3 s? | Resultado / observaciones |
| --- | --- | --- | --- | --- |
|  | 1: ___ / 2: ___ / 3: ___ / 4: ___ / 5: ___ |  |  |  |

## CP-APP-08: funcionamiento en Android e iOS

En un dispositivo físico Android y otro iOS, instala la compilación y comprueba:

1. La aplicación inicia y permite llegar a la pantalla principal.
2. La navegación a chats y perfil no se bloquea ni se cierra inesperadamente.
3. Las operaciones de autenticación y lectura/escritura disponibles para la
   cuenta de prueba funcionan.
4. No aparecen errores críticos ni permisos faltantes que impidan el flujo.

| Plataforma / dispositivo / versión | Pasos ejecutados | Errores críticos | Resultado / observaciones |
| --- | --- | --- | --- |
| Android |  |  |  |
| iOS |  |  |  |

## CP-FB-07: limitación detectada

Pendiente de una verificación de datos: el código actual no escribe en
`users/{uid}`. El perfil se guarda en SQLite y los datos públicos se guardan en
`perfiles_publicos/{uid}`; las reglas de Firestore no exponen una ruta `users`.
Por ello, una lectura de `users/{uid}` a través de la API normal no permite
comprobar el contenido del documento y no se reporta este caso como aprobado.
