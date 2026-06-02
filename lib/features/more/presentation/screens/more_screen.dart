import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/features/more/data/repositories/more_content_repository.dart';
import 'package:prolab/features/more/presentation/bloc/professions_cubit.dart';
import 'package:prolab/features/more/presentation/bloc/universities_cubit.dart';
import 'package:prolab/presentation/widgets/glassmorphic_card.dart';
import 'package:prolab/presentation/widgets/loading_indicator.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final repo = context.read<MoreContentRepository>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            'bottom_nav_more'.tr(),
            style: TextStyle(color: theme.colorScheme.onSurface),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          bottom: TabBar(
            indicatorColor: theme.colorScheme.primary,
            indicatorWeight: 3,
            labelColor: theme.colorScheme.primary,
            unselectedLabelColor: theme.colorScheme.onSurface.withOpacity(0.6),
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            tabs: [
              Tab(text: 'more_universities'.tr()),
              Tab(text: 'more_professions'.tr()),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            BlocProvider(
              create: (_) => UniversitiesCubit(repo)..loadUniversities(),
              child: const _UniversitiesTab(),
            ),
            BlocProvider(
              create: (_) => ProfessionsCubit(repo)..loadProfessions(),
              child: const _ProfessionsTab(),
            ),
          ],
        ),
      ),
    );
  }
}

class _UniversitiesTab extends StatelessWidget {
  const _UniversitiesTab();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = context.locale.languageCode;

    return BlocBuilder<UniversitiesCubit, UniversitiesState>(
      builder: (context, state) {
        if (state is UniversitiesLoading || state is UniversitiesInitial) {
          return const LoadingIndicator();
        }
        if (state is UniversitiesError) {
          return Center(
            child: Text(
              state.message,
              style: TextStyle(color: theme.colorScheme.onSurface),
            ),
          );
        }
        if (state is UniversitiesLoaded) {
          if (state.universities.isEmpty) {
            return Center(
              child: Text(
                "more_data_not_found".tr(),
                style: TextStyle(color: theme.colorScheme.onSurface),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.universities.length,
            itemBuilder: (context, index) {
              final uni = state.universities[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GestureDetector(
                  onTap: () => context.push('/university_detail', extra: uni),
                  child: GlassmorphicCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: uni.imageUrl != null
                              ? CachedNetworkImage(
                            imageUrl: uni.imageUrl!,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              color: Colors.black12,
                              width: 80,
                              height: 80,
                              child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                            ),
                            errorWidget: (_, __, ___) => Container(
                              color: theme.colorScheme.surface.withOpacity(0.3),
                              width: 80,
                              height: 80,
                              child: const Icon(Icons.school),
                            ),
                          )
                              : Container(
                            color: theme.colorScheme.surface.withOpacity(0.3),
                            width: 80,
                            height: 80,
                            child: const Icon(Icons.school),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                uni.getLocalizedName(locale),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.location_on,
                                      size: 14, color: theme.colorScheme.primary),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      uni.getLocalizedCity(locale),
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurface
                                            .withOpacity(0.7),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _ProfessionsTab extends StatelessWidget {
  const _ProfessionsTab();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = context.locale.languageCode;

    return BlocBuilder<ProfessionsCubit, ProfessionsState>(
      builder: (context, state) {
        if (state is ProfessionsLoading || state is ProfessionsInitial) {
          return const LoadingIndicator();
        }
        if (state is ProfessionsError) {
          return Center(
            child: Text(
              state.message,
              style: TextStyle(color: theme.colorScheme.onSurface),
            ),
          );
        }
        if (state is ProfessionsLoaded) {
          if (state.professions.isEmpty) {
            return Center(
              child: Text(
                "more_data_not_found".tr(),
                style: TextStyle(color: theme.colorScheme.onSurface),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.professions.length,
            itemBuilder: (context, index) {
              final profession = state.professions[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GestureDetector(
                  onTap: () => context.push('/profession_detail', extra: profession),
                  child: GlassmorphicCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: profession.imageUrl != null
                              ? CachedNetworkImage(
                            imageUrl: profession.imageUrl!,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              color: Colors.black12,
                              width: 80,
                              height: 80,
                              child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                            ),
                            errorWidget: (_, __, ___) => Container(
                              color: theme.colorScheme.surface.withOpacity(0.3),
                              width: 80,
                              height: 80,
                              child: const Icon(Icons.work),
                            ),
                          )
                              : Container(
                            color: theme.colorScheme.surface.withOpacity(0.3),
                            width: 80,
                            height: 80,
                            child: const Icon(Icons.work),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profession.getLocalizedTitle(locale),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              if (profession.salaryRange != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      profession.salaryRange!,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 10
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}