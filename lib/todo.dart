class Todo {
  final int id;
  String title;
  String description;
  final DateTime createdAt;
  DateTime? dueDate;
  bool isCompleted;
  bool isFavorite;

  Todo({
    required this.id,
    required this.title,
    this.description = '',
    DateTime? createdAt,
    this.dueDate,
    this.isCompleted = false,
    this.isFavorite = false,
  }) : createdAt = createdAt ?? DateTime.now();
}

String formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day.$month.${date.year}';
}