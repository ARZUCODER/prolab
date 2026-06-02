import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/features/more/data/models/profession_model.dart';
import 'package:prolab/features/more/data/repositories/more_content_repository.dart';
import 'package:prolab/features/more/presentation/bloc/professions_cubit.dart';
import 'package:prolab/presentation/widgets/background_wrapper.dart';
import 'package:prolab/presentation/widgets/glassmorphic_card.dart';
import 'package:prolab/presentation/widgets/loading_indicator.dart';

class ProfessionsScreen extends StatelessWidget {
  const ProfessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProfessionsCubit(
        context.read<MoreContentRepository>(),
      )..loadProfessions(),
      child: const ProfessionsView(),
    );
  }
}

class ProfessionsView extends StatelessWidget {
  const ProfessionsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = context.locale.languageCode;

    return BackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('more_professions'.tr(), style: TextStyle(color: theme.colorScheme.onSurface)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: theme.colorScheme.onSurface),
        ),
        body: BlocBuilder<ProfessionsCubit, ProfessionsState>(
          builder: (context, state) {
            if (state is ProfessionsLoading || state is ProfessionsInitial) {
              return const LoadingIndicator();
            }
            if (state is ProfessionsError) {
              return Center(child: Text(state.message, style: TextStyle(color: theme.colorScheme.onSurface)));
            }
            if (state is ProfessionsLoaded) {
              if (state.professions.isEmpty) {
                return Center(child: Text("Ma'lumot topilmadi", style: TextStyle(color: theme.colorScheme.onSurface)));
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
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            if (profession.imageUrl != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CachedNetworkImage(
                                  imageUrl: profession.imageUrl!,
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, __, ___) => Container(color: Colors.grey, width: 60, height: 60),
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
                                      child: Text(
                                        profession.salaryRange!,
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, color: theme.colorScheme.onSurface.withOpacity(0.5)),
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
        ),
      ),
    );
  }
}