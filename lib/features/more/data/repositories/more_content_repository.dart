import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prolab/features/more/data/models/profession_model.dart';
import 'package:prolab/features/more/data/models/university_model.dart';

class MoreContentRepository {
  final FirebaseFirestore _firestore;

  MoreContentRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<ProfessionModel>> getProfessions() {
    return _firestore
        .collection('professions')
        .where('isPublished', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => ProfessionModel.fromSnapshot(doc)).toList())
        .handleError((e) => <ProfessionModel>[]);
  }

  Stream<List<UniversityModel>> getUniversities() {
    return _firestore
        .collection('universities')
        .where('isPublished', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => UniversityModel.fromSnapshot(doc)).toList())
        .handleError((e) => <UniversityModel>[]);
  }
}