
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const Color primaryGreen = Color(0xFF2E7D5B);
  static const Color backgroundColor = Color(0xFFF5F7F6);

  String getUserValue(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return 'Non renseigné';
  }

  Widget buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: primaryGreen.withValues(alpha: 0.10),
            child: Icon(icon, color: primaryGreen),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Aucun utilisateur connecté')),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Mon Profil',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: primaryGreen,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: primaryGreen),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Erreur lors du chargement du profil'),
            );
          }

          final data = snapshot.data?.data() ?? {};

          final name = getUserValue(
            data,
            ['name', 'fullName', 'displayName', 'nom'],
          );

          final email = user.email ?? 'Non renseigné';

          final accountType = getUserValue(
            data,
            ['accountType', 'role'],
          );

          final phone = getUserValue(
            data,
            ['phone', 'telephone', 'phoneNumber'],
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 15),
                CircleAvatar(
                  radius: 48,
                  backgroundColor: primaryGreen.withValues(alpha: 0.12),
                  child: const Icon(
                    Icons.person,
                    size: 55,
                    color: primaryGreen,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  name == 'Non renseigné' ? 'Mon compte' : name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  email,
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 30),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Informations personnelles',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: primaryGreen,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                buildInfoCard(
                  icon: Icons.person_outline,
                  title: 'Nom complet',
                  value: name,
                ),
                buildInfoCard(
                  icon: Icons.email_outlined,
                  title: 'Adresse e-mail',
                  value: email,
                ),
                buildInfoCard(
                  icon: Icons.phone_outlined,
                  title: 'Téléphone',
                  value: phone,
                ),
                buildInfoCard(
                  icon: Icons.badge_outlined,
                  title: 'Type de compte',
                  value: accountType,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
