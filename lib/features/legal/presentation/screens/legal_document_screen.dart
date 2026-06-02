import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/features/legal/data/repositories/legal_repository.dart';
import 'package:prolab/features/legal/presentation/bloc/legal_document_cubit.dart';
import 'package:prolab/features/legal/presentation/bloc/legal_document_state.dart';
import 'package:prolab/presentation/widgets/background_wrapper.dart';
import 'package:prolab/presentation/widgets/glassmorphic_card.dart';
import 'package:prolab/presentation/widgets/loading_indicator.dart';

class LegalDocumentScreen extends StatelessWidget {
  final LegalDocumentType documentType;

  const LegalDocumentScreen({super.key, required this.documentType});

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;

    return BlocProvider(
      create: (context) => LegalDocumentCubit(
        legalRepository: context.read<LegalRepository>(),
        documentType: documentType,
      )..loadDocument(languageCode),
      child: const LegalDocumentView(),
    );
  }
}

class LegalDocumentView extends StatelessWidget {
  const LegalDocumentView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: colorScheme.onSurface),
            onPressed: () => context.pop(),
          ),
          title: BlocBuilder<LegalDocumentCubit, LegalDocumentState>(
            buildWhen: (previous, current) => previous.title != current.title,
            builder: (context, state) {
              return Text(
                state.title,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
          centerTitle: true,
        ),
        body: BlocBuilder<LegalDocumentCubit, LegalDocumentState>(
          builder: (context, state) {
            if (state.status == LegalStatus.loading) {
              return const LoadingIndicator();
            }

            if (state.status == LegalStatus.failure) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    state.errorMessage ?? 'error_generic'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colorScheme.error),
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              physics: const BouncingScrollPhysics(),
              child: GlassmorphicCard(
                child: MarkdownBody(
                  data: state.content,
                  styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
                    p: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      height: 1.6,
                      color: colorScheme.onSurface.withOpacity(0.9),
                    ),
                    h1: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF00F0FF),
                      height: 2,
                    ),
                    h2: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                      height: 1.8,
                    ),
                    strong: const TextStyle(fontWeight: FontWeight.bold),
                    listBullet: TextStyle(color: colorScheme.primary),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}