import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prolab/data/models/test_result_model.dart';

class TestResultsRepository {
  final FirebaseFirestore _firestore;

  TestResultsRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<TestResultModel> getTestResultStream(String resultId) {
    return _firestore
        .collection('test_results')
        .doc(resultId)
        .snapshots()
        .map((snapshot) => TestResultModel.fromSnapshot(snapshot));
  }

  Stream<List<TestResultModel>> getCompletedResultsForUser(String userId) {
    return _firestore
        .collection('test_results')
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: 'completed')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => TestResultModel.fromSnapshot(doc)).toList();
    });
  }

  Stream<List<TestResultModel>> getAllResultsForUser(String userId) {
    return _firestore
        .collection('test_results')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => TestResultModel.fromSnapshot(doc)).toList();
    });
  }
}