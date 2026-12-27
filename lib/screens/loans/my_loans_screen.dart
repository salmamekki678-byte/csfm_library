
import 'package:flutter/material.dart';

import '../../models/loan_model.dart';
import '../../services/loan_service.dart';

class MyLoansScreen extends StatefulWidget {
  const MyLoansScreen({super.key});

  @override
  State<MyLoansScreen> createState() => _MyLoansScreenState();
}

class _MyLoansScreenState extends State<MyLoansScreen> {
  final LoanService _loanService = LoanService();

  String _selectedFilter = 'Tous';

  final List<String> _filters = [
    'Tous',
    'En attente',
    'Accepté',
    'Refusé',
    'Retourné',
  ];

  String _formatDate(DateTime? date) {
    if (date == null) return 'Non définie';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Accepté':
        return Colors.green;
      case 'Refusé':
        return Colors.red;
      case 'En attente':
        return Colors.orange;
      case 'Retourné':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Widget _buildLoanCard(Loan loan) {
    final statusColor = _getStatusColor(loan.status);

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.menu_book,
                    color: Colors.green,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loan.bookTitle,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Auteur : ${loan.bookAuthor}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 25),
            _buildDateRow(
              'Date de demande',
              _formatDate(loan.requestDate),
            ),
            _buildDateRow(
              'Date d’emprunt',
              _formatDate(loan.borrowDate),
            ),
            _buildDateRow(
              'Date de retour',
              _formatDate(loan.returnDate),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text(
                  'Statut : ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    loan.status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_today,
            size: 17,
            color: Colors.green,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(label)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter;

          return ChoiceChip(
            label: Text(filter),
            selected: isSelected,
            selectedColor: Colors.green,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w600,
            ),
            onSelected: (_) {
              setState(() {
                _selectedFilter = filter;
              });
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F2),
      appBar: AppBar(
        title: const Text(
          'Mes Emprunts',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Loan>>(
        stream: _loanService.getMyLoans(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.green),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Erreur de chargement : ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final loans = snapshot.data ?? [];

          // Trier les emprunts du plus récent au plus ancien.
          final sortedLoans = List<Loan>.from(loans)
            ..sort(
              (a, b) => b.requestDate.compareTo(a.requestDate),
            );

          // Appliquer le filtre après le tri.
          final filteredLoans = _selectedFilter == 'Tous'
              ? sortedLoans
              : sortedLoans
                  .where((loan) => loan.status == _selectedFilter)
                  .toList();

          return Column(
            children: [
              const SizedBox(height: 12),
              _buildFilters(),
              const SizedBox(height: 12),
              Expanded(
                child: filteredLoans.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.filter_list_off,
                              size: 60,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _selectedFilter == 'Tous'
                                  ? 'Aucun emprunt pour le moment.'
                                  : 'Aucun emprunt avec ce statut.',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredLoans.length,
                        itemBuilder: (context, index) {
                          return _buildLoanCard(filteredLoans[index]);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
