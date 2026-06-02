import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prolab/admin_panel/data/repositories/admin_repository.dart';
import 'package:prolab/admin_panel/presentation/bloc/users/admin_users_state.dart';
import 'package:prolab/features/authentication/data/models/user_model.dart';

class AdminUsersCubit extends Cubit<AdminUsersState> {
  final AdminRepository _repository;
  final Map<int, DocumentSnapshot?> _pageCursors = {};

  String _searchQuery = "";
  String _sortField = "createdAt";
  bool _sortDescending = true;

  AdminUsersCubit(this._repository) : super(const AdminUsersState()) {
    loadInitialUsers();
  }

  Future<void> loadInitialUsers() async {
    emit(state.copyWith(status: AdminUsersStatus.loading, currentPage: 1, selectedIds: {}));
    _pageCursors.clear();
    _pageCursors[0] = null;

    try {
      final totalCount = await _repository.getUsersCount();
      await _fetchPage(1);
      emit(state.copyWith(totalUsers: totalCount));
    } catch (e) {
      emit(state.copyWith(status: AdminUsersStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _fetchPage(int pageNumber) async {
    if (_searchQuery.isNotEmpty) {
      await _performSearch();
      return;
    }

    DocumentSnapshot? startAfterDoc = _pageCursors[pageNumber - 1];

    if (pageNumber > 1 && startAfterDoc == null) {
      return;
    }

    try {
      final snapshot = await _repository.getUsersSnapshot(
        limit: state.rowsPerPage,
        startAfterDoc: startAfterDoc,
        orderByField: _sortField,
        descending: _sortDescending,
      );

      final users = snapshot.docs.map((doc) => UserModel.fromSnapshot(doc)).toList();

      if (snapshot.docs.isNotEmpty) {
        _pageCursors[pageNumber] = snapshot.docs.last;
      }

      emit(state.copyWith(
        status: AdminUsersStatus.success,
        users: users,
        currentPage: pageNumber,
        selectedIds: {},
      ));
    } catch (e) {
      emit(state.copyWith(status: AdminUsersStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> changePage(int targetPage) async {
    if (targetPage < 1 || targetPage > state.totalPages) return;
    if (targetPage == state.currentPage) return;

    if (_pageCursors.containsKey(targetPage - 1)) {
      emit(state.copyWith(status: AdminUsersStatus.loading));
      await _fetchPage(targetPage);
    } else {
      emit(state.copyWith(status: AdminUsersStatus.loading));

      int current = state.currentPage;
      while (current < targetPage) {
        if (!_pageCursors.containsKey(current)) {
          await loadInitialUsers();
          return;
        }

        final snap = await _repository.getUsersSnapshot(
            limit: state.rowsPerPage,
            startAfterDoc: _pageCursors[current],
            orderByField: _sortField,
            descending: _sortDescending
        );

        if (snap.docs.isEmpty) break;

        _pageCursors[current + 1] = snap.docs.last;
        current++;
      }

      await _fetchPage(targetPage);
    }
  }

  void searchUsers(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      loadInitialUsers();
    } else {
      _performSearch();
    }
  }

  Future<void> _performSearch() async {
    emit(state.copyWith(status: AdminUsersStatus.loading));
    try {
      final snapshot = await _repository.searchUsers(_searchQuery);
      final users = snapshot.docs.map((doc) => UserModel.fromSnapshot(doc)).toList();

      emit(state.copyWith(
        status: AdminUsersStatus.success,
        users: users,
        currentPage: 1,
        totalUsers: users.length,
      ));
    } catch (e) {
      emit(state.copyWith(status: AdminUsersStatus.failure, errorMessage: e.toString()));
    }
  }

  void sortUsers(int columnIndex, bool ascending) {
    String field = "createdAt";
    if (columnIndex == 2) field = "fullName";
    if (columnIndex == 3) field = "email";
    if (columnIndex == 5) field = "createdAt";

    _sortField = field;
    _sortDescending = !ascending;

    emit(state.copyWith(sortColumnIndex: columnIndex, sortAscending: ascending));
    loadInitialUsers();
  }

  Future<void> changeRowsPerPage(int newLimit) async {
    if (newLimit == state.rowsPerPage) return;
    emit(state.copyWith(rowsPerPage: newLimit));
    await loadInitialUsers();
  }

  void toggleSelection(String userId) {
    final currentIds = Set<String>.from(state.selectedIds);
    if (currentIds.contains(userId)) {
      currentIds.remove(userId);
    } else {
      currentIds.add(userId);
    }
    emit(state.copyWith(selectedIds: currentIds));
  }

  void selectAll(bool? isSelected) {
    if (isSelected == true) {
      final allIds = state.users.map((u) => u.id).toSet();
      emit(state.copyWith(selectedIds: allIds));
    } else {
      emit(state.copyWith(selectedIds: {}));
    }
  }

  Future<void> deleteUser(String userId) async {
    await _repository.deleteUser(userId);
    _fetchPage(state.currentPage);
  }

  Future<void> deleteSelected() async {
    for (var id in state.selectedIds) {
      await _repository.deleteUser(id);
    }
    _fetchPage(state.currentPage);
  }
}