import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/user_preferences.dart';
import 'task_form_screen.dart';
import 'task_search_controls.dart';
import 'tasks_view_model.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key, this.preferences});

  final UserPreferences? preferences;

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  String? _userName;

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final preferences = widget.preferences;
    if (preferences == null) return;
    try {
      final name = await preferences.readName();
      if (!mounted) return;
      setState(() => _userName = name);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _userName == null ? 'Mis tareas' : 'Mis tareas · $_userName',
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar tareas',
            onPressed: viewModel.isLoading || viewModel.isSaving
                ? null
                : () => context.read<TasksViewModel>().loadTasks(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Configuración',
            onPressed: () async {
              await context.push('/settings');
              if (mounted) {
                await _loadUserName();
              }
            },
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: _buildBody(context, viewModel),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: viewModel.isSaving
            ? null
            : () async {
                final draft = await context.push<TaskDraft>('/new');
                if (!context.mounted || draft == null) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Tarea creada')));
              },
        icon: const Icon(Icons.add),
        label: const Text('Nueva tarea'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, TasksViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Cargando tareas desde el servidor...'),
          ],
        ),
      );
    }

    if (viewModel.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48),
              const SizedBox(height: 12),
              Text(viewModel.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.read<TasksViewModel>().loadTasks(),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (viewModel.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.inbox_outlined, size: 48),
              const SizedBox(height: 12),
              const Text(
                'Todavía no hay tareas registradas para este usuario.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.read<TasksViewModel>().loadTasks(),
                child: const Text('Actualizar'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        const TaskSearchControls(),
        if (viewModel.visibleTasks.isEmpty)
          const Expanded(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No hay resultados para estos filtros.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          )
        else
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => context.read<TasksViewModel>().loadTasks(),
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                itemCount: viewModel.visibleTasks.length,
                itemBuilder: (context, index) {
                  final task = viewModel.visibleTasks[index];
                  return Card(
                    child: ListTile(
                      leading: Icon(
                        task.isCompleted
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        semanticLabel: task.isCompleted
                            ? 'Tarea completada'
                            : 'Tarea pendiente',
                      ),
                      title: Text(task.title),
                      subtitle: Text(
                        'Prioridad: ${task.priority} · ${task.isCompleted ? 'Completada' : 'Pendiente'}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/task/${task.id}'),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
