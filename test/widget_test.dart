import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab3_todo/main.dart';
import 'package:lab3_todo/todo.dart';

Future<void> loadTasks(WidgetTester tester) async {
  await tester.pumpWidget(const TodoApp());

  for (final task in [
    Todo(
      id: 1,
      title: 'Якорь',
      createdAt: DateTime(2026, 1, 1),
      isFavorite: true,
    ),
    Todo(id: 2, title: 'Звонок', createdAt: DateTime(2026, 1, 2)),
    Todo(
      id: 3,
      title: 'Билеты',
      createdAt: DateTime(2026, 1, 3),
      isCompleted: true,
    ),
    Todo(id: 4, title: 'Договор', createdAt: DateTime(2026, 1, 4)),
  ]) {
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pop(task);
    await tester.pumpAndSettle();
  }
}

Iterable<String?> taskTitles(WidgetTester tester) => tester
    .widgetList<ListTile>(find.byType(ListTile))
    .map((tile) => (tile.title as Text).data);

Future<void> choose(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('all completion filters display the expected tasks', (
    tester,
  ) async {
    await loadTasks(tester);
    expect(taskTitles(tester), ['Якорь', 'Договор', 'Билеты', 'Звонок']);

    await choose(tester, 'Активные');
    expect(taskTitles(tester), ['Якорь', 'Договор', 'Звонок']);

    await choose(tester, 'Выполненные');
    expect(taskTitles(tester), ['Билеты']);

    await choose(tester, 'Все');
    expect(taskTitles(tester), ['Якорь', 'Договор', 'Билеты', 'Звонок']);
  });

  testWidgets('both sort options put favorites first and preserve ordering', (
    tester,
  ) async {
    await loadTasks(tester);
    expect(taskTitles(tester), ['Якорь', 'Договор', 'Билеты', 'Звонок']);

    await choose(tester, 'По дате');
    await choose(tester, 'По названию');
    expect(taskTitles(tester), ['Якорь', 'Билеты', 'Договор', 'Звонок']);

    await choose(tester, 'По названию');
    await choose(tester, 'По дате');
    expect(taskTitles(tester), ['Якорь', 'Договор', 'Билеты', 'Звонок']);
  });

  testWidgets('search continues to apply within the selected filter', (
    tester,
  ) async {
    await loadTasks(tester);
    await tester.enterText(find.byType(TextField), 'БИЛ');
    await tester.pumpAndSettle();
    expect(taskTitles(tester), ['Билеты']);

    await choose(tester, 'Активные');
    expect(taskTitles(tester), isEmpty);
    expect(find.text('Задач пока нет'), findsOneWidget);

    await choose(tester, 'Выполненные');
    expect(taskTitles(tester), ['Билеты']);
  });
}
