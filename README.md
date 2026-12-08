# InterPhone Softphone

Proyecto final de SC-703. La app permite usar una extensión SIP, consultar contactos y revisar el historial desde una cuenta de Firebase.

## Ejecutar

```sh
flutter pub get
flutter run -d chrome
```

Para probar las llamadas, usá dos cuentas de prueba y dos extensiones del entorno SIP del equipo. Cada cuenta debe tener su documento en `users`. El rol que habilita el panel de Administración es `administrador`.

## Historial y estado

- Inicio muestra el estado que reporta el registro SIP. El marcador conserva su sesión al volver a Inicio o abrir Contactos e Historial.
- El historial guarda número, tipo, fecha del servidor y duración en `users/{uid}/Llamadas` cuando la llamada termina. Distingue realizadas, recibidas y perdidas. Si llegan dos avisos de cierre, se guarda un solo registro.
- Administración permite asignar una extensión y leer el último registro SIP informado por cada usuario. La fecha de ese reporte indica cuándo se observó el estado.
- Las reglas en `firebase/firestore.rules` limitan la creación y lectura del historial al dueño y limitan las actualizaciones de extensión al rol administrativo. Para usar la escritura en el Firebase del equipo, se deben revisar y publicar esas reglas en el proyecto correspondiente.

Los cinco métodos personalizados son `esExtensionValida`, `etiquetaExtension`, `nombreVisibleUsuario`, `etiquetaRolUsuario` y `etiquetaTipoLlamada`. Los tres widgets de interfaz son `TecladoInterPhone`, `LeyendaHistorial` y `PanelExtensiones`. `InterPhoneSip` es el widget de telefonía.

## Pruebas automáticas

```sh
flutter analyze --no-fatal-infos
flutter test
flutter build web
```

Para las reglas se necesita Node.js y Java 21. Las pruebas levantan Firestore con datos ficticios en el proyecto local `demo-interphone`.

```sh
cd firebase
pnpm install
pnpm test
```

Verificación local con Flutter 3.50.2. Pasaron las tres pruebas del historial y las dos pruebas de reglas en el emulador. La compilación web terminó correctamente. El análisis salió sin errores ni advertencias y reportó avisos informativos de deprecación de Flutter.

## Pruebas y capturas finales

| Historia del Avance I | Prueba y evidencia |
| --- | --- |
| HU-01. Inicio de sesión | Entrar con dos cuentas de prueba. Comprobar que cada una ve su perfil e historial. |
| HU-02. Configuración SIP | Registrar la extensión de prueba asignada. Capturar solo el resultado, sin exponer credenciales. |
| HU-03. Estado de la extensión | Volver del marcador a Inicio después de registrar la extensión. Confirmar que muestra «SIP registrado» y que cambia al perder la conexión. |
| HU-04 y HU-05. Marcar y recibir | Llamar entre las dos extensiones, contestar, comprobar audio en ambos sentidos y colgar. |
| HU-06. Controles de audio | Probar audio con el equipo. Silenciar y elegir una salida son controles adicionales del Avance I que la interfaz actual no ofrece. |
| HU-07. Contactos | Guardar un contacto con una extensión de prueba, editarlo y llamarlo desde la lista. |
| HU-08. Historial | Revisar el número, tipo y duración en ambos equipos. Dejar sonar una llamada sin contestar y comprobar que aparece como perdida. |
| HU-09. Administración | Con el rol administrador, asignar una extensión y ver el último estado informado. Verificar que una cuenta normal queda fuera del panel y que no puede cambiar la asignación. |

El Avance I disponible enumera nueve historias. Para cerrar el cotejo de las doce historias, los diez puntos de la rúbrica y las otras cinco colecciones se necesita el enunciado final. El esquema encontrado usa `users`, `contactos` y `Llamadas`.
