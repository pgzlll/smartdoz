import '../../domain/repositories/caregiver_link_repository.dart';
import '../datasources/remote/firestore_caregiver_link_datasource.dart';

class CaregiverLinkRepositoryImpl implements CaregiverLinkRepository {
  CaregiverLinkRepositoryImpl({required FirestoreCaregiverLinkDatasource datasource})
      : _datasource = datasource;

  final FirestoreCaregiverLinkDatasource _datasource;

  @override
  Future<String> getOrCreateLinkCode(String caregiverUid) =>
      _datasource.getOrCreateLinkCode(caregiverUid);

  @override
  Future<String?> resolveCaregiverUid(String linkCode) =>
      _datasource.resolveCaregiverUid(linkCode);
}
