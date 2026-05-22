import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../domain/entities/medication.dart';
import '../auth/bloc/auth_bloc.dart';
import '../widgets/blurred_moving_orbs.dart';
import '../widgets/body_below_glass_app_bar.dart';
import '../widgets/lottie_loading.dart';
import '../widgets/smart_doz_app_bar.dart';
import 'bloc/medication_bloc.dart';

class MedicationListScreen extends StatelessWidget {
  const MedicationListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: SmartDozAppBar(
        title: const Text('İlaçlarım'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined),
            tooltip: 'Hatırlatıcılar',
            onPressed: () => context.push('/reminders'),
          ),
          IconButton(
            icon: const Icon(Icons.insights_outlined),
            tooltip: 'Uyum Analitiği',
            onPressed: () => context.push('/analytics'),
          ),
          IconButton(
            icon: const Icon(Icons.auto_awesome_outlined),
            tooltip: 'Akıllı Öneriler',
            onPressed: () => context.push('/personalization'),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Bildirim Ayarları',
            onPressed: () => context.push('/settings/notifications'),
          ),
          IconButton(
            icon: const Icon(Icons.family_restroom_outlined),
            tooltip: 'Bakıcı Bildirimleri',
            onPressed: () => context.push('/caregiver/inbox'),
          ),
          // Koşul 3: Etkileşim kontrolü
          BlocBuilder<MedicationBloc, MedicationState>(
            builder: (context, state) {
              final meds = state is MedicationLoaded ? state.medications : <Medication>[];
              return IconButton(
                icon: const Icon(Icons.compare_arrows_rounded),
                tooltip: 'Etkileşim Kontrolü',
                onPressed: meds.length >= 2
                    ? () => context.push('/interactions', extra: meds)
                    : null,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.mic_rounded),
            tooltip: 'Sesli Asistan',
            onPressed: () => context.push('/voice'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthSignOutRequested()),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.fabGradient,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: FloatingActionButton.small(
              heroTag: 'fab_ocr',
              onPressed: () => context.push('/ocr'),
              tooltip:
                  'İlaç Kutusu Tara — ilaç adı ve dozunu otomatik doldurur',
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              elevation: 0,
              child: const Icon(Icons.qr_code_scanner_rounded),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: AppTheme.fabGradient,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: FloatingActionButton.extended(
              heroTag: 'fab_add',
              onPressed: () => context.push(
                '/medications/add',
                extra: context.read<MedicationBloc>(),
              ),
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              elevation: 0,
              icon: const Icon(Icons.add),
              label: const Text('İlaç Ekle'),
            ),
          ),
        ],
      ),
      body: BodyBelowGlassAppBar(
        child: Stack(
          children: [
            const IgnorePointer(child: BlurredMovingOrbs()),
            BlocConsumer<MedicationBloc, MedicationState>(
        listener: (context, state) {
          if (state is MedicationLoaded && state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.successMessage!),
                backgroundColor: Colors.green,
              ),
            );
            context
                .read<MedicationBloc>()
                .add(const MedicationSnackbarConsumed());
          }
          if (state is MedicationLoaded && state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
            context
                .read<MedicationBloc>()
                .add(const MedicationSnackbarConsumed());
          }
          if (state is MedicationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is MedicationLoading || state is MedicationInitial) {
            return const Center(
              child: LottieLoading(message: 'İlaçlar yükleniyor...'),
            );
          }

          if (state is MedicationError) {
            return Center(child: Text(state.message));
          }

          final medications = state is MedicationLoaded
              ? state.medications
              : <Medication>[];

          if (medications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.medication_outlined,
                      size: 72, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'Henüz ilaç eklenmedi.',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  const Text('Sağ alttaki butona basarak ilaç ekleyin.'),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: medications.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final med = medications[index];
              return _MedicationCard(medication: med);
            },
          );
        },
      ),
          ],
        ),
      ),
    );
  }
}

class _MedicationCard extends StatelessWidget {
  const _MedicationCard({required this.medication});
  final Medication medication;

  @override
  Widget build(BuildContext context) {
    final isLowStock =
        medication.stock.current <= medication.stock.minThreshold;
    final accent = AppTheme.accentForMedicationName(medication.name);

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isLowStock ? Colors.red.shade100 : accent.avatarBackground,
          child: Icon(
            Icons.medication_rounded,
            color: isLowStock ? Colors.red : accent.avatarForeground,
          ),
        ),
        title: Text(
          medication.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${medication.dosage} — ${medication.frequency}'),
            Text('Kullanım: ${medication.usageTimes.join(', ')}'),
            if (isLowStock)
              Text(
                '⚠️ Stok azalıyor: ${medication.stock.current} adet',
                style: const TextStyle(color: Colors.red),
              )
            else
              Text('Stok: ${medication.stock.current} adet'),
          ],
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              context.push(
                '/medications/edit/${medication.id}',
                extra: (medication, context.read<MedicationBloc>()),
              );
            } else if (value == 'delete') {
              _showDeleteDialog(context, medication);
            } else if (value == 'summary') {
              final uid = context.read<MedicationBloc>().state
                  is MedicationLoaded
                  ? (context.read<MedicationBloc>().state as MedicationLoaded)
                      .medications
                      .first
                      .uid
                  : medication.uid;
              context.push('/ai-summary',
                  extra: {'medication': medication, 'uid': uid});
            }
          },
          itemBuilder: (ctx) => [
            PopupMenuItem(
              value: 'summary',
              child: Row(
                children: [
                  Icon(Icons.auto_awesome,
                      size: 18, color: Theme.of(ctx).colorScheme.primary),
                  const SizedBox(width: 8),
                  const Text('AI Özet'),
                ],
              ),
            ),
            const PopupMenuItem(value: 'edit', child: Text('Düzenle')),
            const PopupMenuItem(
              value: 'delete',
              child: Text('Sil', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
        onTap: () => context.push(
          '/medications/edit/${medication.id}',
          extra: (medication, context.read<MedicationBloc>()),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, Medication medication) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('İlaç Sil'),
        content: Text(
            '"${medication.name}" adlı ilacı silmek istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          FilledButton(
            style:
                FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              context
                  .read<MedicationBloc>()
                  .add(MedicationDeleted(
                    medicationId: medication.id,
                    uid: medication.uid,
                  ));
            },
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }
}