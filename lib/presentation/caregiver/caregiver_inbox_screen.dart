import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/di.dart';
import '../../domain/entities/escalation_event.dart';
import '../../domain/repositories/escalation_repository.dart';
import '../auth/bloc/auth_bloc.dart';
import '../widgets/body_below_glass_app_bar.dart';
import '../widgets/smart_doz_app_bar.dart';
import 'caregiver_link_code_card.dart';

/// Bakıcıya yönlendirilmiş escalation olayları (davranışsal içerik).
class CaregiverInboxScreen extends StatelessWidget {
  const CaregiverInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = (context.read<AuthBloc>().state as AuthAuthenticated).user.uid;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const SmartDozAppBar(
        title: Text('Bakıcı Bildirimleri'),
        centerTitle: true,
      ),
      body: BodyBelowGlassAppBar(
        child: Column(
          children: [
            CaregiverLinkCodeCard(caregiverUid: uid),
            Expanded(
              child: StreamBuilder<List<EscalationEvent>>(
                stream: sl<EscalationRepository>().watchForCaregiver(uid),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final events = snapshot.data ?? [];
                  if (events.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Henüz bildirim yok.\n'
                          'Hasta bağlantı kodunuzu kaydettikten ve doz kaçırdıktan sonra burada görünür.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: events.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, i) {
                      final e = events[i];
                      return ListTile(
                        leading: Icon(
                          Icons.notifications_active_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        title: Text(_titleFor(e.reason)),
                        subtitle: Text(
                          'Tespit: ${_formatDate(e.triggeredAt)}\n'
                          'Davranışsal uyarı — ilaç veya doz bilgisi içermez.',
                        ),
                        isThreeLine: true,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _titleFor(EscalationReason reason) => switch (reason) {
    EscalationReason.missedDose => 'Planlanan doz kaçırıldı',
    EscalationReason.consecutiveMissed => 'Ardışık kaçırılan dozlar',
    EscalationReason.lowAdherence => 'Düşük uyum',
    EscalationReason.extendedInactivity => 'Uzun süreli hareketsizlik',
  };

  String _formatDate(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}.'
      '${dt.month.toString().padLeft(2, '0')}.'
      '${dt.year} '
      '${dt.hour.toString().padLeft(2, '0')}:'
      '${dt.minute.toString().padLeft(2, '0')}';
}
