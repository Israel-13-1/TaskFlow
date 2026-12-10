# TaskFlow

**TaskFlow** es una aplicación móvil desarrollada en Flutter para gestionar tareas personales (crear, consultar, buscar, filtrar, editar y eliminar), orientada a estudiantes universitarios que necesitan organizar actividades académicas y prácticas de programación con una interfaz clara y resiliente ante fallos de red.

## Datos del Estudiante

- **Estudiante:** David Israel Chávez García
- **Proyecto:** TaskFlow

## Requisitos

- Flutter SDK (3.x o superior) y Dart SDK incluidos
- Android SDK / Android Studio (para compilar o depurar en Android)
- Un teléfono físico con depuración USB, un emulador Android, Windows Desktop o Google Chrome
- Git para clonar el repositorio
- *(Opcional en Windows)* Modo de programador activado para soporte de plugins nativos (`shared_preferences`)

## Instalación

1. Clonar el repositorio y entrar a la carpeta del proyecto:

```bash
git clone https://github.com/Israel-13-1/TaskFlow.git
cd TaskFlow
```

2. Instalar las dependencias del proyecto:

```bash
flutter pub get
```

3. Ejecutar la aplicación en un emulador, dispositivo físico o navegador:

```bash
flutter run
```

## Arquitectura

TaskFlow implementa **MVVM** organizado por funcionalidades, manteniendo la capa de interfaz desacoplada de las peticiones HTTP:

`View (Screens) → ViewModel (Provider / ChangeNotifier) → Repository → TaskApiService (Dio) → API REST`

### Archivos y rutas principales

- **Entrada y navegación (`GoRouter`):**
    - `lib/main.dart`: inicializa `TaskApiService`, `RemoteTaskRepository`, `TasksViewModel` y arranca la app.
    - `lib/app/taskflow_app.dart`: define `TaskFlowApp` y las rutas:
        - `/` → `TaskListScreen` (lista remota, búsqueda, filtros y estados asíncronos)
        - `/new` → `TaskFormScreen` (formulario con validaciones y fecha límite opcional)
        - `/task/:id` → `TaskDetailScreen` (detalle, cambio de estado, edición y eliminación)
        - `/settings` → `SettingsScreen` (nombre mostrado en preferencias locales)
- **Núcleo (`lib/core/`):**
    - `app_theme.dart`: tema visual de la aplicación.
    - `task_failure.dart`: excepción de dominio con mensajes claros para el usuario.
    - `user_preferences.dart` y `settings_screen.dart`: lectura y escritura asíncrona del nombre con `SharedPreferencesAsync`.
- **Funcionalidad de tareas (`lib/features/tasks/`):**
    - `domain/task.dart`: modelo `Task` con `fromJson`, `toJson` y `copyWith`.
    - `data/task_api_service.dart`: cliente HTTP con `Dio`.
    - `data/task_repository.dart`: contrato abstracto del repositorio.
    - `data/remote_task_repository.dart`: implementación remota con traducción de `DioException` y `FormatException` a `TaskFailure`.
    - `data/local_task_repository.dart`: implementación local en memoria conservada como respaldo.
    - `presentation/tasks_view_model.dart`: estado de lista, carga, error, `isSaving` y lista derivada `visibleTasks`.
    - `presentation/task_search_controls.dart`: búsqueda por título, interruptor **Solo pendientes** y botón **Limpiar filtros**.

## API y limitaciones

- **URL base y consulta:** `[https://jsonplaceholder.typicode.com/todos?userId=2](https://jsonplaceholder.typicode.com/todos?userId=2)` (`userId = 2` configurado en `TaskApiService.userId`).
- **Endpoints utilizados:**
    - `GET /todos?userId=2` — listar tareas
    - `POST /todos` — crear tarea
    - `PATCH /todos/:id` — actualizar título y estado
    - `DELETE /todos/:id` — eliminar tarea
- **Campos recibidos desde la API:** `userId` (entero), `id` (entero), `title` (texto) y `completed` (booleano, mapeado a `isCompleted` en `Task.fromJson`).
- **Valores por defecto asignados por TaskFlow:** Como JSONPlaceholder no devuelve descripción ni prioridad, el modelo completa automáticamente `description` con `'Sin descripción (API)'` y `priority` con `'Sin prioridad (API)'`.
- **Limitaciones conocidas (cambios simulados):**
    - JSONPlaceholder responde con éxito a `POST`, `PATCH` y `DELETE`, pero **no guarda cambios de forma permanente en su servidor**. Los cambios y el cambio de estado (`RemoteTaskRepository.save`) permanecen en memoria hasta recargar con **Actualizar** o reiniciar la aplicación.
    - La configuración de usuario almacena únicamente una **preferencia local no sensible** (`user_name`) con `shared_preferences`; no es una sesión autenticada ni guarda contraseñas o tokens.

## Pruebas

Las pruebas unitarias y de widgets se ejecutan sin conexión a internet utilizando `test/fake_task_repository.dart`:

```bash
dart format lib test
flutter analyze
flutter test
```

- **Modelo JSON (`test/task_model_test.dart`):** Verifica la conversión de `completed` a `isCompleted` y la asignación de valores por defecto para `description` y `priority`.
- **ViewModel (`test/tasks_view_model_test.dart`):** Comprueba el estado vacío al recibir cero tareas y el almacenamiento de `errorMessage` cuando `getTasks()` lanza `TaskFailure`.
- **Widgets (`test/task_widgets_test.dart`):** Valida el mensaje de título obligatorio en `TaskFormScreen`, el estado vacío en `TaskListScreen` y el estado de error con el botón **Reintentar**.

## Capturas

| Lista de tareas | Detalle de tarea |
| :---: | :---: |
| ![Lista de tareas](docs/screenshots/lista.png) | ![Detalle de tarea](docs/screenshots/detalle.png) |

| Formulario de nueva tarea | Manejo de errores |
| :---: | :---: |
| ![Formulario](docs/screenshots/formulario.png) | ![Manejo de errores](docs/screenshots/error.png) |

## Lista de verificación de entrega

- [x] La app inicia y consulta la API
- [x] Lista y detalle muestran la tarea correcta
- [x] Crear, editar y eliminar muestran éxito o error
- [x] Reintentar recupera una carga fallida
- [x] Filtros y preferencias funcionan
- [x] `flutter analyze` y `flutter test` terminan bien

---

## Alcance de TaskFlow

- **Problema:** Necesito organizar actividades académicas y de desarrollo de software para saber cuáles siguen pendientes en la semana.
- **Usuario objetivo:** Estudiante universitario que planifica entregas semanales y prácticas de programación.

### Historias de usuario y criterios de aceptación

1. Como estudiante, quiero listar mis tareas para ver qué actividades debo realizar.
    - *Criterio:* la lista muestra título, prioridad y estado visual de cada tarea.
2. Como estudiante, quiero abrir una tarea para leer su descripción completa y el usuario asignado.
    - *Criterio:* al tocar una tarjeta aparece la pantalla de detalle con descripción, prioridad, estado y usuario de la tarea elegida.
3. Como estudiante, quiero crear una tarea para registrar un nuevo pendiente académico.
    - *Criterio:* el formulario guarda una tarea válida y la lista principal la muestra.
4. Como estudiante, quiero editar una tarea para actualizar su prioridad, texto o estado.
    - *Criterio:* los cambios guardados aparecen reflejados tanto en la lista como en el detalle.
5. Como estudiante, quiero eliminar una tarea terminada para mantener limpio mi backlog.
    - *Criterio:* después de confirmar la acción, la tarea desaparece de la lista.

### Modelo de datos

`Task`: `id` (entero único), `title` (texto), `description` (texto), `priority` (`Alta`, `Media` o `Baja`), `isCompleted` (booleano), `userId` (entero que identifica al usuario propietario).

### Requisitos no funcionales

- La navegación utiliza textos comprensibles y rutas declarativas por `id`.
- Un `id` inexistente muestra el mensaje `"No se encontró esta tarea."` en vez de cerrar la app.

---

## Registro de avances por sesión

### Estados asíncronos y pruebas realizadas (Sesión 8)

La pantalla `TaskListScreen` y `TasksViewModel` gestionan cuatro estados explícitos sin bloquear la interfaz:
- **Carga (`isLoading == true`):** Observado al iniciar y al actualizar con limitación de red (*Slow 3G* en DevTools), mostrando `CircularProgressIndicator`.
- **Éxito (`tasks.isNotEmpty`):** Con conexión activa y `userId = 2`, se muestran las tareas remotas y cada tarjeta navega a `TaskDetailScreen`.
- **Vacío (`isEmpty == true`):** Probado cambiando temporalmente `TaskApiService.userId` a `9999` (HTTP 200 con `[]`), mostrando el mensaje vacío y **Actualizar**.
- **Error y reintento (`errorMessage != null`):** Probado en modo *Offline* y recuperando la lista con **Reintentar** al reactivar la conexión.

### Formulario y validación de tareas (Sesión 9)

- **Ruta:** `/new`, abierta mediante `FloatingActionButton.extended` en `TaskListScreen`.
- **Campos y validaciones:** `Título` (obligatorio, mínimo 3 caracteres), `Descripción` (opcional, máximo 200 caracteres), `Prioridad` (`Alta`, `Media`, `Baja`) y `Fecha límite` opcional con `showDatePicker`.
- **Retorno:** Al validar devuelve un `TaskDraft` y muestra `SnackBar`; **Cancelar** regresa sin mostrar mensaje.

### Operaciones CRUD remotas (Sesión 10)

- **Crear (`POST /todos`):** Valida el formulario, ejecuta `TasksViewModel.createTask` y agrega la tarea confirmada (`SnackBar: Tarea creada`).
- **Editar (`PATCH /todos/:id`):** En `TaskDetailScreen`, **Editar título** abre un `AlertDialog`, valida mínimo 3 caracteres y envía `title` y `completed` (`SnackBar: Tarea actualizada`).
- **Eliminar (`DELETE /todos/:id`):** Solicita confirmación con `AlertDialog` antes de eliminar y regresar a `TaskListScreen`.

### Manejo de errores y resiliencia (Sesión 11)

- **Excepción de dominio (`lib/core/task_failure.dart`):** `TaskFailure` expone mensajes comprensibles al usuario mientras los detalles técnicos se registran con `debugPrint`.
- **Traducción en `RemoteTaskRepository`:** Distingue tiempo agotado (*"El servidor tardó demasiado."*), error HTTP 4xx/5xx (*"La API respondió con HTTP <código>."*), fallo de red (*"Revisa tu conexión a internet."*) y `FormatException` (*"La API devolvió datos inesperados."*).
- **Control de envíos repetidos (`isSaving`):** Deshabilita **Guardar** y las acciones de escritura durante la petición, restaurando `isSaving = false` en `finally`.

### Pruebas automatizadas (Sesión 12)

- Cobertura en memoria sin red mediante `FakeTaskRepository` para `Task.fromJson`, estados de `TasksViewModel`, validación de formulario y estados de `TaskListScreen`.

### Preferencias y persistencia ligera (Sesión 13)

- `UserPreferences` (`SharedPreferencesAsync`, clave `user_name`, valor por defecto `'Estudiante'`) conectado a `/settings` y reflejado en el encabezado `Mis tareas · <nombre>`.

### Búsqueda, filtros y accesibilidad básica (Sesión 14)

- **Lista derivada (`visibleTasks`):** Filtra por título sin distinguir mayúsculas (`query`) y por estado pendiente (`onlyPending`) sin alterar `_tasks`.
- **Controles (`TaskSearchControls`):** Conserva el foco con `TextEditingController`, incluye **Solo pendientes**, **Limpiar filtros** y el estado de cero coincidencias (*"No hay resultados para estos filtros."*).
- **Accesibilidad básica:** `tooltip` en todos los botones de icono y estado comunicado con `semanticLabel` y texto (`Completada` / `Pendiente`).