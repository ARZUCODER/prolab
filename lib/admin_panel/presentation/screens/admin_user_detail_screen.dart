import 'package:data_table_2/data_table_2.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:prolab/admin_panel/data/repositories/admin_repository.dart';
import 'package:prolab/features/authentication/data/models/user_model.dart';
import 'package:prolab/presentation/widgets/cyber_background.dart';

class AdminUserDetailScreen extends StatelessWidget {
  final UserModel user;
  const AdminUserDetailScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CyberBackground(
        child: Column(
          children: [
            // Header qismi
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              color: Colors.black.withOpacity(0.5),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    "${'user_profile_title'.tr()}: ${user.displayName}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Chap tomon: Profil ma'lumotlari
                  Expanded(
                    flex: 1,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Container(
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                          color: const Color(0xFF00F0FF).withOpacity(0.2),
                                          blurRadius: 20,
                                          spreadRadius: 2
                                      )
                                    ]
                                ),
                                child: CircleAvatar(
                                  radius: 50,
                                  backgroundImage: user.photoUrl != null
                                      ? NetworkImage(user.photoUrl!)
                                      : null,
                                  child: user.photoUrl == null
                                      ? const Icon(Icons.person, size: 50)
                                      : null,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            _infoRow("ID", user.id),
                            _infoRow("label_email".tr(), user.email ?? '-'),
                            _infoRow("user_full_name".tr(), user.fullName ?? '-'),
                            _infoRow("label_phone".tr(), user.phoneNumber ?? '-'),
                            _infoRow("user_region".tr(), user.region ?? '-'),
                            _infoRow("label_dob".tr(), user.dateOfBirth ?? '-'),
                            _infoRow(
                              "user_registered".tr(),
                              user.createdAt != null
                                  ? DateFormat('dd.MM.yyyy HH:mm')
                                  .format(user.createdAt!.toDate())
                                  : '-',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // O'ng tomon: Natijalar Jadvali
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "user_test_results".tr(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E1E1E),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white10),
                              ),
                              child: FutureBuilder<List<Map<String, dynamic>>>(
                                future: context
                                    .read<AdminRepository>()
                                    .getUserResultsWithDetails(user.id),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return const Center(
                                        child: CircularProgressIndicator());
                                  }
                                  if (snapshot.hasError) {
                                    return Center(
                                      child: Text(
                                        "${'error_generic'.tr()}: ${snapshot.error}",
                                        style:
                                        const TextStyle(color: Colors.red),
                                      ),
                                    );
                                  }
                                  final results = snapshot.data ?? [];
                                  if (results.isEmpty) {
                                    return Center(
                                      child: Text(
                                        "user_no_results".tr(),
                                        style: const TextStyle(color: Colors.grey),
                                      ),
                                    );
                                  }

                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                        dividerColor: Colors.white10,
                                        iconTheme: const IconThemeData(color: Colors.white)
                                    ),
                                    child: DataTable2(
                                      columnSpacing: 12,
                                      horizontalMargin: 12,
                                      minWidth: 600,
                                      headingRowColor: WidgetStateProperty.all(Colors.black26),
                                      columns: [
                                        DataColumn2(
                                            label: Text('admin_table_test'.tr(), style: const TextStyle(color: Colors.grey)),
                                            size: ColumnSize.L),
                                        DataColumn2(
                                            label: Text('admin_table_status'.tr(), style: const TextStyle(color: Colors.grey))),
                                        DataColumn2(
                                            label: Text('admin_table_time'.tr(), style: const TextStyle(color: Colors.grey))),
                                        DataColumn2(
                                            label: Text('admin_table_actions'.tr(), style: const TextStyle(color: Colors.grey)),
                                            fixedWidth: 80),
                                      ],
                                      rows: results.map((r) {
                                        final isAi = r['isAi'] == true;
                                        final status = r['status'].toString();
                                        final isCompleted = status == 'completed' || status == 'paid';

                                        return DataRow(
                                          color: isAi ? WidgetStateProperty.all(const Color(0xFF00F0FF).withOpacity(0.05)) : null,
                                          cells: [
                                            // Test nomi (AI bo'lsa rangli va iconli)
                                            DataCell(
                                                Row(
                                                  children: [
                                                    if (isAi)
                                                      const Padding(
                                                        padding: EdgeInsets.only(right: 8.0),
                                                        child: Icon(Icons.psychology, color: Color(0xFF00F0FF), size: 18),
                                                      ),
                                                    Flexible(
                                                      child: Text(
                                                          r['testName'],
                                                          style: TextStyle(
                                                              color: isAi ? const Color(0xFF00F0FF) : Colors.white,
                                                              fontWeight: isAi ? FontWeight.bold : FontWeight.normal
                                                          )
                                                      ),
                                                    ),
                                                  ],
                                                )
                                            ),
                                            // Status
                                            DataCell(Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                  color: isCompleted ? Colors.green.withOpacity(0.2) : Colors.orange.withOpacity(0.2),
                                                  borderRadius: BorderRadius.circular(4)
                                              ),
                                              child: Text(
                                                status.toUpperCase(),
                                                style: TextStyle(
                                                    color: isCompleted ? Colors.green : Colors.orange,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12
                                                ),
                                              ),
                                            )),
                                            // Vaqt
                                            DataCell(Text(
                                              r['createdAt'] != null
                                                  ? DateFormat('dd.MM.yyyy HH:mm')
                                                  .format(r['createdAt'].toDate())
                                                  : '-',
                                              style: const TextStyle(
                                                  color: Colors.grey),
                                            )),
                                            // Ko'rish tugmasi
                                            DataCell(IconButton(
                                              icon: Icon(Icons.visibility,
                                                  color: isAi ? const Color(0xFF00F0FF) : Colors.white70),
                                              onPressed: () => context.push(
                                                  '/result_detail',
                                                  extra: r),
                                            )),
                                          ],
                                        );
                                      }).toList(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}