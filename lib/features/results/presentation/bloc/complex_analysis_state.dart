import 'package:equatable/equatable.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/data/models/test_result_model.dart';

abstract class ComplexAnalysisState extends Equatable {
  const ComplexAnalysisState();

  @override
  List<Object?> get props => [];
}

class AnalysisInitial extends ComplexAnalysisState {}

class AnalysisChecking extends ComplexAnalysisState {}

class AnalysisRequirementsNotMet extends ComplexAnalysisState {
  final List<String> missingTestTypes;
  const AnalysisRequirementsNotMet(this.missingTestTypes);
  @override
  List<Object?> get props => [missingTestTypes];
}

class AnalysisReadyToPay extends ComplexAnalysisState {
  final TestModel configTest;
  const AnalysisReadyToPay(this.configTest);
  @override
  List<Object?> get props => [configTest];
}

class AnalysisPaidButProcessing extends ComplexAnalysisState {
  final String resultId;
  const AnalysisPaidButProcessing(this.resultId);
  @override
  List<Object?> get props => [resultId];
}

class AnalysisCompleted extends ComplexAnalysisState {
  final TestResultModel result;
  const AnalysisCompleted(this.result);
  @override
  List<Object?> get props => [result];
}

class AnalysisError extends ComplexAnalysisState {
  final String message;
  const AnalysisError(this.message);
  @override
  List<Object?> get props => [message];
}