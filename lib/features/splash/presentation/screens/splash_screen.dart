import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_state.dart';
import 'package:prolab/features/splash/presentation/bloc/splash_cubit.dart';
import 'package:prolab/features/splash/presentation/bloc/splash_state.dart';
import 'package:prolab/presentation/widgets/background_wrapper.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SplashCubit(),
      child: const SplashView(),
    );
  }
}

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  static const Color cyberBlue = Color(0xFF00F0FF);

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listener: (context, state) {
        if (state.status == SplashStatus.authentication) {
          final authState = context.read<AuthBloc>().state;
          if (authState.status == AuthStatus.authenticated) {
            context.go('/home');
          } else {
            context.go('/login');
          }
        }
      },
      child: const BackgroundWrapper(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: SpinKitSpinningLines(
              color: cyberBlue,
              size: 80.0,
              lineWidth: 4.0,
              duration: Duration(milliseconds: 2000),
            ),
          ),
        ),
      ),
    );
  }
}