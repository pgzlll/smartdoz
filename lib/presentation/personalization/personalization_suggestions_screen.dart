import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/personalization_params.dart';
import '../../domain/services/personalization_engine.dart';
import '../widgets/body_below_glass_app_bar.dart';
import '../widgets/smart_doz_app_bar.dart';
import 'bloc/personalization_cubit.dart';

/// Phase 9 — davranışsal öneriler; kullanıcı onayı olmadan uygulanmaz.
class PersonalizationSuggestionsScreen extends StatelessWidget {
  const PersonalizationSuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const SmartDozAppBar(
        title: Text('Akıllı Öneriler'),
        centerTitle: true,
      ),
      body: BodyBelowGlassAppBar(
        child: BlocBuilder<PersonalizationCubit, PersonalizationState>(
          builder: (context, state) {
            if (state is PersonalizationLoading ||
                state is PersonalizationInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is PersonalizationError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(state.message, textAlign: TextAlign.center),
                ),
              );
            }
            final loaded = state as PersonalizationLoaded;
            final params = loaded.params;
            final pending = loaded.pendingMedIds;

            if (pending.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Şu an bekleyen öneri yok.\n'
                    'Uyum ve erteleme alışkanlıklarınıza göre öneriler burada görünür.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const _DisclaimerBanner(),
                const SizedBox(height: 12),
                ...pending.map((medId) {
                  final med = loaded.medications
                      .where((m) => m.id == medId)
                      .firstOrNull;
                  final name = med?.name ?? 'İlaç';
                  return _MedSuggestionCard(
                    medId: medId,
                    medName: name,
                    params: params,
                    busy: loaded.actionInProgress == medId,
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DisclaimerBanner extends StatelessWidget {
  const _DisclaimerBanner();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          'Bu öneriler davranışsal verilere dayanır; tıbbi tavsiye değildir. '
          'Değişiklikler yalnızca onayınızla uygulanır.',
          style: TextStyle(fontSize: 13),
        ),
      ),
    );
  }
}

class _MedSuggestionCard extends StatelessWidget {
  const _MedSuggestionCard({
    required this.medId,
    required this.medName,
    required this.params,
    required this.busy,
  });

  final String medId;
  final String medName;
  final PersonalizationParams? params;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PersonalizationCubit>();
    final p = params;
    if (p == null) return const SizedBox.shrink();

    final shift = p.suggestedTimeShifts[medId];
    final secondary = p.secondaryReminderSuggestions[medId] == true &&
        p.appliedSecondaryReminders[medId] != true &&
        !p.isDismissed(medId, PersonalizationSuggestionKind.secondaryReminder);
    final voice = p.voiceReadoutSuggestions[medId] == true &&
        p.appliedVoiceReadout[medId] != true &&
        !p.isDismissed(medId, PersonalizationSuggestionKind.voiceReadout);
    final showShift = shift != null &&
        !p.appliedTimeShifts.containsKey(medId) &&
        !p.isDismissed(medId, PersonalizationSuggestionKind.timeShift);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              medName,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (showShift) ...[
              Text(
                'Sık erteleme veya geç onay gözlemlendi. '
                'Hatırlatıcı saatini ${shift > 0 ? '+' : ''}$shift dakika kaydırmayı öneriyoruz '
                '(en fazla ±${PersonalizationEngine.maxTimeShiftMinutes} dk).',
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  FilledButton(
                    onPressed: busy
                        ? null
                        : () => cubit.confirmTimeShift(medId),
                    child: busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Saati Uygula'),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => cubit.dismiss(
                      medId,
                      PersonalizationSuggestionKind.timeShift,
                    ),
                    child: const Text('Reddet'),
                  ),
                ],
              ),
            ],
            if (secondary) ...[
              const Divider(),
              const Text(
                'Kaçırma oranı yüksek. Ana hatırlatıcıdan '
                '${PersonalizationEngine.secondaryReminderLeadMinutes} dakika önce ek uyarı önerilir.',
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  FilledButton(
                    onPressed: () => cubit.confirmSecondaryReminder(medId),
                    child: const Text('Ön Uyarıyı Aç'),
                  ),
                  TextButton(
                    onPressed: () => cubit.dismiss(
                      medId,
                      PersonalizationSuggestionKind.secondaryReminder,
                    ),
                    child: const Text('Reddet'),
                  ),
                ],
              ),
            ],
            if (voice) ...[
              const Divider(),
              const Text(
                'Onay sonrası sesli asistan bu ilacı öncelikli okur; '
                'yaklaşan dozlar ekran açılışında otomatik seslendirilir.',
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  FilledButton(
                    onPressed: () => cubit.confirmVoiceReadout(medId),
                    child: const Text('Sesli Okumayı Aç'),
                  ),
                  TextButton(
                    onPressed: () => cubit.dismiss(
                      medId,
                      PersonalizationSuggestionKind.voiceReadout,
                    ),
                    child: const Text('Reddet'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
