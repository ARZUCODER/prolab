import 'package:equatable/equatable.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/data/models/test_result_model.dart';

enum HistoryStatus { initial, loading, success, failure }

class HistoryState extends Equatable {
  final HistoryStatus status;
  final List<TestResultModel> results;
  final Map<String, TestModel> testsMap;
  final String? errorMessage;

  const HistoryState({
    this.status = HistoryStatus.initial,
    this.results = const [],
    this.testsMap = const {},
    this.errorMessage,
  });

  HistoryState copyWith({
    HistoryStatus? status,
    List<TestResultModel>? results,
    Map<String, TestModel>? testsMap,
    String? errorMessage,
  }) {
    return HistoryState(
      status: status ?? this.status,
      results: results ?? this.results,
      testsMap: testsMap ?? this.testsMap,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, results, testsMap, errorMessage];
}