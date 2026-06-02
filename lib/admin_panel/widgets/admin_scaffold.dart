import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminScaffold extends StatelessWidget {
  final Widget child;
  final String title;

  const AdminScaffold({super.key, required this.child, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E), // To'q fon
      body: Row(
        children: [
          // --- SIDEBAR ---
          Container(
            width: 250,
            color: const Color(0xFF252525),
            child: Column(
              children: [
                const SizedBox(height: 30),
                const Text("PROLAB ADMIN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
                const SizedBox(height: 50),
                _AdminMenuItem(icon: Icons.dashboard, title: "Dashboard", route: '/admin/dashboard'),
                _AdminMenuItem(icon: Icons.people, title: "Foydalanuvchilar", route: '/admin/users'),
                _AdminMenuItem(icon: Icons.quiz, title: "Testlar", route: '/admin/tests'),
                _AdminMenuItem(icon: Icons.newspaper, title: "Yangiliklar", route: '/admin/news'),
                _AdminMenuItem(icon: Icons.school, title: "Universitetlar", route: '/admin/universities'),
                const Spacer(),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text("Chiqish", style: TextStyle(color: Colors.red)),
                  onTap: () => context.go('/'),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // --- MAIN CONTENT ---
          Expanded(
            child: Column(
              children: [
                AppBar(
                  title: Text(title),
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  actions: const [Padding(padding: EdgeInsets.all(16.0), child: Icon(Icons.account_circle))],
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: child, // Sahifa kontenti shu yerda
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String route;

  const _AdminMenuItem({required this.icon, required this.title, required this.route});

  @override
  Widget build(BuildContext context) {
    final bool isSelected = GoRouterState.of(context).matchedLocation == route;
    return ListTile(
      leading: Icon(icon, color: isSelected ? Colors.blue : Colors.white70),
      title: Text(title, style: TextStyle(color: isSelected ? Colors.blue : Colors.white70)),
      onTap: () => context.go(route),
      selected: isSelected,
      selectedTileColor: Colors.blue.withOpacity(0.1),
    );
  }
}