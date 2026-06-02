import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/core/config/build_config.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_state.dart';
import 'package:prolab/features/authentication/data/models/user_model.dart';
import 'package:prolab/data/models/news_model.dart';
import 'package:prolab/data/models/test_model.dart';
import 'package:prolab/features/more/data/models/profession_model.dart';
import 'package:prolab/features/more/data/models/university_model.dart';
import 'package:prolab/features/legal/data/repositories/legal_repository.dart';
import 'package:prolab/landing_page/presentation/screens/landing_screen.dart';
import 'package:prolab/landing_page/presentation/screens/web_legal_screen.dart';
import 'package:prolab/landing_page/presentation/screens/delete_account_web_screen.dart';
import 'package:prolab/admin_panel/presentation/screens/admin_login_screen.dart';
import 'package:prolab/admin_panel/presentation/screens/admin_layout.dart';
import 'package:prolab/admin_panel/presentation/screens/admin_dashboard_screen.dart';
import 'package:prolab/admin_panel/presentation/screens/admin_users_screen.dart';
import 'package:prolab/admin_panel/presentation/screens/admin_user_detail_screen.dart';
import 'package:prolab/admin_panel/presentation/screens/admin_result_detail_screen.dart';
import 'package:prolab/admin_panel/presentation/screens/admin_tests_screen.dart';
import 'package:prolab/admin_panel/presentation/screens/test_editor_screen.dart';
import 'package:prolab/admin_panel/presentation/screens/admin_news_screen.dart';
import 'package:prolab/admin_panel/presentation/screens/news_editor_screen.dart';
import 'package:prolab/admin_panel/presentation/screens/admin_professions_screen.dart';
import 'package:prolab/admin_panel/presentation/screens/profession_editor_screen.dart';
import 'package:prolab/admin_panel/presentation/screens/admin_universities_screen.dart';
import 'package:prolab/admin_panel/presentation/screens/university_editor_screen.dart';
import 'package:prolab/admin_panel/presentation/screens/complex_analysis_settings_screen.dart';
import 'package:prolab/admin_panel/presentation/screens/admin_feedbacks_screen.dart';

class WebRouter {
  final AuthBloc authBloc;

  WebRouter({required this.authBloc});

  List<RouteBase> get _adminRoutes => [
    GoRoute(
      path: '/login',
      builder: (context, state) => const AdminLoginScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) => AdminLayout(child: child),
      routes: [
        GoRoute(path: '/dashboard', builder: (context, state) => const AdminDashboardScreen()),
        GoRoute(path: '/users', builder: (context, state) => const AdminUsersScreen()),
        GoRoute(path: '/users/:userId', builder: (context, state) => AdminUserDetailScreen(user: state.extra as UserModel)),
        GoRoute(path: '/result_detail', builder: (context, state) => AdminResultDetailScreen(data: state.extra as Map<String, dynamic>)),
        GoRoute(path: '/tests', builder: (context, state) => const AdminTestsScreen()),
        GoRoute(path: '/tests/edit/:testId', builder: (context, state) => TestEditorScreen(testId: state.pathParameters['testId']!, existingTest: state.extra as TestModel?)),
        GoRoute(path: '/news', builder: (context, state) => const AdminNewsScreen()),
        GoRoute(path: '/news/edit/:newsId', builder: (context, state) => NewsEditorScreen(newsId: state.pathParameters['newsId']!, existingNews: state.extra as NewsModel?)),
        GoRoute(path: '/professions', builder: (context, state) => const AdminProfessionsScreen()),
        GoRoute(path: '/professions/edit/:profId', builder: (context, state) => ProfessionEditorScreen(profId: state.pathParameters['profId']!, existingProf: state.extra as ProfessionModel?)),
        GoRoute(path: '/universities', builder: (context, state) => const AdminUniversitiesScreen()),
        GoRoute(path: '/universities/edit/:uniId', builder: (context, state) => UniversityEditorScreen(uniId: state.pathParameters['uniId']!, existingUni: state.extra as UniversityModel?)),
        GoRoute(path: '/complex_analysis_settings', builder: (context, state) => const ComplexAnalysisSettingsScreen()),
        GoRoute(path: '/feedbacks', builder: (context, state) => const AdminFeedbacksScreen()),
      ],
    ),
  ];

  List<RouteBase> get _landingRoutes => [
    GoRoute(path: '/', builder: (context, state) => const LandingScreen()),
    GoRoute(path: '/privacy', builder: (context, state) => const WebLegalScreen(type: LegalDocumentType.privacyPolicy)),
    GoRoute(path: '/terms', builder: (context, state) => const WebLegalScreen(type: LegalDocumentType.termsOfService)),
    GoRoute(path: '/delete-account', builder: (context, state) => const DeleteAccountWebScreen()),
  ];

  late final GoRouter router = GoRouter(
    initialLocation: BuildConfig.isAdmin ? '/login' : '/',
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    routes: BuildConfig.isAdmin ? _adminRoutes : _landingRoutes,
    redirect: (BuildContext context, GoRouterState state) {
      if (!BuildConfig.isAdmin) return null;

      final authState = authBloc.state;
      final bool isAuth = authState.status == AuthStatus.authenticated;
      final bool isLoginPage = state.matchedLocation == '/login';

      if (!isAuth) {
        return '/login';
      }

      if (isLoginPage && isAuth) {
        return '/dashboard';
      }

      return null;
    },
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((dynamic _) => notifyListeners());
  }
  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}