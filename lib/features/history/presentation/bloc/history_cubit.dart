import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/data/repositories/test_repository.dart';
import 'package:prolab/data/repositories/test_results_repository.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:prolab/features/history/presentation/bloc/history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  final TestResultsRepository _resultsRepository;
  final TestRepository _testRepository;
  final AuthBloc _authBloc;
  StreamSubscription? _resultsSubscription;

  HistoryCubit({
    required TestResultsRepository resultsRepository,
    required TestRepository testRepository,
    required AuthBloc authBloc,
  })  : _resultsRepository = resultsRepository,
        _testRepository = testRepository,
        _authBloc = authBloc,
        super(const HistoryState()) {
    loadHistory();
  }

  Future<void> loadHistory() async {
    final userId = _authBloc.state.user.id;
    if (userId.isEmpty) return;

    emit(state.copyWith(status: HistoryStatus.loading));

    try {
      final tests = await _testRepository.getTestsOnce();
      final testsMap = {for (var test in tests) test.id: test};
      emit(state.copyWith(testsMap: testsMap));

      _resultsSubscription?.cancel();
      _resultsSubscription =
          _resultsRepository.getCompletedResultsForUser(userId).listen((results) {
            emit(state.copyWith(status: HistoryStatus.success, results: results));
          });
    } catch (e) {
      emit(state.copyWith(status: HistoryStatus.failure, errorMessage: e.toString()));
    }
  }

  @override
  Future<void> close() {
    _resultsSubscription?.cancel();
    return super.close();
  }
}