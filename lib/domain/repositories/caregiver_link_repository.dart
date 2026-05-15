abstract interface class CaregiverLinkRepository {
  Future<String> getOrCreateLinkCode(String caregiverUid);
  Future<String?> resolveCaregiverUid(String linkCode);
}

sealed class CaregiverLinkFailure implements Exception {
  const CaregiverLinkFailure(this.message);
  final String message;
}

final class InvalidCaregiverLinkCodeFailure extends CaregiverLinkFailure {
  const InvalidCaregiverLinkCodeFailure()
      : super('Geçersiz bağlantı kodu. Bakıcıdan kodu tekrar kopyalayın.');
}
