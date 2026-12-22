import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../l10n/gen/app_localizations.dart';
import '../providers/challenge_provider.dart';
import '../providers/habit_provider.dart';
import '../providers/plan_provider.dart';
import '../widgets/add_plan_item_sheet.dart';
import '../widgets/day_marker_ring.dart';
import '../widgets/plan_item_tile.dart';
import 'settings_screen.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  DateTime _selectedDate = DateTime.now();
  DateTime _focusedMonth = DateTime.now();
  bool _followingToday = true;
  Timer? _midnightCheckTimer;

  /// Drives how much of the calendar is revealed: 0 = hidden, 1 = fully open.
  /// Set directly while dragging so the sheet tracks the finger, then animated
  /// to a resting position on release.
  late final AnimationController _revealController;
  final _calendarKey = GlobalKey();
  double _calendarHeight = 340; // fallback until the real height is measured

  bool get _monthViewOpen => _revealController.value > 0.5;

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool get _isToday => _isSameDay(_selectedDate, DateTime.now());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _midnightCheckTimer =
        Timer.periodic(const Duration(minutes: 1), (_) => _syncToToday());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _revealController.dispose();
    _midnightCheckTimer?.cancel();
    super.dispose();
  }

  /// The calendar is always laid out at full height (just clipped), so its real
  /// height can be read once and used to map finger movement to progress.
  void _measureCalendar() {
    final size = _calendarKey.currentContext?.size;
    if (size == null || size.height <= 0) return;
    if ((size.height - _calendarHeight).abs() > 1) {
      setState(() => _calendarHeight = size.height);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _syncToToday();
  }

  void _syncToToday() {
    if (!_followingToday) return;
    final now = DateTime.now();
    if (!_isSameDay(_selectedDate, now) && mounted) {
      setState(() => _selectedDate = now);
    }
  }

  void _goToDate(DateTime date) {
    setState(() {
      _selectedDate = date;
      _focusedMonth = date;
      _followingToday = _isSameDay(date, DateTime.now());
    });
  }

  void _onDragUpdate(DragUpdateDetails details) {
    // Dragging down (positive dy) reveals more of the calendar.
    _revealController.value =
        (_revealController.value + details.delta.dy / _calendarHeight)
            .clamp(0.0, 1.0);
  }

  void _onDragEnd(DragEndDetails details) {
    // Normalise the throw speed into controller units per second so a flick
    // settles in the direction it was thrown, regardless of calendar height.
    final normalizedVelocity =
        (details.primaryVelocity ?? 0) / _calendarHeight;
    if (normalizedVelocity.abs() >= 0.6) {
      _revealController.fling(velocity: normalizedVelocity);
    } else {
      // Slow release: settle to whichever end is closer.
      _revealController.fling(velocity: _revealController.value > 0.5 ? 1 : -1);
    }
  }

  void _toggleCalendar() {
    _revealController.fling(velocity: _monthViewOpen ? -1 : 1);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final planProvider = context.watch<PlanProvider>();
    final habitProvider = context.watch<HabitProvider>();
    final challengeProvider = context.watch<ChallengeProvider>();
    final items = planProvider.forDate(_selectedDate);
    final habitsToday = habitProvider.habitsForDate(_selectedDate);
    final challengeTasksToday = challengeProvider.tasksForDate(_selectedDate);

    final totalCount =
        items.length + habitsToday.length + challengeTasksToday.length;
    final doneCount = items.where((i) => i.isDone).length +
        habitsToday
            .where((h) => habitProvider.isDone(h.id, _selectedDate))
            .length +
        challengeTasksToday
            .where((ct) => challengeProvider.isTaskDone(ct.task.id, _selectedDate))
            .length;

    WidgetsBinding.instance.addPostFrameCallback((_) => _measureCalendar());

    return Scaffold(
      appBar: AppBar(
        title: Text(t.navSchedule),
        actions: [
          if (!_isToday)
            TextButton(
              onPressed: () => _goToDate(DateTime.now()),
              child: Text(t.todayButton),
            ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragUpdate: _onDragUpdate,
            onVerticalDragEnd: _onDragEnd,
            child: Column(
              children: [
                _DayNavHeader(
                  selectedDate: _selectedDate,
                  locale: locale,
                  doneCount: doneCount,
                  totalCount: totalCount,
                  onPrev: () =>
                      _goToDate(_selectedDate.subtract(const Duration(days: 1))),
                  onNext: () =>
                      _goToDate(_selectedDate.add(const Duration(days: 1))),
                ),
                // The calendar is always built at full height and simply
                // clipped, so the reveal can track the finger continuously.
                ClipRect(
                  child: AnimatedBuilder(
                    animation: _revealController,
                    builder: (context, child) => Align(
                      alignment: Alignment.topCenter,
                      heightFactor: _revealController.value,
                      child: Opacity(
                        opacity: _revealController.value.clamp(0.0, 1.0),
                        child: child,
                      ),
                    ),
                    child: KeyedSubtree(
                      key: _calendarKey,
                      child: TableCalendar<dynamic>(
                        locale: locale,
                        firstDay: DateTime.utc(2020, 1, 1),
                        lastDay: DateTime.utc(2035, 12, 31),
                        focusedDay: _focusedMonth,
                        selectedDayPredicate: (day) =>
                            isSameDay(_selectedDate, day),
                        onDaySelected: (selected, focused) {
                          setState(() {
                            _selectedDate = selected;
                            _focusedMonth = focused;
                            _followingToday =
                                _isSameDay(selected, DateTime.now());
                          });
                        },
                        onPageChanged: (focused) => _focusedMonth = focused,
                        eventLoader: (day) => planProvider.forDate(day),
                        // Compact rows so the agenda underneath stays visible
                        // while the month view is open.
                        rowHeight: 40,
                        daysOfWeekHeight: 18,
                        calendarBuilders: CalendarBuilders(
                          markerBuilder: (context, day, events) {
                            final colors =
                                events.map((e) => colorForType(e.type)).toList();
                            if (colors.isEmpty) return null;
                            return DayMarkerRing(colors: colors);
                          },
                        ),
                        calendarStyle: CalendarStyle(
                          // Centre the ring on the day number and let the
                          // outer dots sit right at the cell edge.
                          markersAlignment: Alignment.center,
                          canMarkersOverflow: true,
                          todayDecoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.35),
                            shape: BoxShape.circle,
                          ),
                          selectedDecoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        headerStyle: const HeaderStyle(
                          formatButtonVisible: false,
                          titleCentered: true,
                          headerPadding: EdgeInsets.symmetric(vertical: 4),
                        ),
                      ),
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _revealController,
                  builder: (context, _) => _DragHandle(
                    progress: _revealController.value,
                    onTap: _toggleCalendar,
                  ),
                ),
              ],
            ),
          ),
          if (totalCount > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: doneCount / totalCount,
                  minHeight: 6,
                ),
              ),
            ),
          const Divider(height: 1),
          Expanded(
            child: totalCount == 0
                ? Center(child: Text(t.nothingPlannedToday))
                : ListView(
                    padding: const EdgeInsets.only(top: 8, bottom: 80),
                    children: [
                      ...items.map((item) => PlanItemTile(item: item)),
                      if (habitsToday.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                          child: Text(t.habitsSectionLabel,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        ...habitsToday.map((h) {
                          final done = habitProvider.isDone(h.id, _selectedDate);
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    Colors.purple.withValues(alpha: 0.15),
                                child: const Icon(Icons.repeat, color: Colors.purple),
                              ),
                              title: Text(
                                h.name,
                                style: TextStyle(
                                  decoration:
                                      done ? TextDecoration.lineThrough : null,
                                  color: done ? Colors.grey : null,
                                ),
                              ),
                              subtitle: h.reminderTime != null
                                  ? Text(h.reminderTime!)
                                  : null,
                              trailing: Checkbox(
                                value: done,
                                onChanged: (_) => habitProvider
                                    .toggleHabitDone(h.id, _selectedDate),
                              ),
                            ),
                          );
                        }),
                      ],
                      if (challengeTasksToday.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                          child: Text(t.navChallenges,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        ...challengeTasksToday.map((ct) {
                          final done =
                              challengeProvider.isTaskDone(ct.task.id, _selectedDate);
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    Colors.deepPurple.withValues(alpha: 0.15),
                                child: const Icon(Icons.emoji_events_outlined,
                                    color: Colors.deepPurple),
                              ),
                              title: Text(
                                ct.task.title,
                                style: TextStyle(
                                  decoration:
                                      done ? TextDecoration.lineThrough : null,
                                  color: done ? Colors.grey : null,
                                ),
                              ),
                              subtitle: Text(
                                ct.task.hasTime && ct.task.time != null
                                    ? '${ct.challenge.name} • ${ct.task.time}'
                                    : ct.challenge.name,
                              ),
                              trailing: Checkbox(
                                value: done,
                                onChanged: (_) => challengeProvider
                                    .toggleTaskDone(ct.task.id, _selectedDate),
                              ),
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => AddPlanItemSheet(date: _selectedDate),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// Pill that hints the header can be dragged; the chevron rotates in step with
/// the drag so the control feels attached to the finger.
class _DragHandle extends StatelessWidget {
  final double progress;
  final VoidCallback onTap;
  const _DragHandle({required this.progress, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(top: 2, bottom: 6),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 2),
            Transform.rotate(
              angle: progress * 3.14159,
              child: Icon(
                Icons.keyboard_arrow_down,
                size: 16,
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayNavHeader extends StatelessWidget {
  final DateTime selectedDate;
  final String locale;
  final int doneCount;
  final int totalCount;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const _DayNavHeader({
    required this.selectedDate,
    required this.locale,
    required this.doneCount,
    required this.totalCount,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final dateLabel = (locale == 'ar'
            ? DateFormat('EEEE، d MMMM yyyy', locale)
            : DateFormat.yMMMMEEEEd(locale))
        .format(selectedDate);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(icon: const Icon(Icons.chevron_left), onPressed: onPrev),
          Column(
            children: [
              Text(dateLabel, style: Theme.of(context).textTheme.titleMedium),
              if (totalCount > 0)
                Text(t.doneOfTotal(doneCount, totalCount),
                    style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          IconButton(icon: const Icon(Icons.chevron_right), onPressed: onNext),
        ],
      ),
    );
  }
}
