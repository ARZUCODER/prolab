import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prolab/data/models/question_model.dart';
import 'package:prolab/data/models/test_model.dart';

class TestRepository {
  final FirebaseFirestore _firestore;

  TestRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<TestModel>> getTests() {
    return _firestore
        .collection('tests')
        .where('isActive', isEqualTo: true)
        .orderBy('order', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => TestModel.fromSnapshot(doc)).toList();
    }).handleError((error) {
      throw 'error_generic';
    });
  }

  Future<List<TestModel>> getTestsOnce() async {
    try {
      final snapshot = await _firestore
          .collection('tests')
          .where('isActive', isEqualTo: true)
          .orderBy('order', descending: false)
          .get();
      return snapshot.docs.map((doc) => TestModel.fromSnapshot(doc)).toList();
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<TestModel> getTestById(String testId) async {
    try {
      final doc = await _firestore.collection('tests').doc(testId).get();
      return TestModel.fromSnapshot(doc);
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<List<QuestionModel>> getQuestionsForTest(String testId) async {
    try {
      final snapshot = await _firestore
          .collection('tests')
          .doc(testId)
          .collection('questions')
          .get();
      return snapshot.docs.map((doc) => QuestionModel.fromSnapshot(doc)).toList();
    } catch (e) {
      throw 'error_generic';
    }
  }
}