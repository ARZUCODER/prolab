import 'package:cloud_firestore/cloud_firestore.dart';

class AdminStatsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, dynamic>?> loadSavedSettings() async {
    try {
      final doc = await _firestore.collection('admin_settings').doc('dashboard_filter').get();
      return doc.data();
    } catch (e) {
      return null;
    }
  }

  Future<void> saveSettings(DateTime start, DateTime end, bool isAutoSave) async {
    await _firestore.collection('admin_settings').doc('dashboard_filter').set({
      'startDate': start.toIso8601String(),
      'endDate': end.toIso8601String(),
      'isAutoSave': isAutoSave,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<Map<String, dynamic>> getStats(DateTime start, DateTime end) async {
    final startTimestamp = Timestamp.fromDate(DateTime(start.year, start.month, start.day, 0, 0, 0));
    final endTimestamp = Timestamp.fromDate(DateTime(end.year, end.month, end.day, 23, 59, 59));

    try {
      final usersQuery = await _firestore.collection('users')
          .where('createdAt', isGreaterThanOrEqualTo: startTimestamp)
          .where('createdAt', isLessThanOrEqualTo: endTimestamp)
          .count().get();

      final allTestsSnap = await _firestore.collection('tests').get();
      Map<String, String> testIdToTypeMap = {};
      Map<String, double> testIdToPriceMap = {};

      for (var doc in allTestsSnap.docs) {
        testIdToTypeMap[doc.id] = doc.data()['testType'] ?? 'boshqa';
        testIdToPriceMap[doc.id] = (doc.data()['price'] ?? 0).toDouble();
      }

      final resultsSnap = await _firestore.collection('test_results')
          .where('createdAt', isGreaterThanOrEqualTo: startTimestamp)
          .where('createdAt', isLessThanOrEqualTo: endTimestamp)
          .get();

      int totalTests = 0;
      double revenue = 0;

      Map<int, int> dailyActivity = {};
      Map<String, int> typeDistribution = {'riasec': 0, 'iq': 0, 'eysenck': 0};

      for (var doc in resultsSnap.docs) {
        final data = doc.data();
        final timestamp = data['createdAt'] as Timestamp;
        final date = timestamp.toDate();
        final testId = data['testId'];
        final status = data['status'];

        if (status == 'completed' || status == 'paid') {
          if (testIdToPriceMap.containsKey(testId)) {
            revenue += testIdToPriceMap[testId]!;
          }
          totalTests++;
        }

        int dayIndex = date.difference(start).inDays + 1;
        if (dayIndex < 1) dayIndex = 1;
        dailyActivity[dayIndex] = (dailyActivity[dayIndex] ?? 0) + 1;

        String type = (testIdToTypeMap[testId] ?? 'boshqa').toLowerCase();
        if (typeDistribution.containsKey(type)) {
          typeDistribution[type] = typeDistribution[type]! + 1;
        } else {
          typeDistribution['boshqa'] = (typeDistribution['boshqa'] ?? 0) + 1;
        }
      }

      List<Map<String, dynamic>> activityChartData = dailyActivity.entries.map((e) {
        return {'day': e.key, 'count': e.value};
      }).toList();

      activityChartData.sort((a, b) => (a['day'] as int).compareTo(b['day'] as int));
      typeDistribution.removeWhere((key, value) => value == 0);

      return {
        'totalUsers': usersQuery.count,
        'totalTestsTaken': totalTests,
        'totalRevenue': revenue,
        'activityChartData': activityChartData,
        'testTypeDistribution': typeDistribution,
      };

    } catch (e) {
      return {
        'totalUsers': 0, 'totalTestsTaken': 0, 'totalRevenue': 0.0,
        'activityChartData': <Map<String, dynamic>>[],
        'testTypeDistribution': <String, int>{},
      };
    }
  }

  Future<List<Map<String, dynamic>>> getRecentActivitiesWithUserInfo(DateTime start, DateTime end) async {
    try {
      final resultsSnapshot = await _firestore.collection('test_results')
          .orderBy('createdAt', descending: true)
          .limit(20)
          .get();

      if (resultsSnapshot.docs.isEmpty) return [];

      Set<String> userIds = resultsSnapshot.docs.map((d) => d['userId'] as String).toSet();
      userIds.removeWhere((id) => id.isEmpty);

      if (userIds.isEmpty) return [];

      List<DocumentSnapshot> userDocs = [];
      List<String> userList = userIds.toList();
      for (var i = 0; i < userList.length; i += 10) {
        var chunk = userList.sublist(i, i + 10 > userList.length ? userList.length : i + 10);
        var query = await _firestore.collection('users').where(FieldPath.documentId, whereIn: chunk).get();
        userDocs.addAll(query.docs);
      }

      Map<String, Map<String, dynamic>> usersMap = {};
      for (var doc in userDocs) {
        usersMap[doc.id] = doc.data() as Map<String, dynamic>;
      }

      final testsSnapshot = await _firestore.collection('tests').get();
      Map<String, String> testsMap = {for (var d in testsSnapshot.docs) d.id : d['title']['uz'] ?? 'Nomsiz'};

      return resultsSnapshot.docs.map((doc) {
        final data = doc.data();
        final userId = data['userId'];
        final user = usersMap[userId];
        final testName = testsMap[data['testId']] ?? 'Noma\'lum Test';

        return {
          'time': (data['createdAt'] as Timestamp).toDate(),
          'userName': user?['fullName'] ?? user?['name'] ?? 'Noma\'lum',
          'userEmail': user?['email'] ?? 'Email yo\'q',
          'testName': testName,
          'scoreSummary': _formatScore(data['scores']),
          'status': data['status'] ?? 'unknown',
        };
      }).toList();
    } catch (e) { return []; }
  }

  String _formatScore(dynamic scores) {
    if (scores == null) return "-";
    if (scores is Map && scores.containsKey('correctAnswers')) return "${scores['correctAnswers']} ball";
    return "Bor";
  }
}