import 'package:data_table_2/data_table_2.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/admin_panel/data/repositories/admin_test_repository.dart';
import 'package:prolab/admin_panel/presentation/bloc/tests/admin_tests_cubit.dart';
import 'package:prolab/admin_panel/presentation/widgets/json_import_dialog.dart';
import 'package:prolab/data/models/test_model.dart';

class AdminTestsScreen extends StatelessWidget {
  const AdminTestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => AdminTestRepository(),
      child: BlocProvider(
        create: (context) => AdminTestsCubit(context.read<AdminTestRepository>()),
        child: const _AdminTestsView(),
      ),
    );
  }
}

class _AdminTestsView extends StatelessWidget {
  const _AdminTestsView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("admin_tests".tr(), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => BlocProvider.value(
                          value: context.read<AdminTestsCubit>(),
                          child: JsonImportDialog(
                            title: "admin_tests".tr(),
                            onImport: (data) => context.read<AdminTestsCubit>().importJson(data),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.code),
                    label: Text("admin_import_json".tr()),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15)),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: () => context.go('/tests/edit/new'),
                    icon: const Icon(Icons.add),
                    label: Text("btn_add".tr()),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F0FF), foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Container(
              decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white10)),
              child: BlocBuilder<AdminTestsCubit, AdminTestsState>(
                builder: (context, state) {
                  if (state is AdminTestsLoading) return const Center(child: CircularProgressIndicator());
                  if (state is AdminTestsError) return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));

                  if (state is AdminTestsLoaded) {
                    return DataTable2(
                      columnSpacing: 12, horizontalMargin: 12, minWidth: 600, headingRowColor: WidgetStateProperty.all(Colors.black12),
                      columns: [
                        const DataColumn2(label: Text('#', style: TextStyle(color: Colors.grey)), fixedWidth: 50),
                        const DataColumn2(label: Text('NAME', style: TextStyle(color: Colors.grey)), size: ColumnSize.L),
                        const DataColumn2(label: Text('TYPE', style: TextStyle(color: Colors.grey))),
                        const DataColumn2(label: Text('PRICE', style: TextStyle(color: Colors.grey))),
                        const DataColumn2(label: Text('TAG', style: TextStyle(color: Colors.grey))),
                        DataColumn2(label: Text("admin_table_actions".tr(), style: const TextStyle(color: Colors.grey)), fixedWidth: 100),
                      ],
                      rows: List<DataRow>.generate(state.tests.length, (index) {
                        final test = state.tests[index];
                        return DataRow(
                          onSelectChanged: (_) => context.go('/tests/edit/${test.id}', extra: test),
                          cells: [
                            DataCell(Text(test.order.toString(), style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold))),
                            DataCell(Text(test.getLocalizedTitle('uz'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                            DataCell(Text(test.testType.toUpperCase(), style: const TextStyle(color: Colors.white70))),
                            DataCell(Text(test.isFree ? "FREE" : "${test.price}", style: TextStyle(color: test.isFree ? Colors.green : Colors.orange))),
                            DataCell(Chip(label: Text(test.tag, style: const TextStyle(fontSize: 10)), backgroundColor: Colors.blue.withOpacity(0.2))),
                            DataCell(IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => context.read<AdminTestsCubit>().deleteTest(test.id))),
                          ],
                        );
                      }),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}