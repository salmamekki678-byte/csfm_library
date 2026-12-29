
import 'package:flutter/material.dart';

import '../../models/loan_model.dart';
import '../../services/loan_service.dart';

class AdminLoansScreen extends StatefulWidget {
  const AdminLoansScreen({super.key});

  @override
  State<AdminLoansScreen> createState() => _AdminLoansScreenState();
}

class _AdminLoansScreenState extends State<AdminLoansScreen> {
  final LoanService _loanService = LoanService();
  final TextEditingController _searchController =
      TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  late final Stream<List<Loan>> _loansStream =
      _loanService.getAllLoans();

  String _selectedStatus = 'Tous';

  final List<String> _statuses = [
    'Tous',
    'En attente',
    'Accepté',
    'Refusé',
    'Retourné',
  ];

  List<Loan> _filterLoans(List<Loan> loans) {
    final query = _searchController.text.toLowerCase().trim();

    return loans.where((loan) {
      final matchesSearch =
          loan.bookTitle.toLowerCase().contains(query) ||
          loan.bookAuthor.toLowerCase().contains(query) ||
          loan.userId.toLowerCase().contains(query);

      final matchesStatus = _selectedStatus == 'Tous' ||
          loan.status == _selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedStatus = 'Tous';
    });
    _searchFocusNode.unfocus();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Accepté':
        return Colors.green;
      case 'Refusé':
        return Colors.red;
      case 'Retourné':
        return Colors.blue;
      case 'En attente':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'Accepté':
        return Icons.check_circle;
      case 'Refusé':
        return Icons.cancel;
      case 'Retourné':
        return Icons.assignment_turned_in;
      case 'En attente':
        return Icons.pending;
      default:
        return Icons.info;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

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
        stream: _loansStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.green),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Erreur : ${snapshot.error}'),
            );
          }

          final loans = snapshot.data ?? [];
          final filteredLoans = _filterLoans(loans);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Rechercher un livre, auteur ou utilisateur...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Colors.green,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                              _searchFocusNode.requestFocus();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              SizedBox(
                height: 48,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: _statuses.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final status = _statuses[index];
                    final selected = _selectedStatus == status;

                    return ChoiceChip(
                      label: Text(status),
                      selected: selected,
                      selectedColor: Colors.green.shade100,
                      onSelected: (_) {
                        setState(() {
                          _selectedStatus = status;
                        });
                      },
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    const Icon(Icons.library_books, color: Colors.green),
                    const SizedBox(width: 8),
                    Text(
                      '${filteredLoans.length} / ${loans.length} demande(s)',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _resetFilters,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Réinitialiser'),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              Expanded(
                child: filteredLoans.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.search_off,
                              size: 60,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              loans.isEmpty
                                  ? 'Aucune demande d’emprunt.'
                                  : 'Aucun résultat trouvé.',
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
                          final loan = filteredLoans[index];
                          return _buildLoanCard(context, loan);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLoanCard(BuildContext context, Loan loan) {
    final color = _statusColor(loan.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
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
                CircleAvatar(
                  backgroundColor: Colors.green.shade100,
                  child: const Icon(
                    Icons.menu_book,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    loan.bookTitle,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text('Auteur : ${loan.bookAuthor}'),
            const SizedBox(height: 5),
            Text('Utilisateur : ${loan.userId}'),

            if (loan.borrowDate != null) ...[
              const SizedBox(height: 5),
              Text(
                'Date d’emprunt : ${_formatDate(loan.borrowDate!)}',
              ),
            ],

            if (loan.returnDate != null) ...[
              const SizedBox(height: 5),
              Text(
                'Date de retour : ${_formatDate(loan.returnDate!)}',
              ),
            ],

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _statusIcon(loan.status),
                    color: color,
                    size: 17,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    loan.status,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            if (loan.status == 'En attente')
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      _updateStatus(context, loan, 'Refusé');
                    },
                    child: const Text(
                      'Refuser',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      _updateStatus(context, loan, 'Accepté');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Accepter'),
                  ),
                ],
              ),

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
