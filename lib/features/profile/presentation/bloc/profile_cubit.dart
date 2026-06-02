import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:prolab/features/authentication/data/repositories/auth_repository.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_event.dart';
import 'package:prolab/features/profile/presentation/bloc/profile_state.dart';
import 'package:prolab/features/user_profile/data/repositories/user_repository.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final AuthBloc _authBloc;
  final UserRepository _userRepository;
  final AuthRepository _authRepository;

  ProfileCubit({
    required AuthBloc authBloc,
    required UserRepository userRepository,
    required AuthRepository authRepository,
  })  : _authBloc = authBloc,
        _userRepository = userRepository,
        _authRepository = authRepository,
        super(const ProfileState()) {
    loadUserProfile();
  }

  Future<void> loadUserProfile() async {
    if (state.user.isNotEmpty && state.user.email != null) return;
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      final authUser = _authBloc.state.user;
      if (authUser.isEmpty) return;
      final userDetails = await _userRepository.getUser(authUser.id);
      final finalUser = userDetails?.mergeWith(authUser) ?? authUser;
      emit(state.copyWith(status: ProfileStatus.success, user: finalUser));
    } catch (e) {
      emit(state.copyWith(status: ProfileStatus.failure, errorMessage: 'error_profile_load'));
    }
  }

  Future<void> updateProfile({String? fullName, File? profileImage}) async {
    if (state.status == ProfileStatus.loading) return;
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      final userId = _authBloc.state.user.id;
      if (userId.isEmpty) throw Exception("User ID not found");

      await _userRepository.updateProfile(
        userId: userId,
        fullName: fullName,
        profileImage: profileImage,
      );

      final updatedUser = await _userRepository.getUser(userId);
      emit(state.copyWith(status: ProfileStatus.success, user: updatedUser));

    } catch (e) {
      emit(state.copyWith(status: ProfileStatus.failure, errorMessage: "error_generic"));
      emit(state.copyWith(status: ProfileStatus.success));
    }
  }

  void logout() {
    emit(state.copyWith(status: ProfileStatus.loading));
    _authBloc.add(AuthLogoutRequested());
  }

  Future<void> deleteAccount() async {
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      _authBloc.add(AuthLogoutRequested());
      await _authRepository.deleteAccount();
    } catch (e) {
      emit(state.copyWith(status: ProfileStatus.failure, errorMessage: 'error_generic'));
    }
  }
}