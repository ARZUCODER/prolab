import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/features/more/data/models/university_model.dart';
import 'package:prolab/features/more/data/repositories/more_content_repository.dart';
import 'package:prolab/features/more/presentation/bloc/universities_cubit.dart';
import 'package:prolab/presentation/widgets/background_wrapper.dart';
import 'package:prolab/presentation/widgets/glassmorphic_card.dart';
import 'package:prolab/presentation/widgets/loading_indicator.dart';

class UniversitiesScreen extends StatelessWidget {
  const UniversitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => UniversitiesCubit(
        context.read<MoreContentRepository>(),
      )..loadUniversities(),
      child: const UniversitiesView(),
    );
  }
}

class UniversitiesView extends StatelessWidget {
  const UniversitiesView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = context.locale.languageCode;

    return BackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('more_universities'.tr(), style: TextStyle(color: theme.colorScheme.onSurface)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: theme.colorScheme.onSurface),
        ),
        body: BlocBuilder<UniversitiesCubit, UniversitiesState>(
          builder: (context, state) {
            if (state is UniversitiesLoading || state is UniversitiesInitial) {
              return const LoadingIndicator();
            }
            if (state is UniversitiesError) {
              return Center(child: Text(state.message, style: TextStyle(color: theme.colorScheme.onSurface)));
            }
            if (state is UniversitiesLoaded) {
              if (state.universities.isEmpty) {
                return Center(child: Text("Ma'lumot topilmadi", style: TextStyle(color: theme.colorScheme.onSurface)));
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
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            if (uni.imageUrl != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CachedNetworkImage(
                                  imageUrl: uni.imageUrl!,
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
                                    uni.getLocalizedName(locale),
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Row(
                                      children: [
                                        Icon(Icons.location_on, size: 14, color: theme.colorScheme.primary),
                                        const SizedBox(width: 4),
                                        Text(
                                          uni.getLocalizedCity(locale),
                                          style: theme.textTheme.bodySmall?.copyWith(
                                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                                          ),
                                        ),
                                      ],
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