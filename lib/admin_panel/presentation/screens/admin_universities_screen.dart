import 'package:cached_network_image/cached_network_image.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/admin_panel/data/repositories/admin_content_repository.dart';
import 'package:prolab/admin_panel/presentation/bloc/content/admin_universities_cubit.dart';
import 'package:prolab/admin_panel/presentation/widgets/json_import_dialog.dart';
import 'package:prolab/features/more/data/models/university_model.dart';

class AdminUniversitiesScreen extends StatelessWidget {
  const AdminUniversitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => AdminContentRepository(),
      child: BlocProvider(
        create: (context) => AdminUniversitiesCubit(context.read<AdminContentRepository>()),
        child: const _UniView(),
      ),
    );
  }
}

class _UniView extends StatefulWidget {
  const _UniView();

  @override
  State<_UniView> createState() => _UniViewState();
}

class _UniViewState extends State<_UniView> {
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
                  Text("admin_universities".tr(), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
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
                          value: context.read<AdminUniversitiesCubit>(),
                          child: JsonImportDialog(
                            title: "admin_universities".tr(),
                            onImport: (data) => context.read<AdminUniversitiesCubit>().importJson(data),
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
                    onPressed: () => context.go('/universities/edit/new'),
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
              child: BlocBuilder<AdminUniversitiesCubit, AdminUniversitiesState>(
                builder: (context, state) {
                  if (state is AdminUniversitiesLoading) return const Center(child: CircularProgressIndicator());
                  if (state is AdminUniversitiesError) return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));

                  if (state is AdminUniversitiesLoaded) {
                    final filteredList = state.universities.where((item) {
                      final nameUz = (item.name['uz'] ?? '').toLowerCase();
                      final nameRu = (item.name['ru'] ?? '').toLowerCase();
                      final nameEn = (item.name['en'] ?? '').toLowerCase();
                      return nameUz.contains(_searchQuery) || nameRu.contains(_searchQuery) || nameEn.contains(_searchQuery);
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
                        DataColumn2(label: Text('label_city'.tr().toUpperCase(), style: const TextStyle(color: Colors.grey))),
                        DataColumn2(label: Text("admin_table_actions".tr(), style: const TextStyle(color: Colors.grey)), fixedWidth: 100),
                      ],
                      rows: List<DataRow>.generate(filteredList.length, (index) {
                        final item = filteredList[index];
                        return DataRow(
                          onSelectChanged: (_) => context.go('/universities/edit/${item.id}', extra: item),
                          cells: [
                            DataCell(Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                              child: _buildListImage(item.imageUrl),
                            )),
                            DataCell(Text(item.getLocalizedName('uz'), style: const TextStyle(color: Colors.white))),
                            DataCell(Text(item.getLocalizedCity('uz'), style: const TextStyle(color: Colors.amberAccent))),
                            DataCell(IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => context.read<AdminUniversitiesCubit>().deleteUniversity(item.id),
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
        child: Icon(Icons.school, color: Colors.grey, size: 24),
      ),
    );
  }
}