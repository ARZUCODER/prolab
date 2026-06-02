import 'dart:ui';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/core/services/remote_config_service.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_state.dart';
import 'package:prolab/features/authentication/presentation/widgets/profile_setup_widget.dart';
import 'package:prolab/features/home/presentation/screens/home_screen.dart';
import 'package:prolab/features/main_navigation/presentation/bloc/main_navigation_cubit.dart';
import 'package:prolab/features/main_navigation/presentation/bloc/main_navigation_state.dart';
import 'package:prolab/features/more/presentation/screens/more_screen.dart';
import 'package:prolab/features/news/presentation/screens/news_screen.dart';
import 'package:prolab/features/profile/presentation/screens/profile_screen.dart';
import 'package:prolab/presentation/widgets/background_wrapper.dart';
import 'package:prolab/presentation/widgets/offline_banner.dart';

class MainNavigationScreen extends StatelessWidget {
  const MainNavigationScreen({super.key});

  final List<Widget> _screens = const [
    HomeScreen(),
    NewsScreen(),
    MoreScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final remoteConfig = RemoteConfigService();

    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) => previous.user.isProfileComplete != current.user.isProfileComplete,
      builder: (context, authState) {
        if (authState.user.isNotEmpty && !authState.user.isProfileComplete) {
          return const ProfileSetupWidget();
        }

        return BlocProvider(
          create: (context) => MainNavigationCubit(),
          child: BlocBuilder<MainNavigationCubit, MainNavigationState>(
            builder: (context, state) {
              return OfflineBanner(
                child: BackgroundWrapper(
                  useSafeArea: false,
                  child: Scaffold(
                    backgroundColor: Colors.transparent,
                    extendBody: true,
                    body: IndexedStack(
                      index: state.index,
                      children: _screens,
                    ),

                    bottomNavigationBar: Container(
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                      height: 84,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                            color: isDarkMode
                                ? Colors.white.withOpacity(0.1)
                                : Colors.white.withOpacity(0.5),
                            width: 1
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          )
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                          child: BottomAppBar(
                            color: isDarkMode
                                ? Colors.black.withOpacity(0.6)
                                : Colors.white.withOpacity(0.7),
                            elevation: 0,
                            height: 84,
                            padding: EdgeInsets.zero,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: _NavBarItem(
                                    icon: Icons.home_outlined,
                                    activeIcon: Icons.home,
                                    label: 'bottom_nav_home'.tr(),
                                    index: 0,
                                    currentIndex: state.index,
                                    onTap: (i) => context.read<MainNavigationCubit>().changePage(i),
                                  ),
                                ),

                                Expanded(
                                  child: _NavBarItem(
                                    icon: Icons.notifications_none_outlined,
                                    activeIcon: Icons.notifications,
                                    label: 'bottom_nav_news'.tr(),
                                    index: 1,
                                    currentIndex: state.index,
                                    onTap: (i) => context.read<MainNavigationCubit>().changePage(i),
                                  ),
                                ),

                                if (remoteConfig.showCenterButton)
                                  SizedBox(
                                    width: 70,
                                    child: Center(
                                      child: _PremiumCenterButton(
                                        label: "label_ai_analysis_short".tr(),
                                        onTap: () {
                                          context.push('/complex_analysis');
                                        },
                                      ),
                                    ),
                                  )
                                else
                                  const SizedBox(width: 20),

                                Expanded(
                                  child: _NavBarItem(
                                    icon: Icons.apps_outlined,
                                    activeIcon: Icons.apps,
                                    label: 'bottom_nav_more'.tr(),
                                    index: 2,
                                    currentIndex: state.index,
                                    onTap: (i) => context.read<MainNavigationCubit>().changePage(i),
                                  ),
                                ),

                                Expanded(
                                  child: _NavBarItem(
                                    icon: Icons.person_outline,
                                    activeIcon: Icons.person,
                                    label: 'bottom_nav_profile'.tr(),
                                    index: 3,
                                    currentIndex: state.index,
                                    onTap: (i) => context.read<MainNavigationCubit>().changePage(i),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _PremiumCenterButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _PremiumCenterButton({required this.label, required this.onTap});

  @override
  State<_PremiumCenterButton> createState() => _PremiumCenterButtonState();
}

class _PremiumCenterButtonState extends State<_PremiumCenterButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut)
    );

    _glowAnimation = Tween<double>(begin: 6.0, end: 16.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut)
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.scale(
                scale: _scaleAnimation.value,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00E5FF),
                        Color(0xFF007BFF),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00E5FF).withOpacity(0.5),
                        blurRadius: _glowAnimation.value,
                        spreadRadius: 2,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.psychology,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ),

              if (widget.label.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    widget.label,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                        shadows: [
                          Shadow(color: Colors.black, blurRadius: 4),
                          Shadow(color: Color(0xFF00E5FF), blurRadius: 8),
                        ]
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int index;
  final int currentIndex;
  final Function(int) onTap;

  const _NavBarItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = index == currentIndex;
    final color = isSelected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.onSurface.withOpacity(0.5);

    return InkWell(
      onTap: () => onTap(index),
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(isSelected ? activeIcon : icon, color: color, size: 26),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}