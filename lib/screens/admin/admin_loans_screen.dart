
import 'package:flutter/material.dart';

import '../../models/loan_model.dart';
import '../../services/loan_service.dart';

class AdminLoansScreen extends StatelessWidget {
  AdminLoansScreen({super.key});

  final LoanService _loanService = LoanService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F2),
      appBar: AppBar(
        title: const Text('Gestion des emprunts'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Loan>>(
        stream: _loanService.getAllLoans(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.green,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Erreur : ${snapshot.error}'),
            );
          }

          final loans = snapshot.data ?? [];

          if (loans.isEmpty) {
            return const Center(
              child: Text('Aucune demande d’emprunt.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: loans.length,
            itemBuilder: (context, index) {
              final loan = loans[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loan.bookTitle,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Auteur : ${loan.bookAuthor}'),
                      Text('Utilisateur : ${loan.userId}'),
                      Text('Statut : ${loan.status}'),
                      if (loan.borrowDate != null)
                        Text(
                          'Date d’emprunt : ${loan.borrowDate!.day}/'
                          '${loan.borrowDate!.month}/'
                          '${loan.borrowDate!.year}',
                        ),
                      if (loan.returnDate != null)
                        Text(
                          'Date de retour : ${loan.returnDate!.day}/'
                          '${loan.returnDate!.month}/'
                          '${loan.returnDate!.year}',
                        ),
                      const SizedBox(height: 14),

                      // Actions pour une demande en attente
                      if (loan.status == 'En attente')
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                _updateStatus(
                                  context,
                                  loan,
                                  'Refusé',
                                );
                              },
                              child: const Text(
                                'Refuser',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () {
                                _updateStatus(
                                  context,
                                  loan,
                                  'Accepté',
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Accepter'),
                            ),
                          ],
                        ),

                      // Action pour retourner un livre
                      if (loan.status == 'Accepté')
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              _returnLoan(context, loan);
                            },
                            icon: const Icon(Icons.assignment_return),
                            label: const Text('Retourner le livre'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _updateStatus(
    BuildContext context,
    Loan loan,
    String status,
  ) async {
    try {
      await _loanService.updateLoanStatus(loan.id, status);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'Accepté'
                ? 'Demande acceptée avec succès !'
                : 'Demande refusée.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _returnLoan(
    BuildContext context,
    Loan loan,
  ) async {
    try {
      await _loanService.returnLoan(loan.id);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Livre retourné avec succès !'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
