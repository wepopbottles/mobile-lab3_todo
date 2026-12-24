import 'package:flutter/material.dart';

import 'todo.dart';
import 'todo_form_screen.dart';

enum _TodoFilter {
  all('Все'),
  active('Активные'),
  completed('Выполненные');

  const _TodoFilter(this.label);

  final String label;
}

enum _TodoSort {
  date('По дате'),
  title('По названию');

  const _TodoSort(this.label);

  final String label;
}

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final tasks = <Todo>[];

  _TodoFilter filter = _TodoFilter.all;
  String searchQuery = '';
  _TodoSort sortBy = _TodoSort.date;
  List<Todo> getVisibleTodos() {
    final query = searchQuery.toLowerCase();
    final visible = <Todo>[];
    for (final todo in tasks) {
      if (filter == _TodoFilter.active && todo.isCompleted) continue;
      if (filter == _TodoFilter.completed && !todo.isCompleted) continue;
      if (todo.title.toLowerCase().contains(query)) {
        visible.add(todo);
      }
    }

    visible.sort(compareTodos);
    return visible;
  }

  int compareTodos(Todo a, Todo b) {
    if (a.isFavorite != b.isFavorite) {
      return a.isFavorite ? -1 : 1;
    }

    return switch (sortBy) {
      _TodoSort.title => a.title.compareTo(b.title),
      _TodoSort.date => b.createdAt.compareTo(a.createdAt),
    };
  }

  Future<void> openForm([Todo? todo]) async {
    final result = await Navigator.push<Todo>(
      context,
      MaterialPageRoute(builder: (context) => TodoFormScreen(todo: todo)),
    );

    if (!mounted || result == null) return;

    setState(() {
      if (todo == null) {
        tasks.add(result);
      } else {
        final index = tasks.indexWhere((item) => item.id == result.id);
        if (index >= 0) tasks[index] = result;
      }
    });
  }

  void deleteTodo(int id) {
    setState(() {
      tasks.removeWhere((todo) => todo.id == id);
    });
  }

  void toggleFavorite(Todo todo) {
    setState(() {
      todo.isFavorite = !todo.isFavorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    final todos = getVisibleTodos();

    return Scaffold(
      appBar: AppBar(title: const Text('Мои задачи'), centerTitle: true),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Поиск задач...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final option in _TodoFilter.values) filterButton(option),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Text('Сортировка:'),
                const SizedBox(width: 12),
                DropdownButton<_TodoSort>(
                  value: sortBy,
                  items: [
                    for (final option in _TodoSort.values)
                      DropdownMenuItem(
                        value: option,
                        child: Text(option.label),
                      ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      sortBy = value;
                    });
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: todos.isEmpty
                ? const Center(child: Text('Задач пока нет'))
                : ListView.builder(
                    itemCount: todos.length,
                    itemBuilder: (context, index) {
                      return todoCard(todos[index]);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget todoCard(Todo todo) {
    return ListTile(
      leading: Checkbox(
        value: todo.isCompleted,
        onChanged: (value) {
          setState(() {
            todo.isCompleted = !todo.isCompleted;
          });
        },
      ),
      title: Text(
        todo.title,
        style: TextStyle(
          decoration: todo.isCompleted
              ? TextDecoration.lineThrough
              : TextDecoration.none,
          color: todo.isCompleted ? Colors.grey : null,
        ),
      ),
      subtitle: Text('Создана: ${formatDate(todo.createdAt)}'),
      onTap: () => openForm(todo),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(
              todo.isFavorite ? Icons.star : Icons.star_border,
              color: todo.isFavorite ? Colors.amber : Colors.grey,
            ),
            onPressed: () => toggleFavorite(todo),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => deleteTodo(todo.id),
          ),
        ],
      ),
    );
  }

  Widget filterButton(_TodoFilter option) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(option.label),
        selected: filter == option,
        onSelected: (selected) {
          setState(() {
            filter = option;
          });
        },
      ),
    );
  }
}
