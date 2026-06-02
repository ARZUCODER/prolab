import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:prolab/features/authentication/data/repositories/auth_repository.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:prolab/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:prolab/features/profile/presentation/bloc/profile_state.dart';
import 'package:prolab/features/profile/presentation/widgets/profile_widgets.dart';
import 'package:prolab/features/user_profile/data/repositories/user_repository.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProfileCubit(
        authBloc: context.read<AuthBloc>(),
        userRepository: context.read<UserRepository>(),
        authRepository: context.read<AuthRepository>(),
      ),
      child: const ProfileView(),
    );
  }
}

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state.status == ProfileStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text((state.errorMessage ?? 'error_generic').tr()),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      },
      child: Stack(
        children: [
          const _ProfileBody(),
          BlocBuilder<ProfileCubit, ProfileState>(
            buildWhen: (prev, curr) => prev.status != curr.status,
            builder: (context, state) {
              if (state.status == ProfileStatus.loading) {
                return Container(
                  color: Colors.black.withOpacity(0.7),
                  width: double.infinity,
                  height: double.infinity,
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody();

  @override
  Widget build(BuildContext context) {
    final user = context.select((ProfileCubit cubit) => cubit.state.user);

    if (user.isEmpty) {
      return const SizedBox.shrink();
    }

    final registrationDate = user.createdAt != null
        ? DateFormat('dd.MM.yyyy').format(user.createdAt!.toDate())
        : 'N/A';

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
            'bottom_nav_profile'.tr(),
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface)
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        child: Column(
          children: [
            ProfileHeaderCard(user: user),
            const SizedBox(height: 24),
            InfoCard(user: user, registrationDate: registrationDate),
            const SizedBox(height: 24),
            const ActionsCard(),
            const SizedBox(height: 24),
            const DangerZoneCard(),
            const SizedBox(height: 32),
            const SocialLinksSection(),
          ],
        ),
      ),
    );
  }
}