import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:prolab/core/services/audio_service.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/data/models/test_session_model.dart';
import 'package:prolab/data/repositories/test_repository.dart';
import 'package:prolab/data/repositories/test_session_repository.dart';
import 'package:prolab/features/test_taking/presentation/bloc/test_taking_state.dart';

class TestTakingCubit extends Cubit<TestTakingState> {
  final TestRepository _testRepository;
  final TestSessionRepository _sessionRepository;
  final String _userId;
  TestSessionModel? _currentSession;
  String _currentLanguageCode = 'uz';

  final ValueNotifier<bool> isSoundEnabledNotifier = ValueNotifier(AudioService.isSoundEnabled);

  TestTakingCubit({
    required TestRepository testRepository,
    required TestSessionRepository sessionRepository,
    required String userId,
  })  : _testRepository = testRepository,
        _sessionRepository = sessionRepository,
        _userId = userId,
        super(const TestTakingState());

  void toggleSound() {
    final isEnabled = !isSoundEnabledNotifier.value;
    AudioService.toggleSound(isEnabled);
    isSoundEnabledNotifier.value = isEnabled;
  }

  Future<void> startTest(TestModel test, String languageCode) async {
    _currentLanguageCode = languageCode;
    if (isClosed) return;
    emit(state.copyWith(
        status: TestTakingStatus.loading, test: test, isFreeTest: test.isFree));
    try {
      final questions = await _testRepository.getQuestionsForTest(test.id);

      final session = await _sessionRepository.startOrResumeSession(
        userId: _userId,
        testId: test.id,
        totalQuestions: questions.length,
      );
      _currentSession = session;

      if (isClosed) return;
      emit(state.copyWith(
        status: TestTakingStatus.inProgress,
        questions: questions,
        currentQuestionIndex: session.currentQuestionIndex,
        answers: session.answers,
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: TestTakingStatus.failure,
        errorMessage: 'error_generic',
      ));
    }
  }

  Future<void> answerQuestion(String questionId, dynamic answer) async {
    if (isClosed) return;

    final newAnswers = Map<String, dynamic>.from(state.answers);
    newAnswers[questionId] = answer;

    final isLastQuestion =
        state.currentQuestionIndex >= state.questions.length - 1;
    final newIndex =
    isLastQuestion ? state.currentQuestionIndex : state.currentQuestionIndex + 1;

    if (!isLastQuestion) {
      emit(state.copyWith(answers: newAnswers, currentQuestionIndex: newIndex));
    } else {
      emit(state.copyWith(answers: newAnswers));
    }

    if (_currentSession == null) return;

    try {
      await _sessionRepository.updateAnswer(
        sessionId: _currentSession!.id,
        questionId: questionId,
        answer: answer,
        newIndex: newIndex,
      );
    } catch (e) {
      debugPrint("Answer update failed: $e");
    }

    if (isLastQuestion) {
      await _completeTest();
    }
  }

  Future<void> _completeTest() async {
    if (isClosed) return;
    emit(state.copyWith(status: TestTakingStatus.saving));

    if (_currentSession == null) {
      if (!isClosed) {
        emit(state.copyWith(
            status: TestTakingStatus.failure,
            errorMessage: 'error_generic'));
      }
      return;
    }

    try {
      final resultId = await _sessionRepository.completeSessionAndCreateResult(
        sessionId: _currentSession!.id,
        answers: state.answers,
        isFree: state.isFreeTest,
        languageCode: _currentLanguageCode,
      );

      AudioService.play(SoundEffect.testComplete);

      if (isClosed) return;
      emit(state.copyWith(
        status: TestTakingStatus.completed,
        resultId: resultId,
      ));
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(
          status: TestTakingStatus.failure,
          errorMessage: 'error_generic',
        ));
      }
    }
  }

  @override
  Future<void> close() {
    isSoundEnabledNotifier.dispose();
    return super.close();
  }
}