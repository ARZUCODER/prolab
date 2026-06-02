import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/core/services/audio_service.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/data/repositories/test_repository.dart';
import 'package:prolab/data/repositories/test_session_repository.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:prolab/features/test_taking/presentation/bloc/test_taking_cubit.dart';
import 'package:prolab/features/test_taking/presentation/bloc/test_taking_state.dart';
import 'package:prolab/features/test_taking/presentation/widgets/dynamic_question_widget.dart';
import 'package:prolab/presentation/widgets/language_picker_widget.dart';
import 'package:prolab/presentation/widgets/loading_indicator.dart';

class TestTakingScreen extends StatelessWidget {
  final TestModel test;

  const TestTakingScreen({super.key, required this.test});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthBloc>().state.user.id;
    final languageCode = context.locale.languageCode;

    return BlocProvider(
      create: (context) => TestTakingCubit(
        testRepository: context.read<TestRepository>(),
        sessionRepository: context.read<TestSessionRepository>(),
        userId: userId,
      )..startTest(test, languageCode),
      child: const TestTakingView(),
    );
  }
}

class TestTakingView extends StatelessWidget {
  const TestTakingView({super.key});

  Future<bool> _onWillPop(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('test_exit_dialog_title'.tr()),
        content: Text('test_exit_dialog_content'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('test_exit_dialog_no'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('test_exit_dialog_yes'.tr()),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TestTakingCubit, TestTakingState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == TestTakingStatus.completed && state.resultId != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              if (state.isFreeTest) {
                context.go('/results/${state.resultId!}');
              } else {
                context.go('/payment', extra: {
                  'resultId': state.resultId!,
                  'test': state.test!,
                });
              }
            }
          });
        }
      },
      builder: (context, state) {
        if (state.status == TestTakingStatus.loading ||
            state.status == TestTakingStatus.initial) {
          return const Scaffold(
              backgroundColor: Colors.transparent, body: LoadingIndicator());
        }

        if (state.status == TestTakingStatus.saving) {
          return Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text("results_saving".tr(), style: const TextStyle(color: Colors.white)),
                  ],
                ),
              ));
        }

        if (state.status == TestTakingStatus.failure) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(backgroundColor: Colors.transparent),
            body: Center(
                child: Text((state.errorMessage ?? 'error_generic').tr(),
                    style: const TextStyle(color: Colors.white))),
          );
        }

        if (state.questions.isEmpty) return const SizedBox.shrink();

        final progress = (state.currentQuestionIndex + 1) / state.questions.length;
        final questionNumber = state.currentQuestionIndex + 1;
        final totalQuestions = state.questions.length;
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final isDarkMode = theme.brightness == Brightness.dark;

        return PopScope(
          canPop: false,
          onPopInvoked: (didPop) async {
            if (didPop) return;
            final shouldPop = await _onWillPop(context);
            if (shouldPop && context.mounted) {
              context.go('/home');
            }
          },
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Text(
                  '$questionNumber / $totalQuestions',
                  style: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.bold)
              ),
              centerTitle: true,
              leading: IconButton(
                icon: Icon(Icons.close, color: colorScheme.onSurface),
                onPressed: () async {
                  final shouldPop = await _onWillPop(context);
                  if (shouldPop && context.mounted) {
                    context.go('/home');
                  }
                },
              ),
              actions: [
                ValueListenableBuilder<bool>(
                  valueListenable: context.read<TestTakingCubit>().isSoundEnabledNotifier,
                  builder: (context, isSoundEnabled, child) {
                    return IconButton(
                      icon: Icon(
                        isSoundEnabled ? Icons.volume_up_outlined : Icons.volume_off_outlined,
                        color: colorScheme.onSurface,
                      ),
                      onPressed: () => context.read<TestTakingCubit>().toggleSound(),
                    );
                  },
                ),
                const Padding(
                  padding: EdgeInsets.only(right: 8.0),
                  child: LanguagePickerWidget(),
                ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(6.0),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: isDarkMode ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
                      valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
                    ),
                  ),
                ),
              ),
            ),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: DynamicQuestionWidget(
                              key: ValueKey(state.questions[state.currentQuestionIndex].id),
                              question: state.questions[state.currentQuestionIndex],
                              onOptionSelected: (answer) {
                                context.read<TestTakingCubit>().answerQuestion(
                                    state.questions[state.currentQuestionIndex].id,
                                    answer);
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}