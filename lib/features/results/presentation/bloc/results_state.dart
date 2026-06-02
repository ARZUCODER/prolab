import 'package:equatable/equatable.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/data/models/test_result_model.dart';

enum ResultsStatus { loading, processing, success, failure }

class ResultsState extends Equatable {
  final ResultsStatus status;
  final TestResultModel? result;
  final TestModel? test;
  final List<TestModel> allTests;
  final String? errorMessage;

  const ResultsState({
    this.status = ResultsStatus.loading,
    this.result,
    this.test,
    this.allTests = const [],
    this.errorMessage,
  });

  ResultsState copyWith({
    ResultsStatus? status,
    TestResultModel? result,
    TestModel? test,
    List<TestModel>? allTests,
    String? errorMessage,
  }) {
    return ResultsState(
      status: status ?? this.status,
      result: result ?? this.result,
      test: test ?? this.test,
      allTests: allTests ?? this.allTests,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, result, test, allTests, errorMessage];
}