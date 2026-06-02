import 'package:bloc/bloc.dart';
import 'package:formz/formz.dart';
import 'package:prolab/features/authentication/data/repositories/auth_repository.dart';
import 'package:prolab/features/authentication/presentation/login/bloc/login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final AuthRepository _authRepository;

  LoginCubit(this._authRepository) : super(const LoginState());

  void emailChanged(String value) {
    emit(state.copyWith(email: value, status: FormzSubmissionStatus.initial));
  }

  void passwordChanged(String value) {
    emit(state.copyWith(password: value, status: FormzSubmissionStatus.initial));
  }

  Future<void> logInWithCredentials() async {
    if (state.status.isInProgress) return;
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
    try {
      await _authRepository.logInWithEmailAndPassword(
        email: state.email,
        password: state.password,
      );
      emit(state.copyWith(status: FormzSubmissionStatus.success));
    } catch (e) {
      // Repozitoriy endi faqat kalit so'zlarni (masalan: 'error_user_not_found') qaytaradi
      emit(state.copyWith(
        status: FormzSubmissionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> logInWithGoogle() async {
    if (state.status.isInProgress) return;
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
    try {
      await _authRepository.logInWithGoogle();
      emit(state.copyWith(status: FormzSubmissionStatus.success));
    } catch (e) {
      emit(state.copyWith(
        status: FormzSubmissionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> logInWithApple() async {
    if (state.status.isInProgress) return;
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
    try {
      await _authRepository.logInWithApple();
      emit(state.copyWith(status: FormzSubmissionStatus.success));
    } catch (e) {
      emit(state.copyWith(
        status: FormzSubmissionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }
}