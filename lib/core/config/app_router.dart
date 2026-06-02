import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/data/models/news_model.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_state.dart';
import 'package:prolab/features/authentication/presentation/screens/forgot_password_screen.dart';
import 'package:prolab/features/authentication/presentation/screens/login_screen.dart';
import 'package:prolab/features/authentication/presentation/screens/signup_screen.dart';
import 'package:prolab/features/history/presentation/screens/history_screen.dart';
import 'package:prolab/features/legal/data/repositories/legal_repository.dart';
import 'package:prolab/features/legal/presentation/screens/legal_document_screen.dart';
import 'package:prolab/features/main_navigation/presentation/screens/main_navigation_screen.dart';
import 'package:prolab/features/more/data/models/profession_model.dart';
import 'package:prolab/features/more/data/models/university_model.dart';
import 'package:prolab/features/more/presentation/screens/content_detail_screen.dart';
import 'package:prolab/features/more/presentation/screens/more_screen.dart';
import 'package:prolab/features/more/presentation/screens/professions_screen.dart';
import 'package:prolab/features/more/presentation/screens/universities_screen.dart';
import 'package:prolab/features/news/presentation/screens/news_detail_screen.dart';
import 'package:prolab/features/payment/presentation/screens/payment_screen.dart';
import 'package:prolab/features/profile/presentation/screens/feedback_screen.dart';
import 'package:prolab/features/results/presentation/screens/complex_analysis_intro_screen.dart';
import 'package:prolab/features/results/presentation/screens/results_screen.dart';
import 'package:prolab/features/splash/presentation/screens/splash_screen.dart';
import 'package:prolab/features/test_taking/presentation/screens/test_intro_screen.dart';
import 'package:prolab/features/test_taking/presentation/screens/test_taking_screen.dart';
import 'package:prolab/features/webview/presentation/screens/xalfa_webview_screen.dart';
import 'package:prolab/presentation/widgets/background_wrapper.dart';

class AppRouter {
  final AuthBloc authBloc;

  AppRouter({required this.authBloc});

  late final GoRouter router = GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/signup', builder: (context, state) => const SignUpScreen()),
      GoRoute(path: '/forgot_password', builder: (context, state) => const ForgotPasswordScreen()),
      GoRoute(path: '/home', builder: (context, state) => const MainNavigationScreen()),
      GoRoute(path: '/history', builder: (context, state) => const HistoryScreen()),
      GoRoute(path: '/feedback', builder: (context, state) => const FeedbackScreen()),
      GoRoute(path: '/professions', builder: (context, state) => const ProfessionsScreen()),
      GoRoute(path: '/universities', builder: (context, state) => const UniversitiesScreen()),
      GoRoute(
          path: '/profession_detail',
          builder: (context, state) => ContentDetailScreen(content: state.extra as ProfessionModel)),
      GoRoute(
          path: '/university_detail',
          builder: (context, state) => ContentDetailScreen(content: state.extra as UniversityModel)),
      GoRoute(
          path: '/test_intro',
          builder: (context, state) => BackgroundWrapper(child: TestIntroScreen(test: state.extra as TestModel))),
      GoRoute(
          path: '/test_taking',
          builder: (context, state) => BackgroundWrapper(child: TestTakingScreen(test: state.extra as TestModel))),
      GoRoute(
          path: '/payment',
          builder: (context, state) {
            final args = state.extra as Map<String, dynamic>;
            return PaymentScreen(resultId: args['resultId'], test: args['test']);
          }),
      GoRoute(
          path: '/results/:resultId',
          builder: (context, state) => ResultsScreen(resultId: state.pathParameters['resultId']!)),
      GoRoute(
          path: '/complex_analysis',
          builder: (context, state) => const ComplexAnalysisIntroScreen()),
      GoRoute(
          path: '/legal/:docType',
          builder: (context, state) {
            final docType = state.pathParameters['docType'] == 'terms'
                ? LegalDocumentType.termsOfService
                : LegalDocumentType.privacyPolicy;
            return LegalDocumentScreen(documentType: docType);
          }),
      GoRoute(
          path: '/news_detail',
          builder: (context, state) => BackgroundWrapper(child: NewsDetailScreen(news: state.extra as NewsModel))),
      GoRoute(
        path: '/xalfa',
        builder: (context, state) {
          final url = state.extra as String? ?? "https://myprolab.uz";
          return XalfaWebViewScreen(url: url);
        },
      ),
    ],
    redirect: (BuildContext context, GoRouterState state) {
      final authState = authBloc.state;
      final location = state.matchedLocation;

      if (authState.status == AuthStatus.unknown) {
        return null;
      }

      final isAuthenticated = authState.status == AuthStatus.authenticated && authState.user.isNotEmpty;
      final isAuthFlowPage = location == '/' || location == '/login' || location == '/signup';
      final isLegalPage = location.startsWith('/legal');

      if (!isAuthenticated) {
        if (isAuthFlowPage || isLegalPage) {
          return null;
        }
        return '/login';
      }

      if (isAuthenticated) {
        if (isAuthFlowPage) {
          return '/home';
        }
      }

      return null;
    },
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
          (dynamic _) => notifyListeners(),
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}