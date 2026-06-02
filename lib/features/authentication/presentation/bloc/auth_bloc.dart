import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:prolab/core/services/notification_service.dart';
import 'package:prolab/features/authentication/data/models/user_model.dart';
import 'package:prolab/features/authentication/data/repositories/auth_repository.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_event.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  StreamSubscription<UserModel>? _userSubscription;

  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthState.unknown()) {
    on<AuthUserChanged>(_onAuthUserChanged);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);

    _userSubscription = _authRepository.user.listen(
          (user) {
        if (!isClosed) {
          add(AuthUserChanged(user));
        }
      },
    );
  }

  void _onAuthUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    if (event.user.isNotEmpty) {
      _updateFcmToken();
      emit(AuthState.authenticated(event.user));
    } else {
      emit(const AuthState.unauthenticated());
    }
  }

  Future<void> _onAuthLogoutRequested(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    try {
      await _authRepository.logOut();
    } catch (_) {}
    emit(const AuthState.unauthenticated());
  }

  Future<void> _updateFcmToken() async {
    try {
      String? token = await NotificationService.getToken();
      if (token != null) {
        await NotificationService.saveTokenToFirestore(token);
      }
    } catch (_) {}
  }

  @override
  Future<void> close() {
    _userSubscription?.cancel();
    return super.close();
  }
}