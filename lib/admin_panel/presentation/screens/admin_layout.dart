import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_event.dart';
import 'package:prolab/presentation/widgets/cyber_background.dart';

class AdminLayout extends StatelessWidget {
  final Widget child;

  const AdminLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CyberBackground(
        child: Row(
          children: [
            ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  width: 260,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    border: const Border(right: BorderSide(color: Colors.white10)),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 40),
                      const Text(
                        "PROLAB ADMIN",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                          letterSpacing: 3,
                          shadows: [Shadow(color: Color(0xFF00F0FF), blurRadius: 10)],
                        ),
                      ),
                      const SizedBox(height: 50),

                      _AdminMenuItem(title: "dashboard_title".tr(), icon: Icons.dashboard_outlined, route: '/dashboard'),
                      _AdminMenuItem(title: "admin_users".tr(), icon: Icons.people_outline, route: '/users'),
                      _AdminMenuItem(title: "admin_tests".tr(), icon: Icons.quiz_outlined, route: '/tests'),
                      _AdminMenuItem(title: "settings_ai_title".tr(), icon: Icons.psychology, route: '/complex_analysis_settings'),

                      _FeedbackMenuItem(),

                      _AdminMenuItem(title: "admin_news".tr(), icon: Icons.article_outlined, route: '/news'),
                      _AdminMenuItem(title: "admin_professions".tr(), icon: Icons.work_outline, route: '/professions'),
                      _AdminMenuItem(title: "admin_universities".tr(), icon: Icons.school_outlined, route: '/universities'),

                      const Spacer(),
                      _LogoutButton(),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),

            Expanded(
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedbackMenuItem extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final String location = GoRouterState.of(context).matchedLocation;
    final bool isSelected = location.startsWith('/feedbacks');
    final color = isSelected ? const Color(0xFF00F0FF) : Colors.white70;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('feedbacks')
          .where('isRead', isEqualTo: false)
          .snapshots(),
      builder: (context, snapshot) {
        int count = 0;
        if (snapshot.hasData) {
          count = snapshot.data!.docs.length;
        }

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: isSelected
              ? BoxDecoration(
            color: const Color(0xFF00F0FF).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.3)),
          )
              : null,
          child: ListTile(
            leading: Icon(Icons.feedback_outlined, color: color),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("admin_feedback_menu".tr()),
                if (count > 0)
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      count > 99 ? '99+' : count.toString(),
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
            titleTextStyle: TextStyle(
              color: color,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              letterSpacing: 0.5,
            ),
            onTap: () => context.go('/feedbacks'),
          ),
        );
      },
    );
  }
}

class _AdminMenuItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final String route;

  const _AdminMenuItem({required this.title, required this.icon, required this.route});

  @override
  Widget build(BuildContext context) {
    final String location = GoRouterState.of(context).matchedLocation;
    final bool isSelected = location.startsWith(route);

    final color = isSelected ? const Color(0xFF00F0FF) : Colors.white70;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: isSelected
          ? BoxDecoration(
        color: const Color(0xFF00F0FF).withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.3)),
      )
          : null,
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(
          title,
          style: TextStyle(
            color: color,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            letterSpacing: 0.5,
          ),
        ),
        onTap: () => context.go(route),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.logout, color: Colors.redAccent),
      title: Text("profile_logout".tr(), style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
      onTap: () {
        context.read<AuthBloc>().add(AuthLogoutRequested());
      },
    );
  }
}