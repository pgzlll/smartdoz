import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/di.dart';
import '../../domain/repositories/caregiver_link_repository.dart';

/// Bakıcının hastayla paylaşacağı 8 haneli bağlantı kodu.
class CaregiverLinkCodeCard extends StatefulWidget {
  const CaregiverLinkCodeCard({super.key, required this.caregiverUid});

  final String caregiverUid;

  @override
  State<CaregiverLinkCodeCard> createState() => _CaregiverLinkCodeCardState();
}

class _CaregiverLinkCodeCardState extends State<CaregiverLinkCodeCard> {
  String? _code;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final code =
          await sl<CaregiverLinkRepository>().getOrCreateLinkCode(widget.caregiverUid);
      if (mounted) setState(() => _code = code);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _copy() async {
    if (_code == null) return;
    await Clipboard.setData(ClipboardData(text: _code!));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bağlantı kodu kopyalandı.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Bağlantı kodunuz',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Bu kodu hastanız SmartDoz bildirim ayarlarına yapıştırsın. '
              'Firebase UID bilmenize gerek yok.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red))
            else ...[
              SelectableText(
                _code!,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      letterSpacing: 4,
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _copy,
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Kodu kopyala'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
