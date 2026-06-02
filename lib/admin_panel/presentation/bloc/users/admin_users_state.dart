import 'package:equatable/equatable.dart';
import 'package:prolab/features/authentication/data/models/user_model.dart';

enum AdminUsersStatus { initial, loading, success, failure }

class AdminUsersState extends Equatable {
  final AdminUsersStatus status;
  final List<UserModel> users;
  final Set<String> selectedIds;

  final int currentPage;
  final int totalUsers;
  final int rowsPerPage;

  final int? sortColumnIndex;
  final bool sortAscending;

  final String? errorMessage;

  int get totalPages => (totalUsers / rowsPerPage).ceil();

  const AdminUsersState({
    this.status = AdminUsersStatus.initial,
    this.users = const [],
    this.selectedIds = const {},
    this.currentPage = 1,
    this.totalUsers = 0,
    this.rowsPerPage = 50,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.errorMessage,
  });

  AdminUsersState copyWith({
    AdminUsersStatus? status,
    List<UserModel>? users,
    Set<String>? selectedIds,
    int? currentPage,
    int? totalUsers,
    int? rowsPerPage,
    int? sortColumnIndex,
    bool? sortAscending,
    String? errorMessage,
  }) {
    return AdminUsersState(
      status: status ?? this.status,
      users: users ?? this.users,
      selectedIds: selectedIds ?? this.selectedIds,
      currentPage: currentPage ?? this.currentPage,
      totalUsers: totalUsers ?? this.totalUsers,
      rowsPerPage: rowsPerPage ?? this.rowsPerPage,
      sortColumnIndex: sortColumnIndex ?? this.sortColumnIndex,
      sortAscending: sortAscending ?? this.sortAscending,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    users,
    selectedIds,
    currentPage,
    totalUsers,
    rowsPerPage,
    sortColumnIndex,
    sortAscending,
    errorMessage
  ];
}