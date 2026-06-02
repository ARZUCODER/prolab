import 'package:cached_network_image/cached_network_image.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/admin_panel/data/repositories/admin_content_repository.dart';
import 'package:prolab/admin_panel/presentation/bloc/content/admin_professions_cubit.dart';
import 'package:prolab/admin_panel/presentation/widgets/json_import_dialog.dart';
import 'package:prolab/features/more/data/models/profession_model.dart';

class AdminProfessionsScreen extends StatelessWidget {
  const AdminProfessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => AdminContentRepository(),
      child: BlocProvider(
        create: (context) => AdminProfessionsCubit(context.read<AdminContentRepository>()),
        child: const _ProfView(),
      ),
    );
  }
}

class _ProfView extends StatefulWidget {
  const _ProfView();

  @override
  State<_ProfView> createState() => _ProfViewState();
}

class _ProfViewState extends State<_ProfView> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = "";

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("admin_professions".tr(), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 300,
                    height: 40,
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "search_hint".tr(),
                        hintStyle: TextStyle(color: Colors.grey[600]),
                        prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 20),
                        filled: true,
                        fillColor: const Color(0xFF1E1E1E),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white10)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white10)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF00F0FF))),
                        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => BlocProvider.value(
                          value: context.read<AdminProfessionsCubit>(),
                          child: JsonImportDialog(
                            title: "admin_professions".tr(),
                            onImport: (data) => context.read<AdminProfessionsCubit>().importJson(data),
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
                    onPressed: () => context.go('/professions/edit/new'),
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
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white10),
              ),
              child: BlocBuilder<AdminProfessionsCubit, AdminProfessionsState>(
                builder: (context, state) {
                  if (state is AdminProfessionsLoading) return const Center(child: CircularProgressIndicator());
                  if (state is AdminProfessionsError) return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));

                  if (state is AdminProfessionsLoaded) {
                    final filteredList = state.professions.where((item) {
                      final titleUz = (item.title['uz'] ?? '').toLowerCase();
                      final titleRu = (item.title['ru'] ?? '').toLowerCase();
                      final titleEn = (item.title['en'] ?? '').toLowerCase();
                      return titleUz.contains(_searchQuery) || titleRu.contains(_searchQuery) || titleEn.contains(_searchQuery);
                    }).toList();

                    if (filteredList.isEmpty) {
                      return Center(child: Text("more_data_not_found".tr(), style: const TextStyle(color: Colors.grey)));
                    }

                    return DataTable2(
                      columnSpacing: 12,
                      horizontalMargin: 12,
                      minWidth: 600,
                      headingRowColor: WidgetStateProperty.all(Colors.black12),
                      columns: [
                        const DataColumn2(label: Text('IMG', style: TextStyle(color: Colors.grey)), fixedWidth: 80),
                        const DataColumn2(label: Text('NAME', style: TextStyle(color: Colors.grey)), size: ColumnSize.L),
                        const DataColumn2(label: Text('SALARY', style: TextStyle(color: Colors.grey))),
                        DataColumn2(label: Text("admin_table_actions".tr(), style: const TextStyle(color: Colors.grey)), fixedWidth: 100),
                      ],
                      rows: List<DataRow>.generate(filteredList.length, (index) {
                        final item = filteredList[index];
                        return DataRow(
                          onSelectChanged: (_) => context.go('/professions/edit/${item.id}', extra: item),
                          cells: [
                            DataCell(Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                              child: _buildListImage(item.imageUrl),
                            )),
                            DataCell(Text(item.getLocalizedTitle('uz'), style: const TextStyle(color: Colors.white))),
                            DataCell(Text(item.salaryRange ?? '-', style: const TextStyle(color: Colors.greenAccent))),
                            DataCell(IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => context.read<AdminProfessionsCubit>().deleteProfession(item.id),
                            )),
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

  Widget _buildListImage(String? url) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white12),
        color: Colors.white.withOpacity(0.05),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: url != null && url.isNotEmpty
            ? CachedNetworkImage(
          imageUrl: url,
          fit: BoxFit.cover,
          placeholder: (context, url) => const Center(
            child: SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          errorWidget: (context, url, error) => _buildDefaultPlaceholder(),
        )
            : _buildDefaultPlaceholder(),
      ),
    );
  }

  Widget _buildDefaultPlaceholder() {
    return Container(
      color: Colors.white.withOpacity(0.05),
      child: const Center(
        child: Icon(Icons.work_outline, color: Colors.grey, size: 24),
      ),
    );
  }
}