import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prolab/data/models/test_session_model.dart';

class TestSessionRepository {
  final FirebaseFirestore _firestore;

  TestSessionRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _sessions => _firestore.collection('user_test_sessions');
  CollectionReference get _results => _firestore.collection('test_results');

  Stream<List<TestSessionModel>> getInProgressSessions(String userId) {
    return _sessions
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: 'in_progress')
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => TestSessionModel.fromSnapshot(doc))
        .toList());
  }

  Future<TestSessionModel> startOrResumeSession({
    required String userId,
    required String testId,
    required int totalQuestions,
  }) async {
    try {
      final query = await _sessions
          .where('userId', isEqualTo: userId)
          .where('testId', isEqualTo: testId)
          .where('status', isEqualTo: 'in_progress')
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        return TestSessionModel.fromSnapshot(query.docs.first);
      } else {
        final docRef = await _sessions.add({
          'userId': userId,
          'testId': testId,
          'status': 'in_progress',
          'answers': {},
          'currentQuestionIndex': 0,
          'totalQuestions': totalQuestions,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        final newDoc = await docRef.get();
        return TestSessionModel.fromSnapshot(newDoc);
      }
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<void> updateAnswer({
    required String sessionId,
    required String questionId,
    required dynamic answer,
    required int newIndex,
  }) async {
    try {
      await _sessions.doc(sessionId).update({
        'answers.$questionId': answer,
        'currentQuestionIndex': newIndex,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<String> completeSessionAndCreateResult({
    required String sessionId,
    required Map<String, dynamic> answers,
    required bool isFree,
    required String languageCode,
  }) async {
    try {
      final sessionDoc = await _sessions.doc(sessionId).get();

      if (!sessionDoc.exists) {
        throw 'error_generic';
      }

      final sessionData = sessionDoc.data() as Map<String, dynamic>;
      final userId = sessionData['userId'];
      final testId = sessionData['testId'];

      final initialStatus = isFree ? 'processing' : 'pending_payment';

      final resultRef = await _results.add({
        'userId': userId,
        'testId': testId,
        'answers': answers,
        'status': initialStatus,
        'languageCode': languageCode,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await _sessions.doc(sessionId).update({'status': 'completed'});

      return resultRef.id;
    } catch (e) {
      throw 'error_generic';
    }
  }
}