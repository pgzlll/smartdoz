import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/conflict_result.dart';
import '../../domain/entities/reminder.dart';
import '../../services/ai/conflict_detection_service.dart';
import 'bloc/reminder_bloc.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.uid});
  final String uid;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadDay(_selectedDay);
  }

  void _loadDay(DateTime day) {
    context.read<ReminderBloc>().add(
          ReminderDaySelected(uid: widget.uid, day: day),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Takvim')),
      body: Column(
        children: [
          // ── Gün Seçici ─────────────────────────────────────────────────────
          _DaySelector(
            selectedDay: _selectedDay,
            onDaySelected: (day) {
              setState(() => _selectedDay = day);
              _loadDay(day);
            },
          ),
          const Divider(height: 1),

          // ── Reminder Listesi ───────────────────────────────────────────────
          Expanded(
            child: BlocConsumer<ReminderBloc, ReminderState>(
              listener: (context, state) {
                if (state is ReminderActionSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
                if (state is ReminderError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor:
                          Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is ReminderLoading || state is ReminderInitial) {
                  return const Center(child: CircularProgressIndicator());
                }

                final reminders = switch (state) {
                  ReminderLoaded(:final reminders) => reminders,
                  _ => <Reminder>[],
                };

                if (reminders.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outline,
                            size: 64, color: Colors.grey),
                        SizedBox(height: 12),
                        Text('Bu gün için hatırlatıcı yok.'),
                      ],
                    ),
                  );
                }

                final conflicts = ConflictDetectionService.instance
                    .detect(reminders);

                return Column(
                  children: [
                    if (conflicts.isNotEmpty)
                      _ConflictBanner(conflicts: conflicts),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: reminders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, i) =>
                            _ReminderTile(reminder: reminders[i]),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Gün Seçici Widget ────────────────────────────────────────────────────────

class _DaySelector extends StatelessWidget {
  const _DaySelector({
    required this.selectedDay,
    required this.onDaySelected,
  });

  final DateTime selectedDay;
  final ValueChanged<DateTime> onDaySelected;

  @override
  Widget build(BuildContext context) {
    final days = List.generate(7, (i) {
      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day)
          .add(Duration(days: i - 3));
    });

    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: days.length,
        itemBuilder: (context, i) {
          final day = days[i];
          final isSelected = day.day == selectedDay.day &&
              day.month == selectedDay.month &&
              day.year == selectedDay.year;
          final isToday = day.day == DateTime.now().day &&
              day.month == DateTime.now().month;

          return GestureDetector(
            onTap: () => onDaySelected(day),
            child: Container(
              width: 52,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : isToday
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _weekday(day.weekday),
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected ? Colors.white : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${day.day}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : null,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _weekday(int w) {
    const days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    return days[w - 1];
  }
}

// ── Reminder Tile ────────────────────────────────────────────────────────────

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({required this.reminder});
  final Reminder reminder;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Durum ikonu
            _StatusIcon(status: reminder.status),
            const SizedBox(width: 12),

            // Bilgi
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reminder.medicationName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('${reminder.dosage}  •  '
                      '${_formatTime(reminder.plannedAt)}'),
                  if (reminder.status == ReminderStatus.snoozed &&
                      reminder.snoozedUntil != null)
                    Text(
                      'Ertelendi: ${_formatTime(reminder.snoozedUntil!)}',
                      style: const TextStyle(
                          color: Colors.orange, fontSize: 12),
                    ),
                ],
              ),
            ),

            // Aksiyon butonları — sadece aksiyon alınabilir durumlarda
            if (reminder.status == ReminderStatus.pending ||
                reminder.status == ReminderStatus.notified ||
                reminder.status == ReminderStatus.snoozed)
              _ActionButtons(reminder: reminder),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.status});
  final ReminderStatus status;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (status) {
      ReminderStatus.pending => (Icons.schedule, Colors.grey),
      ReminderStatus.notified => (Icons.notifications_active, Colors.blue),
      ReminderStatus.acked => (Icons.check_circle, Colors.green),
      ReminderStatus.snoozed => (Icons.snooze, Colors.orange),
      ReminderStatus.missed => (Icons.cancel, Colors.red),
    };
    return Icon(icon, color: color, size: 32);
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({required this.reminder});
  final Reminder reminder;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Aldım
        IconButton(
          icon: const Icon(Icons.check_circle_outline, color: Colors.green),
          tooltip: 'Aldım',
          onPressed: () => context
              .read<ReminderBloc>()
              .add(ReminderAcknowledged(
                reminderId: reminder.id,
                medId: reminder.medId,
              )),
        ),
        // Ertele
        IconButton(
          icon: const Icon(Icons.snooze, color: Colors.orange),
          tooltip: 'Ertele (10 dk)',
          onPressed: () => context.read<ReminderBloc>().add(
                ReminderSnoozed(reminderId: reminder.id),
              ),
        ),
      ],
    );
  }
}

// ── Çakışma Uyarı Banner'ı ───────────────────────────────────────────────────

class _ConflictBanner extends StatelessWidget {
  const _ConflictBanner({required this.conflicts});
  final List<ConflictResult> conflicts;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade400),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded,
                  color: Colors.orange.shade900, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${conflicts.length} Zaman Çakışması Tespit Edildi',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade900,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...conflicts.map(
            (c) => Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                '• ${c.medNameA} — ${c.medNameB}  (${c.timeDiffMinutes} dk arayla)',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.orange.shade900,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Bu ilaçlar birbirine yakın zamanlarda alınmak üzere zamanlanmış. '
            'Lütfen ilaç etkileşim kontrolü yapın.',
            style: TextStyle(
              fontSize: 11,
              color: Colors.orange.shade800,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}