import 'dart:async';
import 'dart:developer' as developer;
import 'package:bloc/bloc.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/data/models/test_result_model.dart';
import 'package:prolab/data/models/test_session_model.dart';
import 'package:prolab/data/repositories/test_repository.dart';
import 'package:prolab/data/repositories/test_results_repository.dart';
import 'package:prolab/data/repositories/test_session_repository.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:prolab/features/home/presentation/bloc/home_event.dart';
import 'package:prolab/features/home/presentation/bloc/home_state.dart';
import 'package:rxdart/rxdart.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final TestRepository _testRepository;
  final TestSessionRepository _sessionRepository;
  final TestResultsRepository _resultsRepository;
  final AuthBloc _authBloc;

  HomeBloc({
    required TestRepository testRepository,
    required TestSessionRepository sessionRepository,
    required TestResultsRepository resultsRepository,
    required AuthBloc authBloc,
  })  : _testRepository = testRepository,
        _sessionRepository = sessionRepository,
        _resultsRepository = resultsRepository,
        _authBloc = authBloc,
        super(const HomeState()) {
    on<LoadHomeData>(_onLoadHomeData);
  }

  Future<void> _onLoadHomeData(
      LoadHomeData event, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: HomeStatus.loading));

    final userId = _authBloc.state.user.id;
    if (userId.isEmpty) {
      emit(state.copyWith(status: HomeStatus.success, tests: []));
      return;
    }

    final testsStream = _testRepository.getTests().onErrorReturn([]);

    final sessionsStream = _sessionRepository
        .getInProgressSessions(userId)
        .onErrorReturnWith((error, stack) {
      developer.log('Sessions Error: $error', name: 'HomeBloc');
      return [];
    });

    final resultsStream = _resultsRepository
        .getAllResultsForUser(userId)
        .onErrorReturnWith((error, stack) {
      developer.log('Results Error: $error', name: 'HomeBloc');
      return [];
    });

    await emit.forEach(
      Rx.combineLatest3<List<TestModel>, List<TestSessionModel>,
          List<TestResultModel>, Map<String, dynamic>>(
        testsStream,
        sessionsStream,
        resultsStream,
            (tests, sessions, results) => {
          'tests': tests,
          'sessions': sessions,
          'results': results,
        },
      ),
      onData: (data) {
        return state.copyWith(
          status: HomeStatus.success,
          tests: data['tests'] as List<TestModel>,
          inProgressSessions: data['sessions'] as List<TestSessionModel>,
          completedResults: data['results'] as List<TestResultModel>,
        );
      },
      onError: (error, stackTrace) {
        return state.copyWith(
          status: HomeStatus.failure,
          errorMessage: 'error_generic',
        );
      },
    );
  }
}