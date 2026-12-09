# TaskFlow
Aplicación Android de gestión de tareas académicas desarrollada en Flutter.

## Datos del Estudiante
* **Estudiante:** David Israel Chávez García
* **Proyecto:** TaskFlow


## Alcance de TaskFlow
Problema: necesito organizar actividades académicas y de desarrollo de software para saber cuáles siguen pendientes en la semana.
Usuario objetivo: estudiante universitario que planifica entregas semanales y prácticas de programación.


### Historias de usuario y criterios de aceptación
1. Como estudiante, quiero listar mis tareas para ver qué actividades debo realizar.
   Criterio: la lista muestra título, prioridad y estado visual de cada tarea.
2. Como estudiante, quiero abrir una tarea para leer su descripción completa y el usuario asignado.
   Criterio: al tocar una tarjeta aparece la pantalla de detalle con descripción, prioridad, estado y usuario de la tarea elegida.
3. Como estudiante, quiero crear una tarea para registrar un nuevo pendiente académico.
   Criterio: el formulario guarda una tarea válida y la lista principal la muestra.
4. Como estudiante, quiero editar una tarea para actualizar su prioridad, texto o estado.
   Criterio: los cambios guardados aparecen reflejados tanto en la lista como en el detalle.
5. Como estudiante, quiero eliminar una tarea terminada para mantener limpio mi backlog.
   Criterio: después de confirmar la acción, la tarea desaparece de la lista.


### Modelo de datos
Task: id (entero único), title (texto), description (texto), priority (Alta, Media o Baja), isCompleted (verdadero/falso), userId (entero que identifica al usuario propietario).


### Pantallas previstas
Lista: tarjetas de tareas con título, prioridad, icono de estado y acción para navegar o crear.
Detalle: información completa de la tarea seleccionada (incluyendo userId) y futuras acciones de editar o eliminar.
Formulario: campos validados de título, descripción y selector de prioridad.


### Requisitos no funcionales
La navegación debe tener textos comprensibles y rutas declarativas por id.
Un id inexistente debe mostrar el mensaje "No se encontró esta tarea." en vez de cerrar la app.


### Contrato de API que necesitaremos
GET /tasks          listar tareas
GET /tasks/:id      consultar detalle
POST /tasks         crear tarea
PATCH /tasks/:id    actualizar tarea
DELETE /tasks/:id   eliminar tarea


## API de tareas
* **URL exacta:** `https://jsonplaceholder.typicode.com/todos?userId=2`
* **Parámetro elegido:** `userId = 2` (configurado en la constante `TaskApiService.userId` para consultar las tareas remotas de ese usuario).
* **Campos recibidos desde la API:** `userId` (entero), `id` (entero), `title` (texto) y `completed` (booleano, mapeado a `isCompleted` en `Task.fromJson`).
* **Valores por defecto asignados por TaskFlow:** Como JSONPlaceholder no devuelve descripción ni prioridad, el modelo completa automáticamente `description` con `'Sin descripción (API)'` y `priority` con `'Sin prioridad (API)'`.
* **Comportamiento del cambio de estado:** Marcar una tarea como completada o pendiente sigue ejecutándose de forma local en memoria mediante `RemoteTaskRepository.save`; al reiniciar la app o volver a consultar la API, los datos regresan a su estado remoto original.


## Estados asíncronos y pruebas realizadas (Sesión 8)
La pantalla `TaskListScreen` y el `TasksViewModel` gestionan cuatro estados explícitos sin bloquear la interfaz:
* **Carga (`isLoading == true`):** Se observó al iniciar la consulta y al presionar el botón de actualizar de la barra superior (`RefreshIndicator` / `Icons.refresh`), utilizando limitación de red (*Slow 3G* en DevTools / emulador) para visualizar el `CircularProgressIndicator` sin añadir retrasos artificiales en el código.
* **Éxito (`tasks.isNotEmpty`):** Con conexión activa y `userId = 2`, se muestran las tareas remotas de JSONPlaceholder y cada tarjeta navega correctamente a `TaskDetailScreen`.
* **Vacío (`isEmpty == true`):** Se cambió temporalmente la constante `TaskApiService.userId` a `9999` y se reinició la app; la API devolvió HTTP 200 con una lista vacía `[]`, mostrando el mensaje de estado vacío y el botón **Actualizar**. Al finalizar la prueba se restauró `userId = 2`.
* **Error y reintento (`errorMessage != null`):** Se desactivó la conexión a internet (modo *Offline* en DevTools / sin red en el emulador) y se presionó el icono de actualizar en el `AppBar`. Se mostró el mensaje de fallo junto al botón **Reintentar**; al reactivar internet y tocar **Reintentar**, la lista se recuperó automáticamente sin reiniciar TaskFlow.


## Formulario y validación de tareas (Sesión 9)
* **Ruta nueva:** `/new`, abierta mediante `FloatingActionButton.extended` en `TaskListScreen`.
* **Campos y validaciones:**
   * `Título`: obligatorio y con mínimo 3 caracteres (mensajes personalizados).
   * `Descripción`: campo opcional multilínea (máximo 200 caracteres).
   * `Prioridad`: selector desplegable con valores `Alta`, `Media` (por defecto) y `Baja`.
   * `Fecha límite`: campo opcional mediante `showDatePicker`, sin exigirlo para guardar y con botón para limpiar la selección.
* **Retorno temporal:** Al validar, `context.pop(draft)` devuelve un objeto `TaskDraft` y muestra un `SnackBar` de confirmación en la lista sin crear aún registros remotos; **Cancelar** regresa sin mostrar mensaje.


## Operaciones CRUD remotas (Sesión 10)
* **Crear (`POST /todos`):** Al validar `TaskFormScreen`, `TaskListScreen` llama a `TasksViewModel.createTask` y agrega la tarea devuelta por el servidor al final de la lista tras confirmar la respuesta (`SnackBar: Tarea creada`).
* **Editar (`PATCH /todos/:id`):** Desde `TaskDetailScreen`, el botón **Editar título** abre un `AlertDialog`, valida mínimo 3 caracteres y envía los campos `title` y `completed` al servidor (`SnackBar: Tarea actualizada`).
* **Eliminar (`DELETE /todos/:id`):** El botón **Eliminar tarea** solicita confirmación mediante `AlertDialog` antes de ejecutar la petición, quitar el elemento de la lista y regresar a `TaskListScreen`.
* **Persistencia simulada de JSONPlaceholder:** La API pública JSONPlaceholder acepta y responde con éxito a `POST`, `PATCH` y `DELETE`, pero **simula las escrituras sin guardarlas realmente en su servidor**. Por esta razón, los cambios se reflejan en memoria dentro de `RemoteTaskRepository`, pero al presionar **Actualizar** o reiniciar TaskFlow vuelven a cargarse los datos originales del servidor.


## Manejo de errores y resiliencia (Sesión 11)
* **Excepción de dominio (`lib/core/task_failure.dart`):** `TaskFailure` encapsula mensajes comprensibles para el usuario mientras los detalles técnicos se registran en consola con `debugPrint`.
* **Traducción en `RemoteTaskRepository`:** Se distinguen explícitamente cuatro fallos:
    * **Tiempo agotado (`connectionTimeout` / `receiveTimeout`):** *"El servidor tardó demasiado."*
    * **Respuesta HTTP de error (`4xx` / `5xx`):** *"La API respondió con HTTP <código>."*
    * **Fallo de red / sin conexión:** *"Revisa tu conexión a internet."*
    * **Datos inesperados (`FormatException`):** *"La API devolvió datos inesperados."*
* **Control de envíos repetidos (`isSaving`):** Al crear, editar o eliminar, `TasksViewModel` activa `isSaving = true` (restaurándolo siempre en `finally`), deshabilitando el botón **Guardar** y las acciones de escritura para evitar solicitudes duplicadas.


## Pruebas automatizadas (Sesión 12)
Todas las pruebas se ejecutan con `flutter test` sin conexión a internet utilizando `test/fake_task_repository.dart`:
* **Modelo JSON (`test/task_model_test.dart`):** Verifica la conversión de `completed` a `isCompleted` y la asignación de valores por defecto para `description` y `priority`.
* **ViewModel (`test/tasks_view_model_test.dart`):** Comprueba el estado vacío al recibir cero tareas y el almacenamiento de `errorMessage` cuando `getTasks()` lanza `TaskFailure`.
* **Widgets (`test/task_widgets_test.dart`):** Valida el mensaje de título obligatorio en `TaskFormScreen`, el estado vacío en `TaskListScreen` y el estado de error con el botón **Reintentar**.


## Preferencias y persistencia ligera (Sesión 13)
* **Almacenamiento local (`lib/core/user_preferences.dart`):** Usa `SharedPreferencesAsync` con la clave `user_name` para guardar y recuperar el nombre mostrado (valor inicial por defecto: `Estudiante`).
* **Pantalla de configuración (`lib/core/settings_screen.dart`):** Accesible desde la ruta `/settings` mediante el icono de engranaje en `TaskListScreen`. Al guardar, el nombre se actualiza también en el encabezado de la lista (`Mis tareas · <nombre>`).
* **Alcance y seguridad:** Este dato es únicamente una **preferencia local no sensible** para personalizar la interfaz; **no representa una sesión autenticada ni almacena contraseñas o tokens**, ya que JSONPlaceholder no requiere autenticación.


## Búsqueda, filtros y accesibilidad básica (Sesión 14)
* **Lista derivada (`TasksViewModel.visibleTasks`):** Filtra por título sin distinguir mayúsculas (`query`) y por estado pendiente (`onlyPending`) sin modificar la lista original `_tasks` ni volver a consultar la API.
* **Controles con estado propio (`lib/features/tasks/presentation/task_search_controls.dart`):** `TaskSearchControls` administra el `TextEditingController` para conservar el foco al escribir, ofrece el interruptor **Solo pendientes** y el botón **Limpiar filtros** para restablecer tanto el campo como la lista completa.
* **Cero coincidencias:** Cuando los filtros no encuentran tareas se muestra *"No hay resultados para estos filtros."*, distinto del estado vacío remoto.
* **Accesibilidad básica:** Todos los botones de solo icono incluyen `tooltip` (`Actualizar tareas`, `Configuración`, `Borrar texto de búsqueda`) y cada tarea comunica su estado mediante icono con `semanticLabel` y texto explícito (`Completada` / `Pendiente`).