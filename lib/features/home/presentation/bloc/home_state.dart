import 'package:equatable/equatable.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/data/models/test_result_model.dart';
import 'package:prolab/data/models/test_session_model.dart';

enum HomeStatus { initial, loading, success, failure }

class HomeState extends Equatable {
  final HomeStatus status;
  final List<TestModel> tests;
  final List<TestSessionModel> inProgressSessions;
  final List<TestResultModel> completedResults;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.tests = const <TestModel>[],
    this.inProgressSessions = const <TestSessionModel>[],
    this.completedResults = const <TestResultModel>[],
    this.errorMessage,
  });

  HomeState copyWith({
    HomeStatus? status,
    List<TestModel>? tests,
    List<TestSessionModel>? inProgressSessions,
    List<TestResultModel>? completedResults,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      tests: tests ?? this.tests,
      inProgressSessions: inProgressSessions ?? this.inProgressSessions,
      completedResults: completedResults ?? this.completedResults,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, tests, inProgressSessions, completedResults, errorMessage];
}