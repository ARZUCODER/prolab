import 'package:equatable/equatable.dart';
import 'package:prolab/data/models/question_model.dart';
import 'package:prolab/data/models/test_model.dart';

enum TestTakingStatus { initial, loading, inProgress, saving, completed, failure }

class TestTakingState extends Equatable {
  final TestTakingStatus status;
  final TestModel? test;
  final List<QuestionModel> questions;
  final Map<String, dynamic> answers;
  final int currentQuestionIndex;
  final String? resultId;
  final bool isFreeTest;
  final String? errorMessage;

  const TestTakingState({
    this.status = TestTakingStatus.initial,
    this.test,
    this.questions = const [],
    this.answers = const {},
    this.currentQuestionIndex = 0,
    this.resultId,
    this.isFreeTest = false,
    this.errorMessage,
  });

  TestTakingState copyWith({
    TestTakingStatus? status,
    TestModel? test,
    List<QuestionModel>? questions,
    Map<String, dynamic>? answers,
    int? currentQuestionIndex,
    String? resultId,
    bool? isFreeTest,
    String? errorMessage,
  }) {
    return TestTakingState(
      status: status ?? this.status,
      test: test ?? this.test,
      questions: questions ?? this.questions,
      answers: answers ?? this.answers,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      resultId: resultId ?? this.resultId,
      isFreeTest: isFreeTest ?? this.isFreeTest,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    test,
    questions,
    answers,
    currentQuestionIndex,
    resultId,
    isFreeTest,
    errorMessage
  ];
}