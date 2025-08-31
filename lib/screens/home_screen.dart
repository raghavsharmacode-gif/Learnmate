import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/event_item.dart';
import '../services/db_service.dart';
import '../widgets/event_tile.dart';
import 'edit_event_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  final _fmt = DateFormat('yyyy-MM-dd');

  /// Cache: dateKey -> events
  final Map<String, List<EventItem>> _cache = {};

  @override
  void initState() {
    super.initState();
    final firstOfMonth = DateTime(_focusedDay.year, _focusedDay.month, 1);
    _prefetchMonth(firstOfMonth);
  }

  String _keyOf(DateTime d) => _fmt.format(DateTime(d.year, d.month, d.day));

  Future<void> _prefetchMonth(DateTime monthFirstDay) async {
    final start = DateTime(monthFirstDay.year, monthFirstDay.month, 1);
    final end = DateTime(
      monthFirstDay.year,
      monthFirstDay.month + 1,
      0,
    ); // last day
    final startKey = _fmt.format(start);
    final endKey = _fmt.format(end);

    final items = await DbService.I.inRange(startKey, endKey);
    // reset cache entries for the month
    for (int day = 1; day <= end.day; day++) {
      _cache[_fmt.format(DateTime(start.year, start.month, day))] = [];
    }
    for (final e in items) {
      _cache.putIfAbsent(e.dateKey, () => []).add(e);
    }
    if (mounted) setState(() {});
  }

  List<EventItem> _eventsFor(DateTime d) => _cache[_keyOf(d)] ?? const [];

  Future<void> _addOrEdit({EventItem? item}) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditEventScreen(date: _selectedDay, existing: item),
      ),
    );
    if (changed == true) {
      // refresh selected day bucket
      final list = await DbService.I.byDateKey(_keyOf(_selectedDay));
      _cache[_keyOf(_selectedDay)] = list;
      if (mounted) setState(() {});
    }
  }

  Future<void> _delete(EventItem item) async {
    if (item.id == null) return;
    await DbService.I.delete(item.id!);
    final list = await DbService.I.byDateKey(item.dateKey);
    _cache[item.dateKey] = list;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final humanSelected = DateFormat('EEE, d MMM y').format(_selectedDay);

    return Scaffold(
      appBar: AppBar(title: const Text('Learnmate')),
      body: Column(
        children: [
          TableCalendar<EventItem>(
            firstDay: DateTime(2000),
            lastDay: DateTime(2100),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selected, focused) {
              setState(() {
                _selectedDay = selected;
                _focusedDay = focused;
              });
            },
            onPageChanged: (focused) {
              _focusedDay = focused;
              _prefetchMonth(DateTime(focused.year, focused.month, 1));
            },
            eventLoader: (day) => _eventsFor(day),
            calendarStyle: const CalendarStyle(outsideDaysVisible: false),
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              children: [
                Text(
                  humanSelected,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: () => _addOrEdit(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _eventsFor(_selectedDay).isEmpty
                ? const Center(
                    child: Text(
                      'No notes for this day. Tap Add to create one.',
                    ),
                  )
                : ListView.builder(
                    itemCount: _eventsFor(_selectedDay).length,
                    itemBuilder: (c, i) {
                      final item = _eventsFor(_selectedDay)[i];
                      return EventTile(
                        item: item,
                        onTap: () => _addOrEdit(item: item),
                        onDismissed: (_) => _delete(item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
