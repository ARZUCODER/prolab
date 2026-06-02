import 'package:data_table_2/data_table_2.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/admin_panel/data/repositories/admin_repository.dart';
import 'package:prolab/admin_panel/presentation/bloc/users/admin_users_cubit.dart';
import 'package:prolab/admin_panel/presentation/bloc/users/admin_users_state.dart';
import 'package:prolab/features/authentication/data/models/user_model.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (context) => AdminRepository(),
      child: BlocProvider(
        create: (context) => AdminUsersCubit(context.read<AdminRepository>()),
        child: const AdminUsersView(),
      ),
    );
  }
}

class AdminUsersView extends StatelessWidget {
  const AdminUsersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BlocBuilder<AdminUsersCubit, AdminUsersState>(
            builder: (context, state) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "admin_stat_users".tr(),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            shadows: [Shadow(color: Color(0xFF00F0FF), blurRadius: 10)]
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${'admin_stat_total'.tr()}: ${state.totalUsers}",
                        style: const TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: 300,
                    child: TextField(
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "admin_search_hint".tr(),
                        hintStyle: TextStyle(color: Colors.grey[600]),
                        prefixIcon: const Icon(Icons.search, color: Colors.grey),
                        filled: true,
                        fillColor: const Color(0xFF1E1E1E),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white10)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF00F0FF))),
                      ),
                      onSubmitted: (val) => context.read<AdminUsersCubit>().searchUsers(val),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E).withOpacity(0.8),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white10),
              ),
              child: BlocBuilder<AdminUsersCubit, AdminUsersState>(
                builder: (context, state) {
                  if (state.status == AdminUsersStatus.loading) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFF00F0FF)));
                  }
                  if (state.status == AdminUsersStatus.failure) {
                    return Center(child: Text(state.errorMessage ?? "error_generic".tr(), style: const TextStyle(color: Colors.red)));
                  }

                  final allSelected = state.selectedIds.length == state.users.length && state.users.isNotEmpty;

                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: Colors.white10)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text("pagination_per_page".tr(), style: const TextStyle(color: Colors.grey)),
                                const SizedBox(width: 10),
                                DropdownButton<int>(
                                  value: state.rowsPerPage,
                                  dropdownColor: const Color(0xFF1E1E1E),
                                  style: const TextStyle(color: Colors.white),
                                  underline: Container(),
                                  items: const [25, 50, 100].map((int val) {
                                    return DropdownMenuItem<int>(
                                      value: val,
                                      child: Text("$val"),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      context.read<AdminUsersCubit>().changeRowsPerPage(val);
                                    }
                                  },
                                ),
                              ],
                            ),
                            _PaginationWidget(
                              currentPage: state.currentPage,
                              totalPages: state.totalPages,
                              onPageChanged: (page) => context.read<AdminUsersCubit>().changePage(page),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            dividerColor: Colors.white10,
                            checkboxTheme: CheckboxThemeData(
                              fillColor: WidgetStateProperty.resolveWith((states) {
                                if (states.contains(WidgetState.selected)) return const Color(0xFF00F0FF);
                                return Colors.transparent;
                              }),
                              side: const BorderSide(color: Colors.grey),
                            ),
                            iconTheme: const IconThemeData(color: Colors.white),
                          ),
                          child: DataTable2(
                            columnSpacing: 12,
                            horizontalMargin: 12,
                            minWidth: 1100,
                            headingRowColor: WidgetStateProperty.all(Colors.black26),
                            sortColumnIndex: state.sortColumnIndex,
                            sortAscending: state.sortAscending,
                            columns: [
                              DataColumn2(
                                fixedWidth: 50,
                                label: Checkbox(
                                  value: allSelected,
                                  onChanged: (v) => context.read<AdminUsersCubit>().selectAll(v),
                                ),
                              ),
                              const DataColumn2(label: Text('#', style: TextStyle(color: Colors.grey)), fixedWidth: 50),
                              DataColumn2(
                                label: Text('admin_table_name'.tr(), style: const TextStyle(color: Colors.grey)),
                                size: ColumnSize.L,
                                onSort: (idx, asc) => context.read<AdminUsersCubit>().sortUsers(idx, asc),
                              ),
                              DataColumn2(
                                label: Text('label_email'.tr(), style: const TextStyle(color: Colors.grey)),
                                size: ColumnSize.L,
                                onSort: (idx, asc) => context.read<AdminUsersCubit>().sortUsers(idx, asc),
                              ),
                              DataColumn2(label: Text('user_region'.tr(), style: const TextStyle(color: Colors.grey))),
                              DataColumn2(
                                label: Text('admin_table_time'.tr(), style: const TextStyle(color: Colors.grey)),
                                onSort: (idx, asc) => context.read<AdminUsersCubit>().sortUsers(idx, asc),
                              ),
                              DataColumn2(label: Text('admin_table_actions'.tr(), style: const TextStyle(color: Colors.grey)), fixedWidth: 100),
                            ],
                            rows: List<DataRow>.generate(state.users.length, (index) {
                              final user = state.users[index];
                              final globalIndex = (state.currentPage - 1) * state.rowsPerPage + index + 1;
                              final isSelected = state.selectedIds.contains(user.id);

                              return DataRow(
                                selected: isSelected,
                                onSelectChanged: (v) => context.read<AdminUsersCubit>().toggleSelection(user.id),
                                cells: [
                                  DataCell(Checkbox(
                                    value: isSelected,
                                    onChanged: (v) => context.read<AdminUsersCubit>().toggleSelection(user.id),
                                  )),
                                  DataCell(Text('$globalIndex', style: const TextStyle(color: Colors.grey))),
                                  DataCell(Text(user.displayName, style: const TextStyle(color: Colors.white))),
                                  DataCell(Text(user.email ?? '-', style: const TextStyle(color: Colors.white70))),
                                  DataCell(Text(user.region ?? '-', style: const TextStyle(color: Colors.white70))),
                                  DataCell(Text(
                                      user.createdAt != null ? DateFormat('dd.MM.yyyy HH:mm').format(user.createdAt!.toDate()) : '-',
                                      style: const TextStyle(color: Colors.grey)
                                  )),
                                  DataCell(Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.visibility, color: Color(0xFF00F0FF), size: 20),
                                        onPressed: () => context.go('/users/${user.id}', extra: user),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.redAccent, size: 20),
                                        onPressed: () => _confirmDelete(context, user),
                                      ),
                                    ],
                                  )),
                                ],
                              );
                            }),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, UserModel user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text("dialog_delete_title".tr(), style: const TextStyle(color: Colors.white)),
        content: Text("${user.displayName} ${'dialog_delete_confirm'.tr()}", style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("dialog_cancel".tr())),
          TextButton(
            onPressed: () {
              context.read<AdminUsersCubit>().deleteUser(user.id);
              Navigator.pop(ctx);
            },
            child: Text("dialog_delete_action".tr(), style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _PaginationWidget extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final Function(int) onPageChanged;

  const _PaginationWidget({required this.currentPage, required this.totalPages, required this.onPageChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.white),
          onPressed: currentPage > 1 ? () => onPageChanged(currentPage - 1) : null,
        ),
        Text("$currentPage / $totalPages", style: const TextStyle(color: Colors.white)),
        IconButton(
          icon: const Icon(Icons.chevron_right, color: Colors.white),
          onPressed: currentPage < totalPages ? () => onPageChanged(currentPage + 1) : null,
        ),
      ],
    );
  }
}