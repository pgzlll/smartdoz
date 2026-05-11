import '../../domain/entities/dose_event.dart';
import '../../domain/repositories/dose_event_repository.dart';
import '../datasources/remote/firestore_dose_event_datasource.dart';
import '../models/dose_event_model.dart';

class DoseEventRepositoryImpl implements DoseEventRepository {
  DoseEventRepositoryImpl({required FirestoreDoseEventDatasource datasource})
      : _datasource = datasource;

  final FirestoreDoseEventDatasource _datasource;

  @override
  Future<void> appendEvent(DoseEvent event) {
    return _datasource.appendEvent(DoseEventModel.fromEntity(event));
  }
}
