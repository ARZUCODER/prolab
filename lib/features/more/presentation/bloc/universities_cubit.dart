import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:prolab/features/more/data/models/university_model.dart';
import 'package:prolab/features/more/data/repositories/more_content_repository.dart';

abstract class UniversitiesState {}
class UniversitiesInitial extends UniversitiesState {}
class UniversitiesLoading extends UniversitiesState {}
class UniversitiesLoaded extends UniversitiesState {
  final List<UniversityModel> universities;
  UniversitiesLoaded(this.universities);
}
class UniversitiesError extends UniversitiesState {
  final String message;
  UniversitiesError(this.message);
}

class UniversitiesCubit extends Cubit<UniversitiesState> {
  final MoreContentRepository _repository;
  StreamSubscription? _subscription;

  UniversitiesCubit(this._repository) : super(UniversitiesInitial());

  void loadUniversities() {
    emit(UniversitiesLoading());

    _subscription?.cancel();
    _subscription = _repository.getUniversities().listen(
          (data) {
        if (!isClosed) emit(UniversitiesLoaded(data));
      },
      onError: (e) {
        // Agar ruxsat yo'q bo'lsa, xato chiqarmaymiz (HomeBloc redirect qiladi)
        if (e.toString().contains('permission-denied') ||
            e.toString().contains('PERMISSION_DENIED')) {
          return;
        }
        if (!isClosed) emit(UniversitiesError(e.toString()));
      },
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}