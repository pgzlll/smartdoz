import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/medication.dart';
import '../auth/bloc/auth_bloc.dart';
import '../widgets/blurred_moving_orbs.dart';
import '../widgets/body_below_glass_app_bar.dart';
import '../widgets/gradient_filled_button.dart';
import '../widgets/smart_doz_app_bar.dart';
import 'bloc/medication_bloc.dart';

class AddEditMedicationScreen extends StatefulWidget {
  const AddEditMedicationScreen({super.key, this.medication});
  final Medication? medication; // null → add, non-null → edit

  @override
  State<AddEditMedicationScreen> createState() =>
      _AddEditMedicationScreenState();
}

class _AddEditMedicationScreenState extends State<AddEditMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _dosageCtrl;
  late final TextEditingController _frequencyCtrl;
  late final TextEditingController _initialStockCtrl;
  late final TextEditingController _perDoseCtrl;
  late final TextEditingController _minThresholdCtrl;

  List<String> _usageTimes = ['08:00'];
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  DateTime? _expiryDate;

  bool get _isEdit => widget.medication != null;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final med = widget.medication;
    _nameCtrl = TextEditingController(text: med?.name ?? '');
    _dosageCtrl = TextEditingController(text: med?.dosage ?? '');
    _frequencyCtrl = TextEditingController(text: med?.frequency ?? '');
    _initialStockCtrl =
        TextEditingController(text: med?.stock.initial.toString() ?? '30');
    _perDoseCtrl =
        TextEditingController(text: med?.stock.perDose.toString() ?? '1');
    _minThresholdCtrl =
        TextEditingController(text: med?.stock.minThreshold.toString() ?? '5');
    if (med != null) {
      _usageTimes = List.from(med.usageTimes);
      _startDate = med.duration.startDate;
      _endDate = med.duration.endDate;
      _expiryDate = med.expiryDate;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dosageCtrl.dispose();
    _frequencyCtrl.dispose();
    _initialStockCtrl.dispose();
    _perDoseCtrl.dispose();
    _minThresholdCtrl.dispose();
    super.dispose();
  }

  void _onSave() {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;
    if (_usageTimes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('En az bir kullanım saati ekleyin.')),
      );
      return;
    }
    if (context.read<AuthBloc>().state is! AuthAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Oturum bulunamadı. Tekrar giriş yapın.')),
      );
      return;
    }
    setState(() => _saving = true);

    final initial = int.tryParse(_initialStockCtrl.text) ?? 30;
    final perDose = int.tryParse(_perDoseCtrl.text) ?? 1;
    final minThreshold = int.tryParse(_minThresholdCtrl.text) ?? 5;

    final authUid = context.read<AuthBloc>().state is AuthAuthenticated
        ? (context.read<AuthBloc>().state as AuthAuthenticated).user.uid
        : '';
    final medication = Medication(
      id: widget.medication?.id ?? '',
      uid: widget.medication?.uid ?? authUid,
      name: _nameCtrl.text.trim(),
      dosage: _dosageCtrl.text.trim(),
      frequency: _frequencyCtrl.text.trim(),
      usageTimes: _usageTimes,
      duration: MedicationDuration(startDate: _startDate, endDate: _endDate),
      expiryDate: _expiryDate,
      stock: MedicationStock(
        initial: initial,
        perDose: perDose,
        current: _isEdit ? widget.medication!.stock.current : initial,
        minThreshold: minThreshold,
        lastUpdated: DateTime.now(),
      ),
      source: widget.medication?.source ?? MedicationSource.manual,
      createdAt: widget.medication?.createdAt ?? DateTime.now(),
    );

    if (_isEdit) {
      context.read<MedicationBloc>().add(MedicationUpdated(medication));
    } else {
      context.read<MedicationBloc>().add(MedicationAdded(medication));
    }
  }

  Future<void> _pickTime(int index) async {
    final parts = _usageTimes[index].split(':');
    final initial = TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      setState(() {
        _usageTimes[index] =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: SmartDozAppBar(
        title: Text(_isEdit ? 'İlaç Düzenle' : 'İlaç Ekle'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _onSave,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Kaydet'),
          ),
        ],
      ),
      body: BodyBelowGlassAppBar(
        child: Stack(
          children: [
            const IgnorePointer(child: BlurredMovingOrbs()),
            BlocListener<MedicationBloc, MedicationState>(
              listener: (context, state) {
                if (state is MedicationLoaded && state.successMessage != null) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.successMessage!)),
                  );
                  context.pop();
                } else if (state is MedicationLoaded &&
                    state.errorMessage != null) {
                  if (!mounted) return;
                  setState(() => _saving = false);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.errorMessage!)),
                  );
                } else if (state is MedicationError) {
                  if (!mounted) return;
                  setState(() => _saving = false);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.message)),
                  );
                }
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Temel Bilgiler ─────────────────────────────────────────
                  const _SectionHeader('Temel Bilgiler'),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'İlaç Adı *',
                      prefixIcon: Icon(Icons.medication_rounded),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'İlaç adı gerekli'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _dosageCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Doz (örn: 500mg, 10ml) *',
                      prefixIcon: Icon(Icons.scale_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Doz bilgisi gerekli'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _frequencyCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Kullanım Sıklığı (örn: 1x2, 2x3)',
                      prefixIcon: Icon(Icons.repeat_rounded),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Kullanım Saatleri ──────────────────────────────────────
                  const _SectionHeader('Kullanım Saatleri'),
                  const SizedBox(height: 12),
                  ..._usageTimes.asMap().entries.map((entry) {
                    final i = entry.key;
                    final time = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickTime(i),
                              icon: const Icon(Icons.access_time),
                              label: Text(time),
                            ),
                          ),
                          if (_usageTimes.length > 1)
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline,
                                  color: Colors.red),
                              onPressed: () =>
                                  setState(() => _usageTimes.removeAt(i)),
                            ),
                        ],
                      ),
                    );
                  }),
                  TextButton.icon(
                    onPressed: () => setState(() => _usageTimes.add('12:00')),
                    icon: const Icon(Icons.add),
                    label: const Text('Saat Ekle'),
                  ),
                  const SizedBox(height: 24),

                  // ── Stok Bilgileri ─────────────────────────────────────────
                  const _SectionHeader('Stok Bilgileri'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _initialStockCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Başlangıç Stok',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _perDoseCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Doz Başına',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _minThresholdCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Min. Eşik',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // ── Kaydet Butonu ──────────────────────────────────────────
                  GradientFilledButton(
                    onPressed: _onSave,
                    child: Text(_isEdit ? 'Güncelle' : 'İlaç Ekle'),
                  ),
                ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context)
          .textTheme
          .titleSmall
          ?.copyWith(color: Theme.of(context).colorScheme.primary),
    );
  }
}
