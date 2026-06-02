import 'package:bloc/bloc.dart';
import 'package:formz/formz.dart';
import 'package:prolab/features/authentication/data/repositories/auth_repository.dart';
import 'package:prolab/features/authentication/presentation/forgot_password/bloc/forgot_password_state.dart';

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  final AuthRepository _authRepository;

  ForgotPasswordCubit(this._authRepository) : super(const ForgotPasswordState());

  void emailChanged(String value) {
    emit(state.copyWith(email: value, status: FormzSubmissionStatus.initial));
  }

  Future<void> sendPasswordResetEmail() async {
    if (state.status.isInProgress) return;
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
    try {
      await _authRepository.sendPasswordResetEmail(email: state.email);
      emit(state.copyWith(status: FormzSubmissionStatus.success));
    } catch (e) {
      emit(state.copyWith(
        status: FormzSubmissionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }
}