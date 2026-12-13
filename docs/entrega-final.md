# Presentación escrita de TaskFlow

## 1. Proyecto

- **Repositorio:** https://github.com/Israel-13-1/TaskFlow
- **APK:** `build/app/outputs/flutter-apk/app-release.apk` (generado con `flutter build apk --release` y entregado junto con el informe / repositorio)
- **Problema que resuelve:** Ayuda a organizar actividades académicas y prácticas de programación en una lista clara para saber qué tareas siguen pendientes durante la semana.
- **Usuario objetivo:** Estudiante universitario que consulta, crea, edita, filtra y organiza sus tareas semanales desde el móvil.
- **Historial:** El repositorio muestra al menos 16 commits del curso.

## 2. Resultado de la aplicación

![Listado remoto de tareas](capturas/01-lista.png)
Muestra la lista de tareas obtenidas desde la API junto con los controles de búsqueda, filtro de pendientes y acceso a configuración.

![Detalle de una tarea](capturas/02-detalle.png)
Muestra la información completa de la tarea seleccionada, su estado actual y las acciones para editar o eliminar.

![Formulario y validación](capturas/03-formulario.png)
Muestra la pantalla de creación de tareas con campos y validaciones antes de enviar los datos.

![Error recuperable y Reintentar](capturas/04-error.png)
Muestra un mensaje comprensible ante un fallo de red y permite reintentar la carga sin cerrar la aplicación.

## 3. Cómo funciona

- **Arquitectura:** `View → ViewModel → Repository → TaskApiService → API`.
- **API y endpoint utilizado:** `https://jsonplaceholder.typicode.com/todos?userId=2` con `GET /todos?userId=2`, `POST /todos`, `PATCH /todos/:id` y `DELETE /todos/:id`.
- **Flujo comprobado:** Listar tareas, consultar detalle, crear/editar/eliminar tareas, buscar y filtrar, guardar preferencia local (`user_name`) y recuperar errores con **Reintentar**.
- **Pruebas:** `flutter analyze` (`No issues found!`) y `flutter test` (`All tests passed!`) ejecutados sin errores.
- **Limitación conocida:** JSONPlaceholder simula las escrituras (`POST`, `PATCH` y `DELETE`) sin persistir cambios de forma permanente en su servidor, y la configuración guarda solo una preferencia local no sensible (`user_name`), no una sesión autenticada.
