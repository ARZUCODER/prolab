import 'package:bloc/bloc.dart';
import 'package:formz/formz.dart';
import 'package:prolab/features/authentication/data/repositories/auth_repository.dart';
import 'package:prolab/features/authentication/presentation/signup/bloc/signup_state.dart';

class SignUpCubit extends Cubit<SignUpState> {
  final AuthRepository _authRepository;

  SignUpCubit(this._authRepository) : super(const SignUpState());

  void emailChanged(String value) {
    emit(state.copyWith(email: value, status: FormzSubmissionStatus.initial));
  }

  void passwordChanged(String value) {
    emit(state.copyWith(password: value, status: FormzSubmissionStatus.initial));
  }

  Future<void> signUpFormSubmitted() async {
    if (state.status.isInProgress) return;
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
    try {
      await _authRepository.signUp(
        email: state.email,
        password: state.password,
      );
      emit(state.copyWith(status: FormzSubmissionStatus.success));
    } catch (e) {
      emit(state.copyWith(
        status: FormzSubmissionStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }
}