import '../entities/dose_event.dart';

abstract interface class DoseEventRepository {
  Future<void> appendEvent(DoseEvent event);
}
