import 'package:cached_network_image/cached_network_image.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/admin_panel/data/repositories/admin_content_repository.dart';
import 'package:prolab/admin_panel/presentation/bloc/content/admin_news_cubit.dart';
import 'package:prolab/admin_panel/presentation/widgets/json_import_dialog.dart';
import 'package:prolab/data/models/news_model.dart';

class AdminNewsScreen extends StatelessWidget {
  const AdminNewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => AdminContentRepository(),
      child: BlocProvider(
        create: (context) => AdminNewsCubit(context.read<AdminContentRepository>()),
        child: const _NewsView(),
      ),
    );
  }
}

class _NewsView extends StatelessWidget {
  const _NewsView();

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
              Text("admin_news".tr(), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => BlocProvider.value(
                          value: context.read<AdminNewsCubit>(),
                          child: JsonImportDialog(
                            title: "admin_news".tr(),
                            onImport: (data) => context.read<AdminNewsCubit>().importJson(data),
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
                    onPressed: () => context.go('/news/edit/new'),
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
              child: BlocBuilder<AdminNewsCubit, AdminNewsState>(
                builder: (context, state) {
                  if (state is AdminNewsLoading) return const Center(child: CircularProgressIndicator());
                  if (state is AdminNewsError) return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));

                  if (state is AdminNewsLoaded) {
                    return DataTable2(
                      columnSpacing: 12,
                      horizontalMargin: 12,
                      minWidth: 600,
                      headingRowColor: WidgetStateProperty.all(Colors.black12),
                      columns: [
                        const DataColumn2(label: Text('IMG', style: TextStyle(color: Colors.grey)), fixedWidth: 80),
                        const DataColumn2(label: Text('TITLE', style: TextStyle(color: Colors.grey)), size: ColumnSize.L),
                        const DataColumn2(label: Text('DATE', style: TextStyle(color: Colors.grey))),
                        DataColumn2(label: Text("admin_table_actions".tr(), style: const TextStyle(color: Colors.grey)), fixedWidth: 100),
                      ],
                      rows: List<DataRow>.generate(state.news.length, (index) {
                        final item = state.news[index];
                        return DataRow(
                          onSelectChanged: (_) => context.go('/news/edit/${item.id}', extra: item),
                          cells: [
                            DataCell(Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                              child: _buildListImage(item.imageUrl),
                            )),
                            DataCell(Text(item.getLocalizedTitle('uz'), style: const TextStyle(color: Colors.white))),
                            DataCell(Text(item.createdAt.toDate().toString().split(' ')[0], style: const TextStyle(color: Colors.grey))),
                            DataCell(IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => context.read<AdminNewsCubit>().deleteNews(item.id),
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
        child: Icon(Icons.article_outlined, color: Colors.grey, size: 24),
      ),
    );
  }
}