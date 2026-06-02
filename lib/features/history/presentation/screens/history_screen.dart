import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/data/repositories/test_repository.dart';
import 'package:prolab/data/repositories/test_results_repository.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:prolab/features/history/presentation/bloc/history_cubit.dart';
import 'package:prolab/features/history/presentation/bloc/history_state.dart';
import 'package:prolab/presentation/widgets/glassmorphic_card.dart';
import 'package:prolab/presentation/widgets/loading_indicator.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HistoryCubit(
        resultsRepository: context.read<TestResultsRepository>(),
        testRepository: context.read<TestRepository>(),
        authBloc: context.read<AuthBloc>(),
      ),
      child: const HistoryView(),
    );
  }
}

class HistoryView extends StatelessWidget {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('profile_history'.tr(), style: TextStyle(color: theme.colorScheme.onSurface)),
        backgroundColor: theme.scaffoldBackgroundColor,
        iconTheme: IconThemeData(color: theme.colorScheme.onSurface),
        elevation: 0,
      ),
      body: BlocBuilder<HistoryCubit, HistoryState>(
        builder: (context, state) {
          if (state.status == HistoryStatus.loading || state.status == HistoryStatus.initial) {
            return const LoadingIndicator();
          }
          if (state.status == HistoryStatus.failure) {
            return Center(child: Text(state.errorMessage ?? "error_generic".tr(), style: TextStyle(color: theme.colorScheme.onSurface)));
          }
          if (state.results.isEmpty) {
            return Center(child: Text("history_no_tests".tr(), style: TextStyle(color: theme.colorScheme.onSurface)));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.results.length,
            itemBuilder: (context, index) {
              final result = state.results[index];
              final test = state.testsMap[result.testId];

              if (test == null) return const SizedBox.shrink();

              String formattedDate = "";
              if (result.createdAt != null) {
                formattedDate = DateFormat('dd.MM.yyyy, HH:mm').format(result.createdAt!.toDate());
              } else {
                formattedDate = "history_unknown_date".tr();
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: GestureDetector(
                  onTap: () => context.push('/results/${result.id}'),
                  child: GlassmorphicCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                test.getLocalizedTitle(context.locale.languageCode),
                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                formattedDate,
                                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.7)),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, color: theme.colorScheme.onSurface.withOpacity(0.7)),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}