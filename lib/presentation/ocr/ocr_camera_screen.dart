import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../widgets/body_below_glass_app_bar.dart';
import '../widgets/gradient_filled_button.dart';
import '../widgets/smart_doz_app_bar.dart';
import 'bloc/ocr_bloc.dart';
import 'ocr_review_screen.dart';

/// Kamera veya galeri seçim ekranı.
/// Seçim yapılınca OcrJobSubmitted event'i tetiklenir.
class OcrCameraScreen extends StatefulWidget {
  const OcrCameraScreen({super.key, required this.uid});
  final String uid;

  @override
  State<OcrCameraScreen> createState() => _OcrCameraScreenState();
}

class _OcrCameraScreenState extends State<OcrCameraScreen> {
  final _picker = ImagePicker();
  bool _isPicking = false;

  Future<void> _pickImage(ImageSource source) async {
    if (_isPicking) return;
    setState(() => _isPicking = true);

    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.rear,
      );
      if (picked == null || !mounted) return;

      context.read<OcrBloc>().add(
            OcrJobSubmitted(uid: widget.uid, imagePath: picked.path),
          );

      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => BlocProvider.value(
          value: context.read<OcrBloc>(),
          child: const OcrReviewScreen(),
        )),
      );
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: SmartDozAppBar(
        title: const Text('İlaç Etiketi Tara'),
        centerTitle: true,
      ),
      body: BodyBelowGlassAppBar(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ── İllüstrasyon ───────────────────────────────────────────────
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Icon(
                    Icons.document_scanner_outlined,
                    size: 80,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              Text(
                'İlaç kutusunun üzerindeki etiketi tara',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'İlaç adı, dozu ve kullanımı otomatik doldurulur.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 4),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '📄 Prospektüs kağıdını özetlemek için:\n'
                  'İlaçlarım → ilaca bas → AI Özet → Prospektüs Kağıdını Tara',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onPrimaryContainer,
                      ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Taranan bilgiler onaylanmadan kaydedilmez.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
              const SizedBox(height: 40),

              // ── Kamera Butonu ──────────────────────────────────────────────
              GradientFilledButtonIcon(
                onPressed: _isPicking
                    ? null
                    : () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Kamerayla Çek'),
                minimumSize: const Size(double.infinity, 52),
              ),
              const SizedBox(height: 16),

              // ── Galeri Butonu ──────────────────────────────────────────────
              OutlinedButton.icon(
                onPressed: _isPicking
                    ? null
                    : () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Galeriden Seç'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
