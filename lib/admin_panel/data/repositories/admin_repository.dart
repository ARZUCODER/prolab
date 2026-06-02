import 'package:cloud_firestore/cloud_firestore.dart';

class AdminRepository {
  final FirebaseFirestore _firestore;

  AdminRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Foydalanuvchilarning umumiy sonini olish
  Future<int> getUsersCount() async {
    try {
      final aggregateQuery = await _firestore.collection('users').count().get();
      return aggregateQuery.count ?? 0;
    } catch (e) {
      return 0;
    }
  }

  // Foydalanuvchilar ro'yxatini olish (Pagination bilan)
  Future<QuerySnapshot> getUsersSnapshot({
    required int limit,
    DocumentSnapshot? startAfterDoc,
    String orderByField = 'createdAt',
    bool descending = true,
  }) async {
    try {
      var query = _firestore.collection('users')
          .orderBy(orderByField, descending: descending)
          .limit(limit);

      if (startAfterDoc != null) {
        query = query.startAfterDocument(startAfterDoc);
      }

      return await query.get();
    } catch (e) {
      throw 'error_generic';
    }
  }

  // Foydalanuvchilarni qidirish (Email bo'yicha)
  Future<QuerySnapshot> searchUsers(String query) async {
    try {
      return await _firestore.collection('users')
          .where('email', isGreaterThanOrEqualTo: query)
          .where('email', isLessThan: '$query\uf8ff')
          .limit(50)
          .get();
    } catch (e) {
      throw 'error_generic';
    }
  }

  // Foydalanuvchini o'chirish
  Future<void> deleteUser(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).delete();
    } catch (e) {
      throw 'error_generic';
    }
  }

  // Foydalanuvchining test natijalarini olish (AI Tahlilni ajratib ko'rsatish logikasi bilan)
  Future<List<Map<String, dynamic>>> getUserResultsWithDetails(String userId) async {
    try {
      // 1. Shu userga tegishli barcha natijalarni olamiz
      final resultsSnap = await _firestore.collection('test_results')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      // 2. Barcha testlarning nomlarini olish uchun 'tests' kolleksiyasini yuklaymiz
      final testsSnap = await _firestore.collection('tests').get();
      final testsMap = {for (var doc in testsSnap.docs) doc.id: doc.data()};

      // 3. Natijalarni birlashtiramiz
      return resultsSnap.docs.map((doc) {
        final data = doc.data();
        final testId = data['testId'];

        // AI Testni aniqlash
        final bool isAi = testId == 'complex_analysis_v1';
        final testData = testsMap[testId];

        String testName;
        if (isAi) {
          testName = "🤖 KOMPLEKS AI TAHLIL"; // AI uchun maxsus nom
        } else {
          // Oddiy test nomini 'uz' tilida olamiz, agar yo'q bo'lsa default qiymat
          testName = testData != null ? (testData['title']?['uz'] ?? 'Noma\'lum') : 'O\'chirilgan test';
        }

        return {
          'id': doc.id,
          'testId': testId,
          'testName': testName,
          'isAi': isAi, // UI da ajratib ko'rsatish uchun flag
          'status': data['status'],
          'createdAt': data['createdAt'],
          'scores': data['scores'],
          'aiAnalysis': data['aiAnalysis'],
        };
      }).toList();
    } catch (e) {
      throw 'error_generic';
    }
  }
}