import 'package:equatable/equatable.dart';
import 'package:prolab/features/authentication/data/models/user_model.dart';

import 'package:equatable/equatable.dart';
import 'package:prolab/features/authentication/data/models/user_model.dart';

// ✅ Keraksiz holatlar o'chirildi
enum ProfileStatus {
  initial,
  loading,
  success,
  failure,
}

class ProfileState extends Equatable {
  final ProfileStatus status;
  final UserModel user;
  final String? errorMessage;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user = UserModel.empty,
    this.errorMessage,
  });

  ProfileState copyWith({
    ProfileStatus? status,
    UserModel? user,
    String? errorMessage,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage];
}