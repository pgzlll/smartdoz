import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/user.dart';
import '../../app/di.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/caregiver_link_repository.dart';
import '../auth/bloc/auth_bloc.dart';
import '../widgets/body_below_glass_app_bar.dart';
import '../widgets/gradient_filled_button.dart';
import '../widgets/smart_doz_app_bar.dart';

/// Phase 6: MISSED pipeline ve bakıcı relay tercihleri.
class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {
  late NotificationPrefs _prefs;
  late TextEditingController _caregiverNameCtrl;
  late TextEditingController _caregiverPhoneCtrl;
  late TextEditingController _caregiverEmailCtrl;
  late TextEditingController _linkCodeCtrl;
  bool _consentGiven = false;
  bool _saving = false;

  static const _graceOptions = [15, 30, 60];

  @override
  void initState() {
    super.initState();
    final user = (context.read<AuthBloc>().state as AuthAuthenticated).user;
    _prefs = user.notificationPrefs;
    final c = user.caregiverContact;
    _caregiverNameCtrl = TextEditingController(text: c?.name ?? '');
    _caregiverPhoneCtrl = TextEditingController(text: c?.phone ?? '');
    _caregiverEmailCtrl = TextEditingController(text: c?.email ?? '');
    _linkCodeCtrl = TextEditingController();
    _consentGiven = c?.consentGiven ?? false;
  }

  @override
  void dispose() {
    _caregiverNameCtrl.dispose();
    _caregiverPhoneCtrl.dispose();
    _caregiverEmailCtrl.dispose();
    _linkCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final auth = sl<AuthRepository>();
      final name = _caregiverNameCtrl.text.trim();
      CaregiverContact? contact;
      if (name.isNotEmpty) {
        String? linkedUid;
        final code = _linkCodeCtrl.text.trim();
        if (code.isNotEmpty) {
          linkedUid = await sl<CaregiverLinkRepository>().resolveCaregiverUid(code);
          if (linkedUid == null) {
            throw const InvalidCaregiverLinkCodeFailure();
          }
        } else {
          linkedUid = (context.read<AuthBloc>().state as AuthAuthenticated)
              .user
              .caregiverContact
              ?.linkedCaregiverUid;
        }

        contact = CaregiverContact(
          name: name,
          phone: _caregiverPhoneCtrl.text.trim().isEmpty
              ? null
              : _caregiverPhoneCtrl.text.trim(),
          email: _caregiverEmailCtrl.text.trim().isEmpty
              ? null
              : _caregiverEmailCtrl.text.trim(),
          consentGiven: _consentGiven,
          linkedCaregiverUid: linkedUid,
        );
      }
      final updated = await auth.updateUserProfile(
        notificationPrefs: _prefs,
        caregiverContact: contact,
      );
      if (!mounted) return;
      context.read<AuthBloc>().add(AuthProfileUpdated(updated));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bildirim tercihleri kaydedildi.')),
      );
      Navigator.of(context).pop();
    } on InvalidCaregiverLinkCodeFailure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kaydedilemedi: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const SmartDozAppBar(
        title: Text('Bildirim Ayarları'),
        centerTitle: true,
      ),
      body: BodyBelowGlassAppBar(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _sectionTitle('Kaçırılan doz (MISSED)'),
            SwitchListTile(
              title: const Text('Grace sonrası MISSED kontrolü'),
              subtitle: const Text(
                'Arka planda veya uygulama açıldığında süresi geçen dozları işaretler.',
              ),
              value: _prefs.missedCheckEnabled,
              onChanged: (v) => setState(
                () => _prefs = _prefs.copyWith(missedCheckEnabled: v),
              ),
            ),
            ListTile(
              title: const Text('Grace süresi'),
              subtitle: Text('${_prefs.missedGraceMinutes} dakika'),
              trailing: DropdownButton<int>(
                value: _graceOptions.contains(_prefs.missedGraceMinutes)
                    ? _prefs.missedGraceMinutes
                    : 30,
                items: _graceOptions
                    .map(
                      (m) => DropdownMenuItem(value: m, child: Text('$m dk')),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(
                      () => _prefs = _prefs.copyWith(missedGraceMinutes: v),
                    );
                  }
                },
              ),
            ),
            const Divider(height: 32),
            _sectionTitle('Bakıcı bildirimi (davranışsal)'),
            SwitchListTile(
              title: const Text('Kaçırılan dozda bakıcıyı bilgilendir'),
              subtitle: const Text(
                'Onay ve bakıcı bağlantı kodu gerekir. İlaç adı veya doz gönderilmez.',
              ),
              value: _prefs.notifyCaregiverOnMissed,
              onChanged: (v) => setState(
                () => _prefs = _prefs.copyWith(notifyCaregiverOnMissed: v),
              ),
            ),
            TextField(
              controller: _caregiverNameCtrl,
              decoration: const InputDecoration(
                labelText: 'Bakıcı adı',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _caregiverPhoneCtrl,
              decoration: const InputDecoration(
                labelText: 'Bakıcı telefon (isteğe bağlı)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _caregiverEmailCtrl,
              decoration: const InputDecoration(
                labelText: 'Bakıcı e-posta (isteğe bağlı)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _linkCodeCtrl,
              decoration: InputDecoration(
                labelText: 'Bakıcı bağlantı kodu',
                hintText: 'Örn. AB12CD34 (8 karakter)',
                border: const OutlineInputBorder(),
                helperText: (context.read<AuthBloc>().state as AuthAuthenticated)
                        .user
                        .caregiverContact
                        ?.linkedCaregiverUid !=
                    null
                    ? 'Boş bırakırsanız mevcut bağlantı korunur.'
                    : 'Bakıcı, Bakıcı Bildirimleri ekranından kodu kopyalar.',
              ),
              textCapitalization: TextCapitalization.characters,
              maxLength: 8,
            ),
            SwitchListTile(
              title: const Text('Bakıcı bildirim onayı'),
              subtitle: const Text(
                'Yalnızca açıkken escalationEvents relay çalışır.',
              ),
              value: _consentGiven,
              onChanged: (v) => setState(() => _consentGiven = v),
            ),
            const SizedBox(height: 24),
            GradientFilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    ),
  );
}
