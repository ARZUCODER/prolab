import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/data/repositories/test_repository.dart';
import 'package:prolab/data/repositories/test_results_repository.dart';
import 'package:prolab/features/results/presentation/bloc/results_state.dart';

class ResultsCubit extends Cubit<ResultsState> {
  final TestResultsRepository _resultsRepository;
  final TestRepository _testRepository;
  final String _resultId;
  StreamSubscription? _resultsSubscription;

  ResultsCubit({
    required TestResultsRepository resultsRepository,
    required TestRepository testRepository,
    required String resultId,
  })  : _resultsRepository = resultsRepository,
        _testRepository = testRepository,
        _resultId = resultId,
        super(const ResultsState()) {
    _listenToResults();
  }

  void _listenToResults() {
    _resultsSubscription =
        _resultsRepository.getTestResultStream(_resultId).listen((result) async {
          TestModel? test = state.test;
          List<TestModel> allTests = state.allTests;

          if (test == null) {
            try {
              if (result.testId == 'complex_analysis_v1') {
                test = const TestModel(
                    id: 'complex_analysis_v1',
                    title: {'uz': 'Kompleks Tahlil', 'ru': 'Комплексный Анализ', 'en': 'Complex Analysis', 'kaa': 'Kompleks Tallaw'},
                    description: {},
                    durationMinutes: 0,
                    price: 0,
                    isFree: false,
                    tag: 'AI',
                    testType: 'complex_ai',
                    order: 0
                );
              } else {
                test = await _testRepository.getTestById(result.testId);
              }
            } catch (_) {}
          }

          if (result.status == 'completed') {
            emit(state.copyWith(
                status: ResultsStatus.success, result: result, test: test, allTests: allTests));
          } else if (result.status == 'failed') {
            final errorMsg = result.debugErrorDetails ?? "error_generic";
            emit(state.copyWith(
                status: ResultsStatus.failure, result: result, test: test, allTests: allTests, errorMessage: errorMsg));
          } else {
            emit(state.copyWith(
                status: ResultsStatus.processing, result: result, test: test, allTests: allTests));
          }
        }, onError: (error) {
          emit(state.copyWith(
              status: ResultsStatus.failure, errorMessage: "error_generic"));
        });
  }

  Future<void> retryAiGeneration(String langCode) async {
    if (state.result == null) return;

    emit(state.copyWith(status: ResultsStatus.processing));

    try {
      final functions = FirebaseFunctions.instanceFor(region: 'us-central1');

      await functions.httpsCallable('forceGenerateAnalysis').call({
        'resultId': state.result!.id,
        'languageCode': langCode,
      });

    } catch (e) {
      emit(state.copyWith(
          status: ResultsStatus.failure,
          errorMessage: "error_generic"
      ));
    }
  }

  @override
  Future<void> close() {
    _resultsSubscription?.cancel();
    return super.close();
  }
}