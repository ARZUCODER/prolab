import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart'; // Cupertino uchun kerak
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // BU KERAK
import 'package:intl/date_symbol_data_local.dart';

import 'package:prolab/core/config/app_router.dart';
import 'package:prolab/core/config/web_router.dart';
import 'package:prolab/core/config/theme.dart';

import 'package:prolab/core/services/audio_service.dart';
import 'package:prolab/core/services/notification_service.dart';
import 'package:prolab/core/services/remote_config_service.dart';
import 'package:prolab/core/utils/simple_bloc_observer.dart';

import 'package:prolab/data/repositories/test_repository.dart';
import 'package:prolab/data/repositories/test_results_repository.dart';
import 'package:prolab/data/repositories/test_session_repository.dart';
import 'package:prolab/features/authentication/data/repositories/auth_repository.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:prolab/features/legal/data/repositories/legal_repository.dart';
import 'package:prolab/features/more/data/repositories/more_content_repository.dart';
import 'package:prolab/features/theme/presentation/bloc/theme_cubit.dart';
import 'package:prolab/features/user_profile/data/repositories/user_repository.dart';

import 'package:prolab/firebase_options.dart';

import 'package:prolab/admin_panel/data/repositories/admin_content_repository.dart';
import 'package:prolab/admin_panel/data/repositories/admin_repository.dart';
import 'package:prolab/admin_panel/data/repositories/admin_test_repository.dart';

import 'generated/codegen_loader.g.dart';

Future<void> main() async {
  runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();

    if (!kIsWeb) {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      );
    }

    await initializeDateFormatting();
    await EasyLocalization.ensureInitialized();
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    if (!kIsWeb) {
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: 100 * 1024 * 1024,
      );
      await AudioService.init();
      try {
        await RemoteConfigService().initialize().timeout(const Duration(seconds: 3));
      } catch (e) {
        debugPrint("Remote Config Error: $e");
      }
      try {
        await NotificationService.init();
        FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
        await FirebaseMessaging.instance.subscribeToTopic('news');
      } catch (e) {
        debugPrint("Notification Error: $e");
      }
    }

    Bloc.observer = SimpleBlocObserver();

    final userRepository = UserRepository();
    final authRepository = AuthRepository(userRepository: userRepository);
    final testRepository = TestRepository();
    final testResultsRepository = TestResultsRepository();
    final testSessionRepository = TestSessionRepository();
    final moreContentRepository = MoreContentRepository();
    final legalRepository = LegalRepository();

    runApp(
      EasyLocalization(
        supportedLocales: const [Locale('uz'), Locale('ru'), Locale('en'), Locale('kaa')],
        path: 'assets/translations',
        fallbackLocale: const Locale('uz'),
        startLocale: const Locale('uz'),
        useOnlyLangCode: true,
        assetLoader: const CodegenLoader(),
        child: ProlabApp(
          authRepository: authRepository,
          userRepository: userRepository,
          testRepository: testRepository,
          testResultsRepository: testResultsRepository,
          testSessionRepository: testSessionRepository,
          moreContentRepository: moreContentRepository,
          legalRepository: legalRepository,
        ),
      ),
    );
  }, (error, stack) {
    debugPrint("Global Error: $error");
    if (kDebugMode) {
      print(stack);
    }
  });
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

// --- FIX START: Qoraqalpoq tili uchun Fallback delegati ---
// Bu klass 'kaa' tili tanlanganda tizim vidjetlari (TextField, DatePicker) uchun 'uz' tilini yuklaydi.
class FallbackMaterialLocalizationsDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const FallbackMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['kaa'].contains(locale.languageCode);

  @override
  Future<MaterialLocalizations> load(Locale locale) async {
    // 'kaa' uchun 'uz' lokalizatsiyasini yuklaymiz
    return await GlobalMaterialLocalizations.delegate.load(const Locale('uz'));
  }

  @override
  bool shouldReload(LocalizationsDelegate<MaterialLocalizations> old) => false;
}

class FallbackCupertinoLocalizationsDelegate extends LocalizationsDelegate<CupertinoLocalizations> {
  const FallbackCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['kaa'].contains(locale.languageCode);

  @override
  Future<CupertinoLocalizations> load(Locale locale) async {
    return await GlobalCupertinoLocalizations.delegate.load(const Locale('uz'));
  }

  @override
  bool shouldReload(LocalizationsDelegate<CupertinoLocalizations> old) => false;
}
// --- FIX END ---

class ProlabApp extends StatelessWidget {
  final AuthRepository authRepository;
  final UserRepository userRepository;
  final TestRepository testRepository;
  final TestResultsRepository testResultsRepository;
  final TestSessionRepository testSessionRepository;
  final MoreContentRepository moreContentRepository;
  final LegalRepository legalRepository;

  const ProlabApp({
    super.key,
    required this.authRepository,
    required this.userRepository,
    required this.testRepository,
    required this.testResultsRepository,
    required this.testSessionRepository,
    required this.moreContentRepository,
    required this.legalRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: userRepository),
        RepositoryProvider.value(value: testRepository),
        RepositoryProvider.value(value: testResultsRepository),
        RepositoryProvider.value(value: testSessionRepository),
        RepositoryProvider.value(value: moreContentRepository),
        RepositoryProvider.value(value: legalRepository),
        if (kIsWeb) ...[
          RepositoryProvider(create: (_) => AdminRepository()),
          RepositoryProvider(create: (_) => AdminContentRepository()),
          RepositoryProvider(create: (_) => AdminTestRepository()),
        ]
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AuthBloc(authRepository: authRepository)),
          BlocProvider(create: (_) => ThemeCubit()..loadTheme()),
        ],
        child: Builder(builder: (context) {
          final authBloc = context.read<AuthBloc>();

          if (kIsWeb) {
            final webRouter = WebRouter(authBloc: authBloc);
            return MaterialApp.router(
              title: 'Prolab',
              routerConfig: webRouter.router,
              theme: AppTheme.darkTheme,
              debugShowCheckedModeBanner: false,
              localizationsDelegates: [
                // 1. EasyLocalization delegati
                context.localizationDelegates[0],
                // 2. Flutter Global delegatlari (BU YERDA XATO BOR EDI)
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
                // 3. Qoraqalpoq tili uchun maxsus fix
                const FallbackMaterialLocalizationsDelegate(),
                const FallbackCupertinoLocalizationsDelegate(),
              ],
              supportedLocales: context.supportedLocales,
              locale: context.locale,
            );
          } else {
            final appRouter = AppRouter(authBloc: authBloc);
            return BlocBuilder<ThemeCubit, ThemeMode>(
              builder: (context, themeMode) {
                return MaterialApp.router(
                  title: 'Prolab',
                  routerConfig: appRouter.router,
                  localizationsDelegates: [
                    // 1. EasyLocalization delegati
                    context.localizationDelegates[0],
                    // 2. Flutter Global delegatlari (ZARUR)
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                    // 3. Qoraqalpoq tili uchun maxsus fix
                    const FallbackMaterialLocalizationsDelegate(),
                    const FallbackCupertinoLocalizationsDelegate(),
                  ],
                  supportedLocales: context.supportedLocales,
                  locale: context.locale,
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: themeMode,
                  debugShowCheckedModeBanner: false,
                );
              },
            );
          }
        }),
      ),
    );
  }
}