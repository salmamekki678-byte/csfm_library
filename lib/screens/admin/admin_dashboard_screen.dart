
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'admin_books_screen.dart';
import 'admin_loans_screen.dart';
import 'admin_users_screen.dart';
import 'admin_statistics_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  static const Color primaryGreen = Color(0xFF245C3A);
  static const Color backgroundColor = Color(0xFFF5F7F2);

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/',
      (route) => false,
    );
  }

  void _openPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF245C3A),
                    Color(0xFF388E50),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.admin_panel_settings,
                    color: Colors.white,
                    size: 42,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Bienvenue, Administrateur !',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    user?.email ?? 'Administrateur',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Gérez votre bibliothèque scolaire '
                    'facilement depuis cet espace.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Overview
            const Text(
              'Vue d’ensemble',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: primaryGreen,
              ),
            ),
            const SizedBox(height: 14),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.65,
              children: const [
                _OverviewCard(
                  icon: Icons.menu_book,
                  title: 'Livres',
                  subtitle: 'Gestion du catalogue',
                  color: Colors.green,
                ),
                _OverviewCard(
                  icon: Icons.assignment,
                  title: 'Emprunts',
                  subtitle: 'Suivi des demandes',
                  color: Colors.orange,
                ),
                _OverviewCard(
                  icon: Icons.people,
                  title: 'Utilisateurs',
                  subtitle: 'Gestion des comptes',
                  color: Colors.blue,
                ),
                _OverviewCard(
                  icon: Icons.analytics,
                  title: 'Statistiques',
                  subtitle: 'Analyse des activités',
                  color: Colors.purple,
                ),
              ],
            ),

            const SizedBox(height: 28),

            const Text(
              'Gestion de la bibliothèque',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: primaryGreen,
              ),
            ),
            const SizedBox(height: 14),

            _ManagementCard(
              icon: Icons.menu_book,
              title: 'Gestion des livres',
              subtitle: 'Ajouter, modifier et supprimer des livres',
              color: Colors.green,
              onTap: () => _openPage(
                context,
                const AdminBooksScreen(),
              ),
            ),

            _ManagementCard(
              icon: Icons.assignment,
              title: 'Gestion des emprunts',
              subtitle: 'Accepter, refuser et gérer les retours',
              color: Colors.orange,
              onTap: () => _openPage(
                context,
                AdminLoansScreen(),
              ),
            ),

            _ManagementCard(
              icon: Icons.people,
              title: 'Gestion des utilisateurs',
              subtitle: 'Consulter les comptes des utilisateurs',
              color: Colors.blue,
              onTap: () => _openPage(
                context,
                AdminUsersScreen(),
              ),
            ),

            _ManagementCard(
              icon: Icons.bar_chart,
              title: 'Statistiques',
              subtitle: 'Consulter les statistiques de la bibliothèque',
              color: Colors.purple,
              onTap: () => _openPage(
                context,
                const AdminStatisticsScreen(),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _OverviewCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 29),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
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

class _ManagementCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ManagementCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color, size: 26),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            subtitle,
            style: const TextStyle(fontSize: 12),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 17,
          color: Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }
}
