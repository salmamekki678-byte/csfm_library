
import 'package:flutter/material.dart';

import '../../models/book_model.dart';
import '../../services/loan_service.dart';

class BookDetailsScreen extends StatefulWidget {
  final Book book;

  const BookDetailsScreen({
    super.key,
    required this.book,
  });

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  final LoanService _loanService = LoanService();
  bool _isLoading = false;

  Future<void> _requestLoan() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _loanService.requestLoan(
        bookId: widget.book.id,
        bookTitle: widget.book.title,
        bookAuthor: widget.book.author,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Votre demande a été envoyée avec succès !'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F2),
      appBar: AppBar(
        title: const Text('Détails du document'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: book.imageUrl.isNotEmpty
                    ? Image.network(
                        book.imageUrl,
                        height: 250,
                        width: 180,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _buildPlaceholder(),
                      )
                    : _buildPlaceholder(),
              ),
            ),
            const SizedBox(height: 25),

            Center(
              child: Text(
                book.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),

            Center(
              child: Text(
                'Par ${book.author}',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 25),

            _buildInfo(
              Icons.library_books,
              'Type',
              book.type,
            ),
            _buildInfo(
              Icons.category,
              'Catégorie',
              book.category,
            ),
            _buildInfo(
              Icons.calendar_today,
              'Année de publication',
              book.year.toString(),
            ),
            _buildInfo(
              Icons.check_circle,
              'Disponibilité',
              book.isAvailable ? 'Disponible' : 'Indisponible',
              color: book.isAvailable ? Colors.green : Colors.red,
            ),

            const SizedBox(height: 20),
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            Text(
              book.description.isNotEmpty
                  ? book.description
                  : 'Aucune description disponible.',
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: book.isAvailable && !_isLoading
                    ? _requestLoan
                    : null,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.bookmark_add),
                label: Text(
                  _isLoading
                      ? 'Envoi en cours...'
                      : book.isAvailable
                          ? 'Demander un emprunt'
                          : 'Document indisponible',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade400,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      height: 250,
      width: 180,
      color: Colors.green.shade50,
      child: const Icon(
        Icons.menu_book,
        size: 80,
        color: Colors.green,
      ),
    );
  }

  Widget _buildInfo(
    IconData icon,
    String label,
    String value, {
    Color color = Colors.black87,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: Colors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$label : $value',
              style: TextStyle(
                fontSize: 16,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
