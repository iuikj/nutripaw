import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_api/mobile_api.dart';

final calendarExportServiceProvider = Provider<CalendarExportService>(
  (ref) => const Add2CalendarExportService(),
);

abstract class CalendarExportService {
  Future<void> exportTodos({
    required List<TodoItem> todos,
    required DateTime date,
    Pet? pet,
  });
}

class Add2CalendarExportService implements CalendarExportService {
  const Add2CalendarExportService();

  @override
  Future<void> exportTodos({
    required List<TodoItem> todos,
    required DateTime date,
    Pet? pet,
  }) async {
    for (final todo in todos) {
      await Add2Calendar.addEvent2Cal(_eventFor(todo, date, pet));
    }
  }

  Event _eventFor(TodoItem todo, DateTime date, Pet? pet) {
    final start = _startDate(todo, date);
    return Event(
      title: todo.title,
      description: [
        if (todo.description?.isNotEmpty == true) todo.description,
        if (pet != null) '宠物：${pet.name}',
        '分类：${todo.category}',
        '优先级：${todo.priority}',
      ].whereType<String>().join('\n'),
      startDate: start,
      endDate: todo.isAllDay ? start : start.add(const Duration(minutes: 30)),
      allDay: todo.isAllDay,
    );
  }

  DateTime _startDate(TodoItem todo, DateTime date) {
    final time = todo.dueTime;
    if (time == null || time.isEmpty) {
      return DateTime(date.year, date.month, date.day);
    }
    final parts = time.split(':');
    final hour = int.tryParse(parts.first) ?? 9;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }
}
