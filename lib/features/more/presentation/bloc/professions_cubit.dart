import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:prolab/features/more/data/models/profession_model.dart';
import 'package:prolab/features/more/data/repositories/more_content_repository.dart';

abstract class ProfessionsState {}
class ProfessionsInitial extends ProfessionsState {}
class ProfessionsLoading extends ProfessionsState {}
class ProfessionsLoaded extends ProfessionsState {
  final List<ProfessionModel> professions;
  ProfessionsLoaded(this.professions);
}
class ProfessionsError extends ProfessionsState {
  final String message;
  ProfessionsError(this.message);
}

class ProfessionsCubit extends Cubit<ProfessionsState> {
  final MoreContentRepository _repository;
  StreamSubscription? _subscription;

  ProfessionsCubit(this._repository) : super(ProfessionsInitial());

  void loadProfessions() {
    emit(ProfessionsLoading());

    _subscription?.cancel();
    _subscription = _repository.getProfessions().listen(
          (data) {
        if (!isClosed) emit(ProfessionsLoaded(data));
      },
      onError: (e) {
        if (e.toString().contains('permission-denied') ||
            e.toString().contains('PERMISSION_DENIED')) {
          return;
        }
        if (!isClosed) emit(ProfessionsError(e.toString()));
      },
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}