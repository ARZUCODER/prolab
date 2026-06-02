import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:prolab/admin_panel/data/repositories/admin_content_repository.dart';
import 'package:prolab/features/more/data/models/profession_model.dart';

abstract class AdminProfessionsState extends Equatable {
  const AdminProfessionsState();
  @override
  List<Object?> get props => [];
}
class AdminProfessionsLoading extends AdminProfessionsState {}
class AdminProfessionsLoaded extends AdminProfessionsState {
  final List<ProfessionModel> professions;
  const AdminProfessionsLoaded(this.professions);
  @override
  List<Object?> get props => [professions];
}
class AdminProfessionsError extends AdminProfessionsState {
  final String message;
  const AdminProfessionsError(this.message);
}

class AdminProfessionsCubit extends Cubit<AdminProfessionsState> {
  final AdminContentRepository _repository;
  StreamSubscription? _subscription;

  AdminProfessionsCubit(this._repository) : super(AdminProfessionsLoading()) {
    _loadProfessions();
  }

  void _loadProfessions() {
    _subscription?.cancel();
    _subscription = _repository.getProfessions().listen(
          (data) => emit(AdminProfessionsLoaded(data)),
      onError: (e) => emit(AdminProfessionsError(e.toString())),
    );
  }

  Future<void> deleteProfession(String id) async {
    try {
      await _repository.deleteProfession(id);
    } catch (e) {
      emit(AdminProfessionsError(e.toString()));
      _loadProfessions();
    }
  }

  Future<void> importJson(List<dynamic> data) async {
    try {
      await _repository.bulkCreateProfessions(data);
    } catch (e) {
      emit(AdminProfessionsError("Import xatosi: $e"));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}