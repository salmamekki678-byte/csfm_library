
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';

class AdminStatisticsScreen extends StatelessWidget {
  const AdminStatisticsScreen({super.key});

  Stream<int> _countStream(String collection) {
    return FirebaseFirestore.instance
        .collection(collection)
        .snapshots()
        .map((snapshot) => snapshot.size);
  }

  Stream<int> _filteredCountStream(
    String collection,
    String field,
    dynamic value,
  ) {
    return FirebaseFirestore.instance
        .collection(collection)
        .where(field, isEqualTo: value)
        .snapshots()
        .map((snapshot) => snapshot.size);
  }

  Stream<Map<String, int>> _loanStatsStream() {
    return FirebaseFirestore.instance
        .collection('loans')
        .snapshots()
        .map((snapshot) {
      int pending = 0;
      int accepted = 0;
      int refused = 0;
      int returned = 0;

      for (final doc in snapshot.docs) {
        final status = doc.data()['status'];

        if (status == 'En attente') {
          pending++;
        } else if (status == 'Accepté') {
          accepted++;
        } else if (status == 'Refusé') {
          refused++;
        } else if (status == 'Retourné') {
          returned++;
        }
      }

      return {
        'En attente': pending,
        'Accepté': accepted,
        'Refusé': refused,
        'Retourné': returned,
      };
    });
  }

  Widget _buildStatCard({
    required String title,
    required IconData icon,
    required Color color,
    required Stream<int> stream,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, color: color, size: 35),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  StreamBuilder<int>(
                    stream: stream,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Text('Erreur de chargement');
                      }

                      if (!snapshot.hasData) {
                        return const SizedBox(
                          height: 25,
                          width: 25,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        );
                      }

                      return Text(
                        '${snapshot.data}',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(Color color, String title, int value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 13,
            height: 13,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(title)),
          Text(
            '$value',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildLoanChart() {
    return StreamBuilder<Map<String, int>>(
      stream: _loanStatsStream(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Erreur de chargement du graphique'),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final stats = snapshot.data!;

        final pending = stats['En attente'] ?? 0;
        final accepted = stats['Accepté'] ?? 0;
        final refused = stats['Refusé'] ?? 0;
        final returned = stats['Retourné'] ?? 0;

        final total = pending + accepted + refused + returned;

        if (total == 0) {
          return const Padding(
            padding: EdgeInsets.all(30),
            child: Center(
              child: Text('Aucune demande disponible'),
            ),
          );
        }

        return Column(
          children: [
            SizedBox(
              height: 230,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 45,
                  sections: [
                    if (pending > 0)
                      PieChartSectionData(
                        value: pending.toDouble(),
                        color: Colors.orange,
                        title: '$pending',
                        radius: 65,
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    if (accepted > 0)
                      PieChartSectionData(
                        value: accepted.toDouble(),
                        color: Colors.green,
                        title: '$accepted',
                        radius: 65,
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    if (refused > 0)
                      PieChartSectionData(
                        value: refused.toDouble(),
                        color: Colors.red,
                        title: '$refused',
                        radius: 65,
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    if (returned > 0)
                      PieChartSectionData(
                        value: returned.toDouble(),
                        color: Colors.blue,
                        title: '$returned',
                        radius: 65,
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildLegend(Colors.orange, 'En attente', pending),
            _buildLegend(Colors.green, 'Acceptées', accepted),
            _buildLegend(Colors.red, 'Refusées', refused),
            _buildLegend(Colors.blue, 'Retournées', returned),
            const Divider(),
            _buildLegend(Colors.grey, 'Total', total),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F2),
      appBar: AppBar(
        title: const Text('Statistiques'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tableau de bord statistique',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Vue générale de la bibliothèque',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            _buildStatCard(
              title: 'Total des livres',
              icon: Icons.menu_book,
              color: Colors.green,
              stream: _countStream('books'),
            ),

            _buildStatCard(
              title: 'Livres disponibles',
              icon: Icons.library_add_check,
              color: Colors.teal,
              stream: _filteredCountStream(
                'books',
                'isAvailable',
                true,
              ),
            ),

            _buildStatCard(
              title: 'Livres empruntés',
              icon: Icons.bookmark,
              color: Colors.deepOrange,
              stream: _filteredCountStream(
                'books',
                'isAvailable',
                false,
              ),
            ),

            _buildStatCard(
              title: 'Total des utilisateurs',
              icon: Icons.people,
              color: Colors.blue,
              stream: _countStream('users'),
            ),

            _buildStatCard(
              title: 'Demandes en attente',
              icon: Icons.hourglass_empty,
              color: Colors.orange,
              stream: _filteredCountStream(
                'loans',
                'status',
                'En attente',
              ),
            ),

            _buildStatCard(
              title: 'Emprunts acceptés',
              icon: Icons.check_circle,
              color: Colors.green,
              stream: _filteredCountStream(
                'loans',
                'status',
                'Accepté',
              ),
            ),

            _buildStatCard(
              title: 'Demandes refusées',
              icon: Icons.cancel,
              color: Colors.red,
              stream: _filteredCountStream(
                'loans',
                'status',
                'Refusé',
              ),
            ),

            _buildStatCard(
              title: 'Livres retournés',
              icon: Icons.assignment_return,
              color: Colors.blue,
              stream: _filteredCountStream(
                'loans',
                'status',
                'Retourné',
              ),
            ),

            _buildStatCard(
              title: 'Total des demandes',
              icon: Icons.assignment,
              color: Colors.purple,
              stream: _countStream('loans'),
            ),

            const SizedBox(height: 25),

            const Text(
              'Répartition des demandes',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _buildLoanChart(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
