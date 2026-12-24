
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'admin_books_screen.dart';
import 'admin_loans_screen.dart';
import 'admin_users_screen.dart';
import 'admin_statistics_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F2),
      appBar: AppBar(
        title: const Text('Administration'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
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
            const Text(
              'Bienvenue, Administrateur !',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Gestion de la bibliothèque scolaire',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 25),

            // Gestion des livres
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.menu_book,
                  color: Colors.green,
                  size: 35,
                ),
                title: const Text('Gestion des livres'),
                subtitle: const Text(
                  'Ajouter, modifier et supprimer des livres',
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminBooksScreen(),
                    ),
                  );
                },
              ),
            ),

            // Gestion des emprunts
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.assignment,
                  color: Colors.green,
                  size: 35,
                ),
                title: const Text('Gestion des emprunts'),
                subtitle: const Text(
                  'Accepter ou refuser les demandes',
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AdminLoansScreen(),
                    ),
                  );
                },
              ),
            ),

            // Gestion des utilisateurs
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.people,
                  color: Colors.green,
                  size: 35,
                ),
                title: const Text('Gestion des utilisateurs'),
                subtitle: const Text('Consulter les comptes'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AdminUsersScreen(),
                    ),
                  );
                },
              ),
            ),

            // Statistiques
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.bar_chart,
                  color: Colors.green,
                  size: 35,
                ),
                title: const Text('Statistiques'),
                subtitle: const Text(
                  'Consulter les statistiques de la bibliothèque',
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminStatisticsScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
