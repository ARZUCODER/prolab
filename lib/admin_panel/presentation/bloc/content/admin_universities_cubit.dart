import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:prolab/admin_panel/data/repositories/admin_content_repository.dart';
import 'package:prolab/features/more/data/models/university_model.dart';

abstract class AdminUniversitiesState extends Equatable {
  const AdminUniversitiesState();
  @override
  List<Object?> get props => [];
}
class AdminUniversitiesLoading extends AdminUniversitiesState {}
class AdminUniversitiesLoaded extends AdminUniversitiesState {
  final List<UniversityModel> universities;
  const AdminUniversitiesLoaded(this.universities);
  @override
  List<Object?> get props => [universities];
}
class AdminUniversitiesError extends AdminUniversitiesState {
  final String message;
  const AdminUniversitiesError(this.message);
}

class AdminUniversitiesCubit extends Cubit<AdminUniversitiesState> {
  final AdminContentRepository _repository;
  StreamSubscription? _subscription;

  AdminUniversitiesCubit(this._repository) : super(AdminUniversitiesLoading()) {
    _loadUniversities();
  }

  void _loadUniversities() {
    _subscription?.cancel();
    _subscription = _repository.getUniversities().listen(
          (data) => emit(AdminUniversitiesLoaded(data)),
      onError: (e) => emit(AdminUniversitiesError(e.toString())),
    );
  }

  Future<void> deleteUniversity(String id) async {
    try {
      await _repository.deleteUniversity(id);
    } catch (e) {
      emit(AdminUniversitiesError(e.toString()));
      _loadUniversities();
    }
  }

  Future<void> importJson(List<dynamic> data) async {
    try {
      await _repository.bulkCreateUniversities(data);
    } catch (e) {
      emit(AdminUniversitiesError("Import xatosi: $e"));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}