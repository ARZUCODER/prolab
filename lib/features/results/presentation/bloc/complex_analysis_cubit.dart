import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/data/models/test_result_model.dart';
import 'package:prolab/features/results/presentation/bloc/complex_analysis_state.dart';

class ComplexAnalysisCubit extends Cubit<ComplexAnalysisState> {
  final String userId;

  ComplexAnalysisCubit(this.userId) : super(AnalysisInitial());

  final List<String> _requiredTypes = ['riasec', 'iq', 'eysenck'];

  Future<void> checkStatus() async {
    emit(AnalysisChecking());
    try {
      final configDoc = await FirebaseFirestore.instance.collection('app_config').doc('complex_analysis').get();
      final configData = configDoc.data() ?? {};

      final virtualTest = TestModel(
          id: 'complex_analysis_v1',
          title: {
            'uz': 'Kompleks AI Tahlil',
            'ru': 'Комплексный ИИ Анализ',
            'en': 'Complex AI Analysis',
            'kaa': 'Kompleks AI Tallaw'
          },
          description: {
            'uz': 'Barcha test natijalaringiz asosida chuqur tahlil',
            'ru': 'Глубокий анализ на основе всех тестов',
            'en': 'Deep analysis based on all your test results',
            'kaa': 'Barlıq test nátiyjelerińiz tiykarında tereń tallaw'
          },
          durationMinutes: 0,
          price: (configData['price'] ?? 0).toDouble(),
          isFree: configData['isFree'] ?? false,
          tag: 'PREMIUM AI',
          testType: 'complex_ai',
          productId: 'complex_analysis_consumable',
          order: 0
      );

      final allResultsSnapshot = await FirebaseFirestore.instance
          .collection('test_results')
          .where('userId', isEqualTo: userId)
          .get();

      Set<String> completedTestTypes = {};
      bool hasAiAnalysisResult = false;
      TestResultModel? aiResult;

      final allTestsSnap = await FirebaseFirestore.instance.collection('tests').get();
      final Map<String, String> testIdToType = {};
      for(var doc in allTestsSnap.docs) {
        testIdToType[doc.id] = doc.data()['testType'] ?? 'unknown';
      }

      for (var doc in allResultsSnapshot.docs) {
        final data = doc.data();
        final testId = data['testId'];
        final status = data['status'];

        if (testId == virtualTest.id) {
          hasAiAnalysisResult = true;
          aiResult = TestResultModel.fromSnapshot(doc);
        } else if (status == 'completed') {
          final type = testIdToType[testId];
          if (type != null) {
            completedTestTypes.add(type);
          }
        }
      }

      if (hasAiAnalysisResult && aiResult != null) {
        if (aiResult.status == 'completed' && aiResult.aiAnalysis != null) {
          emit(AnalysisCompleted(aiResult));
          return;
        } else if (aiResult.status == 'paid' || aiResult.status == 'processing' || aiResult.status == 'failed') {
          emit(AnalysisPaidButProcessing(aiResult.id));
          return;
        }
      }

      List<String> missing = [];
      for (var type in _requiredTypes) {
        if (!completedTestTypes.contains(type)) {
          missing.add(type);
        }
      }

      if (missing.isNotEmpty) {
        emit(AnalysisRequirementsNotMet(missing));
      } else {
        emit(AnalysisReadyToPay(virtualTest));
      }

    } catch (e) {
      emit(AnalysisError("error_generic"));
    }
  }

  Future<void> generateAnalysis(String resultId, String langCode) async {
    try {
      final functions = FirebaseFunctions.instanceFor(region: 'us-central1');
      await functions.httpsCallable('generateComplexAnalysis').call({
        'resultId': resultId,
        'languageCode': langCode,
      });
    } catch (e) {
      // Background process, no UI emit needed usually, handled by stream
    }
  }

  Future<void> startNewAnalysis() async {
    emit(AnalysisChecking());
    try {
      final configDoc = await FirebaseFirestore.instance.collection('app_config').doc('complex_analysis').get();
      final configData = configDoc.data() ?? {};

      final virtualTest = TestModel(
          id: 'complex_analysis_v1',
          title: {
            'uz': 'Kompleks AI Tahlil',
            'ru': 'Комплексный ИИ Анализ',
            'en': 'Complex AI Analysis',
            'kaa': 'Kompleks AI Tallaw'
          },
          description: {},
          durationMinutes: 0,
          price: (configData['price'] ?? 0).toDouble(),
          isFree: configData['isFree'] ?? false,
          tag: 'PREMIUM AI',
          testType: 'complex_ai',
          productId: 'complex_analysis_consumable',
          order: 0
      );
      emit(AnalysisReadyToPay(virtualTest));
    } catch (e) {
      emit(AnalysisError("error_generic"));
    }
  }
}