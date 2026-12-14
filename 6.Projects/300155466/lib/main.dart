import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool darkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Task Manager',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: darkMode
            ? Brightness.dark
            : Brightness.light,
      ),
      home: TaskPage(
        darkMode: darkMode,
        onThemeChanged: () {
          setState(() => darkMode = !darkMode);
        },
      ),
    );
  }
}

class Task {
  String title;
  String category;
  String priority;
  bool done;

  Task({
    required this.title,
    required this.category,
    required this.priority,
    this.done = false,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'category': category,
        'priority': priority,
        'done': done,
      };

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      title: json['title'],
      category: json['category'],
      priority: json['priority'],
      done: json['done'],
    );
  }
}

class TaskPage extends StatefulWidget {
  final bool darkMode;
  final VoidCallback onThemeChanged;

  const TaskPage({
    super.key,
    required this.darkMode,
    required this.onThemeChanged,
  });

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  List<Task> tasks = [];
  bool loading = true;
  String filter = 'Toutes';

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('tasks');

    if (!mounted) return;

    setState(() {
      if (data != null) {
        tasks = (jsonDecode(data) as List)
            .map((e) => Task.fromJson(
                Map<String, dynamic>.from(e)))
            .toList();
      }
      loading = false;
    });
  }

  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'tasks',
      jsonEncode(tasks.map((t) => t.toJson()).toList()),
    );
  }

  Future<void> showTaskDialog([Task? task]) async {
    String title = task?.title ?? '';
    String category = task?.category ?? 'Études';
    String priority = task?.priority ?? 'Normale';

    final result = await showDialog<Task>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text(
            task == null
                ? 'Nouvelle tâche'
                : 'Modifier la tâche',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: title,
                  onChanged: (value) => title = value,
                  decoration: const InputDecoration(
                    labelText: 'Nom de la tâche',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButton<String>(
                  value: category,
                  isExpanded: true,
                  items: ['Études', 'Travail', 'Personnel']
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(c),
                          ))
                      .toList(),
                  onChanged: (v) {
                    update(() => category = v!);
                  },
                ),
                DropdownButton<String>(
                  value: priority,
                  isExpanded: true,
                  items: ['Faible', 'Normale', 'Urgente']
                      .map((p) => DropdownMenuItem(
                            value: p,
                            child: Text(p),
                          ))
                      .toList(),
                  onChanged: (v) {
                    update(() => priority = v!);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                if (title.trim().isEmpty) return;

                Navigator.pop(
                  context,
                  Task(
                    title: title.trim(),
                    category: category,
                    priority: priority,
                    done: task?.done ?? false,
                  ),
                );
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      if (task == null) {
        tasks.add(result);
      } else {
        tasks[tasks.indexOf(task)] = result;
      }
    });

    await saveTasks();
  }

  @override
  Widget build(BuildContext context) {
    final completed = tasks.where((t) => t.done).length;

    final progress =
        tasks.isEmpty ? 0.0 : completed / tasks.length;

    final visibleTasks = tasks.where((t) {
      if (filter == 'Terminées') return t.done;
      if (filter == 'En cours') return !t.done;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Manager'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              widget.darkMode
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: widget.onThemeChanged,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: loading ? null : () => showTaskDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle tâche'),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 800,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Mon espace personnel',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Organisez vos tâches quotidiennes',
                      ),
                      const SizedBox(height: 16),
                      Card(
                        color: Colors.indigo,
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Ma progression',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '${(progress * 100).round()} %',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              LinearProgressIndicator(
                                value: progress,
                                color: Colors.greenAccent,
                                backgroundColor: Colors.white24,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '$completed / ${tasks.length} tâches terminées',
                                style: const TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 8,
                        children: [
                          'Toutes',
                          'En cours',
                          'Terminées',
                        ].map((f) {
                          return ChoiceChip(
                            label: Text(f),
                            selected: filter == f,
                            onSelected: (_) {
                              setState(() => filter = f);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: visibleTasks.isEmpty
                            ? const Center(
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.task_alt,
                                      size: 70,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 15),
                                    Text('Aucune tâche'),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.only(
                                  bottom: 80,
                                ),
                                itemCount: visibleTasks.length,
                                itemBuilder: (context, index) {
                                  final task = visibleTasks[index];

                                  return Card(
                                    child: ListTile(
                                      leading: Checkbox(
                                        value: task.done,
                                        onChanged: (v) {
                                          setState(() {
                                            task.done = v!;
                                          });
                                          saveTasks();
                                        },
                                      ),
                                      title: Text(
                                        task.title,
                                        style: TextStyle(
                                          decoration: task.done
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      ),
                                      subtitle: Text(
                                        '${task.category} • ${task.priority}',
                                        style: TextStyle(
                                          color: task.priority == 'Urgente'
                                              ? Colors.red
                                              : null,
                                        ),
                                      ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(
                                              Icons.edit,
                                            ),
                                            onPressed: () =>
                                                showTaskDialog(task),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.red,
                                            ),
                                            onPressed: () {
                                              setState(() {
                                                tasks.remove(task);
                                              });
                                              saveTasks();
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                      const Center(
                        child: Text(
                          'Projet INF1085 - Hana Rekhila',
                          style: TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}