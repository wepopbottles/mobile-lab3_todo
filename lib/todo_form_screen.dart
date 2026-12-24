import 'package:flutter/material.dart';

import 'todo.dart';

class TodoFormScreen extends StatefulWidget {
  final Todo? todo;

  const TodoFormScreen({super.key, this.todo});

  @override
  State<TodoFormScreen> createState() => _TodoFormScreenState();
}

class _TodoFormScreenState extends State<TodoFormScreen> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  DateTime? dueDate;

  @override
  void initState() {
    super.initState();
    final todo = widget.todo;
    if (todo != null) {
      titleController.text = todo.title;
      descriptionController.text = todo.description;
      dueDate = todo.dueDate;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> selectDate() async {
    final now = DateTime.now();
    final initialDate = dueDate ?? now;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: initialDate.isBefore(now) ? initialDate : now,
      lastDate: DateTime(2035),
    );

    if (mounted && picked != null) {
      setState(() {
        dueDate = picked;
      });
    }
  }

  void saveTodo() {
    if (!formKey.currentState!.validate()) return;

    final todo = Todo(
      id: widget.todo?.id ?? DateTime.now().millisecondsSinceEpoch,
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      createdAt: widget.todo?.createdAt,
      dueDate: dueDate,
      isCompleted: widget.todo?.isCompleted ?? false,
      isFavorite: widget.todo?.isFavorite ?? false,
    );

    Navigator.pop(context, todo);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.todo != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Редактирование задачи' : 'Новая задача'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Название задачи',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Введите название задачи';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Описание',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      dueDate == null
                          ? 'Срок не выбран'
                          : 'Срок: ${formatDate(dueDate!)}',
                    ),
                  ),
                  TextButton(
                    onPressed: selectDate,
                    child: const Text('Выбрать дату'),
                  ),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: saveTodo,
                  child: const Text('Сохранить'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
