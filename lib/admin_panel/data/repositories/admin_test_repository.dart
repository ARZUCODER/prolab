import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prolab/data/models/question_model.dart';
import 'package:prolab/data/models/test_model.dart';

class AdminTestRepository {
  final FirebaseFirestore _firestore;

  AdminTestRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<TestModel>> getTests() {
    return _firestore
        .collection('tests')
        .orderBy('order', descending: false)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => TestModel.fromSnapshot(doc)).toList());
  }

  Future<void> deleteTest(String testId) async {
    try {
      final questions = await _firestore.collection('tests').doc(testId).collection('questions').get();
      for (var doc in questions.docs) {
        await doc.reference.delete();
      }
      await _firestore.collection('tests').doc(testId).delete();
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<void> saveTest({
    required TestModel test,
    required List<QuestionModel> questions,
    bool isNew = false,
  }) async {
    try {
      final testRef = isNew
          ? _firestore.collection('tests').doc()
          : _firestore.collection('tests').doc(test.id);

      final testData = {
        'title': test.title,
        'description': test.description,
        'durationMinutes': test.durationMinutes,
        'price': test.price,
        'isFree': test.isFree,
        'tag': test.tag,
        'testType': test.testType,
        'productId': test.productId,
        'order': test.order,
        'aiConfig': test.aiConfig,
        'isActive': true,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (isNew) {
        testData['createdAt'] = FieldValue.serverTimestamp();
      }

      await testRef.set(testData, SetOptions(merge: true));

      final batch = _firestore.batch();
      final questionsRef = testRef.collection('questions');

      final existingQuestions = await questionsRef.get();
      for (var doc in existingQuestions.docs) {
        batch.delete(doc.reference);
      }

      for (var q in questions) {
        final newDoc = questionsRef.doc();
        batch.set(newDoc, {
          'text': q.text,
          'displayType': q.displayType,
          'scale': q.scale?.trim().toUpperCase(),
          'keyed': q.keyed?.trim().toUpperCase(),
          'correctAnswer': q.correctAnswer?.trim().toUpperCase(),
          'options': q.options.map((o) => {
            'text': o.text,
            'value': o.value,
            'style': o.style,
          }).toList(),
        });
      }

      await batch.commit();
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<String> bulkCreateTests(List<dynamic> jsonList) async {
    int successCount = 0;
    int questionCount = 0;

    for (var item in jsonList) {
      try {
        final docRef = _firestore.collection('tests').doc();
        final batch = _firestore.batch();

        final data = {
          'title': item['title'] is Map ? item['title'] : {'uz': item['title'] ?? 'Nomsiz'},
          'description': item['description'] is Map ? item['description'] : {'uz': item['description'] ?? ''},
          'durationMinutes': int.tryParse(item['durationMinutes'].toString()) ?? 0,
          'price': double.tryParse(item['price'].toString()) ?? 0.0,
          'isFree': item['isFree'] ?? false,
          'tag': item['tag'] ?? 'YANGI',
          'testType': item['testType'] ?? 'riasec',
          'productId': item['productId'],
          'order': int.tryParse(item['order'].toString()) ?? (999 + successCount),
          'aiConfig': item['aiConfig'],
          'isActive': item['isActive'] ?? true,
          'createdAt': FieldValue.serverTimestamp(),
        };

        batch.set(docRef, data);

        if (item['questions'] != null && item['questions'] is List) {
          for (var q in item['questions']) {
            final qRef = docRef.collection('questions').doc();

            Map<String, dynamic> optionsMap = {};
            if (q['options'] is List) {
              List<Map<String, dynamic>> opts = [];
              for(var o in q['options']) {
                opts.add({
                  'text': o['text'] is Map ? o['text'] : {'uz': o['text'].toString()},
                  'value': o['value'],
                  'style': o['style']
                });
              }
              optionsMap = {'options': opts};
            }

            batch.set(qRef, {
              'text': q['text'] is Map ? q['text'] : {'uz': q['text'] ?? 'Savol'},
              'displayType': q['displayType'] ?? 'vertical_buttons',
              'scale': q['scale']?.toString().trim().toUpperCase(),
              'keyed': q['keyed']?.toString().trim().toUpperCase(),
              'correctAnswer': q['correctAnswer']?.toString().trim().toUpperCase(),
              ...optionsMap
            });
            questionCount++;
          }
        }

        await batch.commit();
        successCount++;
      } catch (e) {
        // Continue
      }
    }

    return "$successCount ta test va jami $questionCount ta savol yuklandi!";
  }
}