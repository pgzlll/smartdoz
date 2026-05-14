import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/adherence_metrics.dart';
import '../widgets/blurred_moving_orbs.dart';
import '../widgets/body_below_glass_app_bar.dart';
import '../widgets/lottie_loading.dart';
import '../widgets/smart_doz_app_bar.dart';
import 'bloc/analytics_cubit.dart';

class AdherenceDashboardScreen extends StatefulWidget {
  const AdherenceDashboardScreen({super.key, required this.uid});

  final String uid;

  @override
  State<AdherenceDashboardScreen> createState() => _AdherenceDashboardScreenState();
}

class _AdherenceDashboardScreenState extends State<AdherenceDashboardScreen> {
  int _selectedDays = 7;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final cubit = context.read<AnalyticsCubit>();
    await cubit.initialize(uid: widget.uid);
    if (!mounted) return;
    setState(() => _selectedDays = cubit.selectedDays);
  }

  Future<void> _reloadForDays(int days) async {
    setState(() => _selectedDays = days);
    await context.read<AnalyticsCubit>().watchForLastDays(
          uid: widget.uid,
          days: days,
        );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const SmartDozAppBar(title: Text('Uyum Analitiği')),
      body: BodyBelowGlassAppBar(
        child: Stack(
          children: [
            const IgnorePointer(child: BlurredMovingOrbs()),
            BlocBuilder<AnalyticsCubit, AnalyticsState>(
              builder: (context, state) {
                Widget child;
                if (state is AnalyticsLoading || state is AnalyticsInitial) {
                  child = const Center(
                    child: LottieLoading(
                      message: 'Veriler hazırlanıyor...',
                      size: 140,
                    ),
                  );
                } else if (state is AnalyticsError) {
                  child = Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: scheme.error),
                      ),
                    ),
                  );
                } else {
                  final loaded = state as AnalyticsLoaded;
                  final m = loaded.metrics;
                  child = ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _RangeSelector(
                        selectedDays: _selectedDays,
                        onSelected: _reloadForDays,
                      ),
                      const SizedBox(height: 12),
                      _AnimatedItem(
                        delayMs: 40,
                        child: _AdherenceHeroCard(
                          metrics: m,
                          selectedDays: _selectedDays,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _AnimatedItem(
                        delayMs: 100,
                        child: _BreakdownCard(metrics: m),
                      ),
                      const SizedBox(height: 12),
                      _AnimatedItem(
                        delayMs: 150,
                        child: _MetricCard(
                          title: 'Planlanan Doz',
                          value: m.plannedCount.toDouble(),
                          icon: Icons.event_note_outlined,
                        ),
                      ),
                      _AnimatedItem(
                        delayMs: 180,
                        child: _MetricCard(
                          title: 'Alınan',
                          value: m.takenCount.toDouble(),
                          icon: Icons.check_circle_outline,
                        ),
                      ),
                      _AnimatedItem(
                        delayMs: 210,
                        child: _MetricCard(
                          title: 'Atlanan',
                          value: m.skippedCount.toDouble(),
                          icon: Icons.skip_next_outlined,
                        ),
                      ),
                      _AnimatedItem(
                        delayMs: 240,
                        child: _MetricCard(
                          title: 'Kaçırılan',
                          value: m.missedCount.toDouble(),
                          icon: Icons.cancel_outlined,
                        ),
                      ),
                      _AnimatedItem(
                        delayMs: 270,
                        child: _MetricCard(
                          title: 'Erteleme Olayı',
                          value: m.snoozedEventCount.toDouble(),
                          icon: Icons.snooze_outlined,
                        ),
                      ),
                      _AnimatedItem(
                        delayMs: 300,
                        child: _MetricCard(
                          title: 'Toplam Erteleme',
                          value: m.totalSnoozeActions.toDouble(),
                          icon: Icons.timelapse_outlined,
                        ),
                      ),
                    ],
                  );
                }

                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: KeyedSubtree(
                    key: ValueKey(state.runtimeType),
                    child: child,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final double value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: scheme.primary),
        title: Text(title),
        trailing: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value),
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          builder: (context, animatedValue, _) => Text(
            animatedValue.round().toString(),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
      ),
    );
  }
}

class _AdherenceHeroCard extends StatelessWidget {
  const _AdherenceHeroCard({
    required this.metrics,
    required this.selectedDays,
  });

  final AdherenceMetrics metrics;
  final int selectedDays;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rate = metrics.adherenceRate.clamp(0.0, 1.0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 86,
              height: 86,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: rate),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                builder: (context, animatedRate, _) {
                  final animatedPercent =
                      (animatedRate * 100).toStringAsFixed(1);
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: animatedRate,
                        strokeWidth: 8,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                      Center(
                        child: Text(
                          '$animatedPercent%',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Uyum Skoru',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$selectedDays günlük planlanan hatırlatıcılar ve kaydedilen doz olaylarına göre hesaplanır.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.metrics});

  final AdherenceMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final total = metrics.plannedCount == 0 ? 1 : metrics.plannedCount;
    final takenRatio = metrics.takenCount / total;
    final missedRatio = metrics.missedCount / total;
    final skippedRatio = metrics.skippedCount / total;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.surface,
            Theme.of(context).colorScheme.surfaceContainerLowest,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Doz Sonucu Dağılımı',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _RatioBar(label: 'Alınan', ratio: takenRatio, color: Colors.green),
            const SizedBox(height: 10),
            _RatioBar(
              label: 'Kaçırılan',
              ratio: missedRatio,
              color: Colors.red,
            ),
            const SizedBox(height: 10),
            _RatioBar(label: 'Atlanan', ratio: skippedRatio, color: Colors.orange),
          ],
        ),
      ),
    );
  }
}

class _RatioBar extends StatelessWidget {
  const _RatioBar({
    required this.label,
    required this.ratio,
    required this.color,
  });

  final String label;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final value = ratio.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label  ${(value * 100).toStringAsFixed(0)}%'),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, animatedValue, _) => LinearProgressIndicator(
            value: animatedValue,
            backgroundColor: Colors.black12,
            color: color,
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}

class _AnimatedItem extends StatelessWidget {
  const _AnimatedItem({
    required this.delayMs,
    required this.child,
  });

  final int delayMs;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 8),
          child: child,
        ),
      ),
    );
  }
}

class _RangeSelector extends StatelessWidget {
  const _RangeSelector({
    required this.selectedDays,
    required this.onSelected,
  });

  final int selectedDays;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        _RangeChip(
          label: '7 Gün',
          selected: selectedDays == 7,
          onTap: () => onSelected(7),
        ),
        _RangeChip(
          label: '14 Gün',
          selected: selectedDays == 14,
          onTap: () => onSelected(14),
        ),
        _RangeChip(
          label: '30 Gün',
          selected: selectedDays == 30,
          onTap: () => onSelected(30),
        ),
      ],
    );
  }
}

class _RangeChip extends StatelessWidget {
  const _RangeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: scheme.primaryContainer,
      labelStyle: TextStyle(
        color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }
}
