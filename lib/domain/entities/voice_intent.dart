/// Sesli asistan tarafından tanınan komut tipleri.
enum VoiceIntent {
  /// "Dur", "İptal" — TTS ve dinlemeyi kes
  voiceStop,

  taken,
  skipped,
  snoozed,
  readReminders,
  navigateCalendar,
  navigateHome,
  navigateAddMedication,
  navigateOcrMedication,
  navigateInteraction,
  navigateProspectus,
  unknown;

  String get label => switch (this) {
        VoiceIntent.voiceStop => 'Durduruldu',
        VoiceIntent.taken => 'İlaç Alındı',
        VoiceIntent.skipped => 'Doz Atlandı',
        VoiceIntent.snoozed => 'Hatırlatıcı Ertelendi',
        VoiceIntent.readReminders => 'Hatırlatıcılar Okunuyor...',
        VoiceIntent.navigateCalendar => 'Takvime Gidiliyor',
        VoiceIntent.navigateHome => 'Ana Sayfaya Gidiliyor',
        VoiceIntent.navigateAddMedication => 'İlaç Ekleme Açılıyor',
        VoiceIntent.navigateOcrMedication => 'Kamera Açılıyor',
        VoiceIntent.navigateInteraction => 'Etkileşim Analizi Açılıyor',
        VoiceIntent.navigateProspectus => 'Prospektüs Özeti Açılıyor',
        VoiceIntent.unknown => 'Komut Anlaşılamadı',
      };

  bool get requiresConfirmation =>
      this == VoiceIntent.taken || this == VoiceIntent.skipped;

  bool get isNavigation =>
      this == VoiceIntent.navigateCalendar ||
      this == VoiceIntent.navigateHome ||
      this == VoiceIntent.navigateAddMedication ||
      this == VoiceIntent.navigateOcrMedication ||
      this == VoiceIntent.navigateInteraction ||
      this == VoiceIntent.navigateProspectus;

  /// Navigasyon için hedef route. Etkileşim ve prospektüs için extra
  /// verileri çağıran taraf ekler.
  String get route => switch (this) {
        VoiceIntent.navigateCalendar => '/calendar',
        VoiceIntent.navigateHome => '/home',
        VoiceIntent.navigateAddMedication => '/medications/add',
        VoiceIntent.navigateOcrMedication => '/ocr',
        VoiceIntent.navigateInteraction => '/interactions',
        VoiceIntent.navigateProspectus => '/ai-summary',
        _ => '',
      };
}

class VoiceResult {
  const VoiceResult({
    required this.intent,
    required this.transcription,
    required this.confidence,
  });

  final VoiceIntent intent;
  final String transcription;
  final double confidence;
}
