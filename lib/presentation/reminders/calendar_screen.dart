import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/theme.dart';
import '../../domain/entities/conflict_result.dart';
import '../../domain/entities/reminder.dart';
import '../../services/ai/conflict_detection_service.dart';
import '../widgets/body_below_glass_app_bar.dart';
import '../widgets/lottie_loading.dart';
import '../widgets/smart_doz_app_bar.dart';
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
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const SmartDozAppBar(title: Text('Takvim')),
      body: BodyBelowGlassAppBar(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Row(
                children: [
                  Icon(Icons.event_note_rounded,
                      color: scheme.primary, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _turkishMonthYear(_selectedDay),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: scheme.onSurface,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            _DaySelector(
              selectedDay: _selectedDay,
              onDaySelected: (day) {
                setState(() => _selectedDay = day);
                _loadDay(day);
              },
            ),
            const SizedBox(height: 8),
            Expanded(
              child: BlocConsumer<ReminderBloc, ReminderState>(
                listener: (context, state) {
                  if (state is ReminderLoaded && state.successMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.successMessage!),
                        backgroundColor: const Color(0xFF059669),
                      ),
                    );
                    context
                        .read<ReminderBloc>()
                        .add(const ReminderSnackbarConsumed());
                  }
                  if (state is ReminderLoaded && state.errorMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.errorMessage!),
                        backgroundColor: scheme.error,
                      ),
                    );
                    context
                        .read<ReminderBloc>()
                        .add(const ReminderSnackbarConsumed());
                  }
                  if (state is ReminderError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                        backgroundColor: scheme.error,
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  if (state is ReminderLoading || state is ReminderInitial) {
                    return const Center(
                      child: LottieLoading(message: 'Hatırlatıcılar yükleniyor...'),
                    );
                  }

                  if (state is ReminderError) {
                    return Center(child: Text(state.message));
                  }

                  final reminders = state is ReminderLoaded
                      ? state.reminders
                      : <Reminder>[];

                  if (reminders.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer
                                    .withValues(alpha: 0.45),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.spa_outlined,
                                size: 56,
                                color: scheme.primary,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Bu gün için hatırlatıcı yok',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Başka bir gün seçin veya ilaç ekleyerek '
                              'plan oluşturun.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final conflicts =
                      ConflictDetectionService.instance.detect(reminders);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (conflicts.isNotEmpty)
                        _ConflictBanner(conflicts: conflicts),
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          itemCount: reminders.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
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
      ),
    );
  }

  static String _turkishMonthYear(DateTime d) {
    const months = <String>[
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

// ── Gün Seçici ───────────────────────────────────────────────────────────────

class _DaySelector extends StatelessWidget {
  const _DaySelector({
    required this.selectedDay,
    required this.onDaySelected,
  });

  final DateTime selectedDay;
  final ValueChanged<DateTime> onDaySelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final days = List.generate(7, (i) {
      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day).add(Duration(days: i - 3));
    });

    final today =
        DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF64748B).withValues(alpha: 0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: SizedBox(
            height: 88,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: days.length,
              itemBuilder: (context, i) {
                final day = days[i];
                final dayOnly = DateTime(day.year, day.month, day.day);
                final isSelected = dayOnly.year == selectedDay.year &&
                    dayOnly.month == selectedDay.month &&
                    dayOnly.day == selectedDay.day;
                final isToday = dayOnly == today;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => onDaySelected(day),
                      child: Ink(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: isSelected ? AppTheme.fabGradient : null,
                          color: isSelected
                              ? null
                              : isToday
                                  ? scheme.secondary.withValues(alpha: 0.12)
                                  : scheme.surfaceContainerHighest,
                          border: Border.all(
                            color: isSelected
                                ? Colors.transparent
                                : isToday
                                    ? scheme.secondary.withValues(alpha: 0.65)
                                    : scheme.outlineVariant
                                        .withValues(alpha: 0.6),
                            width: isToday && !isSelected ? 2 : 1,
                          ),
                        ),
                        child: SizedBox(
                          width: 54,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _weekday(day.weekday),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white.withValues(alpha: 0.95)
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${day.day}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                  color: isSelected
                                      ? Colors.white
                                      : scheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  String _weekday(int w) {
    const days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    return days[w - 1];
  }
}

// ── Reminder satırı ────────────────────────────────────────────────────────────

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({required this.reminder});
  final Reminder reminder;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = _statusAccent(context, reminder.status);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: accent.background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(accent.icon, color: accent.foreground, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reminder.medicationName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${reminder.dosage}  •  ${_timeSummaryForTile(reminder)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                  if (reminder.status == ReminderStatus.snoozed &&
                      reminder.snoozedUntil != null &&
                      reminder.originalPlannedAt != null &&
                      !_sameMinute(
                          reminder.originalPlannedAt!, reminder.snoozedUntil!))
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Kayıt: ${_formatTime(reminder.originalPlannedAt!)}'
                        '  •  Ertelendi: ${_formatTime(reminder.snoozedUntil!)}',
                        style: TextStyle(
                          color: scheme.secondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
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

  bool _sameMinute(DateTime a, DateTime b) =>
      a.year == b.year &&
      a.month == b.month &&
      a.day == b.day &&
      a.hour == b.hour &&
      a.minute == b.minute;

  /// Snooze sonrası [plannedAt] yeni saate çekilir; satırda gösterim buna göre.
  String _timeSummaryForTile(Reminder reminder) {
    if (reminder.status == ReminderStatus.snoozed &&
        reminder.snoozedUntil != null) {
      return _formatTime(reminder.plannedAt);
    }
    return _formatTime(reminder.plannedAt);
  }
}

class _StatusAccent {
  const _StatusAccent({
    required this.icon,
    required this.background,
    required this.foreground,
  });
  final IconData icon;
  final Color background;
  final Color foreground;
}

_StatusAccent _statusAccent(BuildContext context, ReminderStatus status) {
  final scheme = Theme.of(context).colorScheme;
  return switch (status) {
    ReminderStatus.pending => _StatusAccent(
        icon: Icons.schedule_rounded,
        background: scheme.surfaceContainerHighest,
        foreground: scheme.onSurfaceVariant,
      ),
    ReminderStatus.notified => _StatusAccent(
        icon: Icons.notifications_active_rounded,
        background: scheme.secondary.withValues(alpha: 0.18),
        foreground: scheme.secondary,
      ),
    ReminderStatus.acked => const _StatusAccent(
        icon: Icons.check_circle_rounded,
        background: Color(0xFFD1FAE5),
        foreground: Color(0xFF059669),
      ),
    ReminderStatus.snoozed => const _StatusAccent(
        icon: Icons.snooze_rounded,
        background: Color(0xFFFEF3C7),
        foreground: Color(0xFFD97706),
      ),
    ReminderStatus.missed => _StatusAccent(
        icon: Icons.cancel_rounded,
        background: scheme.errorContainer.withValues(alpha: 0.65),
        foreground: scheme.error,
      ),
  };
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({required this.reminder});
  final Reminder reminder;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon:
              Icon(Icons.check_circle_outline_rounded, color: scheme.secondary),
          tooltip: 'Aldım',
          onPressed: () => context.read<ReminderBloc>().add(
                ReminderAcknowledged(
                  reminderId: reminder.id,
                  medId: reminder.medId,
                ),
              ),
        ),
        IconButton(
          icon: const Icon(Icons.snooze_rounded, color: Color(0xFFD97706)),
          tooltip: 'Ertele (10 dk)',
          onPressed: () => context.read<ReminderBloc>().add(
                ReminderSnoozed(
                  reminderId: reminder.id,
                  medId: reminder.medId,
                ),
              ),
        ),
      ],
    );
  }
}

// ── Çakışma uyarısı ────────────────────────────────────────────────────────────

class _ConflictBanner extends StatelessWidget {
  const _ConflictBanner({required this.conflicts});
  final List<ConflictResult> conflicts;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const amber = Color(0xFFF59E0B);
    const bg = Color(0xFFFFFBEB);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: amber.withValues(alpha: 0.45)),
          boxShadow: [
            BoxShadow(
              color: amber.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: amber, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${conflicts.length} zaman çakışması',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF92400E),
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...conflicts.map(
                (c) => Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '• ${c.medNameA} — ${c.medNameB}  '
                    '(${c.timeDiffMinutes} dk arayla)',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface.withValues(alpha: 0.85),
                          height: 1.35,
                        ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Bu ilaçlar birbirine yakın zamanlarda planlanmış. '
                'İsterseniz etkileşim kontrolü yapabilirsiniz.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                      height: 1.35,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
