import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:prolab/admin_panel/data/repositories/admin_test_repository.dart';
import 'package:prolab/data/models/test_model.dart';

abstract class AdminTestsState extends Equatable {
  const AdminTestsState();
  @override
  List<Object?> get props => [];
}
class AdminTestsLoading extends AdminTestsState {}
class AdminTestsLoaded extends AdminTestsState {
  final List<TestModel> tests;
  const AdminTestsLoaded(this.tests);
  @override
  List<Object?> get props => [tests];
}
class AdminTestsError extends AdminTestsState {
  final String message;
  const AdminTestsError(this.message);
}

class AdminTestsCubit extends Cubit<AdminTestsState> {
  final AdminTestRepository _repository;
  StreamSubscription? _subscription;

  AdminTestsCubit(this._repository) : super(AdminTestsLoading()) {
    _loadTests();
  }

  void _loadTests() {
    _subscription?.cancel();
    _subscription = _repository.getTests().listen(
          (tests) => emit(AdminTestsLoaded(tests)),
      onError: (e) => emit(AdminTestsError(e.toString())),
    );
  }

  Future<void> deleteTest(String id) async {
    try {
      await _repository.deleteTest(id);
    } catch (e) {
      emit(AdminTestsError("O'chirishda xato: $e"));
      _loadTests();
    }
  }

  Future<void> importJson(List<dynamic> data) async {
    try {
      emit(AdminTestsLoading());
      final resultMessage = await _repository.bulkCreateTests(data);
      _loadTests();
      emit(AdminTestsError(resultMessage));
    } catch (e) {
      emit(AdminTestsError("Import xatosi: $e"));
      _loadTests();
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}