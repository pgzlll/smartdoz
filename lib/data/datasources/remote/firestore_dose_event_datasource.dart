import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../utils/constants/firestore_paths.dart';
import '../../models/dose_event_model.dart';

class FirestoreDoseEventDatasource {
  FirestoreDoseEventDatasource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _firestore.collection(FirestorePaths.doseEvents);

  Future<void> appendEvent(DoseEventModel event) async {
    final docRef = event.id.isEmpty ? _ref.doc() : _ref.doc(event.id);
    await docRef.set(event.toFirestore());
  }
}
