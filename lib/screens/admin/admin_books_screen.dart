
import 'package:flutter/material.dart';

import '../../models/book_model.dart';
import '../../services/book_service.dart';
import 'admin_add_book_screen.dart';

class AdminBooksScreen extends StatefulWidget {
  const AdminBooksScreen({super.key});

  @override
  State<AdminBooksScreen> createState() => _AdminBooksScreenState();
}

class _AdminBooksScreenState extends State<AdminBooksScreen> {
  final BookService _bookService = BookService();

  final TextEditingController _searchController =
      TextEditingController();

  final FocusNode _searchFocusNode = FocusNode();

  late final Stream<List<Book>> _booksStream =
      _bookService.getBooks();

  final List<String> _documentTypes = [
    'Tous',
    'Livre',
    'Magazine',
    'DVD',
    'Revue',
    'Support pédagogique',
  ];

  String _selectedType = 'Tous';
  String _selectedAvailability = 'Tous';

  Future<void> _openAddBook() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminAddBookScreen(),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      _showMessage('Document ajouté avec succès !');
    }
  }

  Future<void> _openEditBook(Book book) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AdminAddBookScreen(book: book),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      _showMessage('Document modifié avec succès !');
    }
  }

  Future<void> _deleteBook(Book book) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer le document'),
        content: Text(
          'Voulez-vous vraiment supprimer "${book.title}" ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _bookService.deleteBook(book.id);

      if (!mounted) return;

      _showMessage('Document supprimé avec succès !');
    } catch (e) {
      if (!mounted) return;

      _showMessage('Erreur : $e', isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  List<Book> _filterBooks(List<Book> books) {
    final query = _searchController.text.trim().toLowerCase();

    return books.where((book) {
      final matchesSearch =
          book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query);

      final matchesType = _selectedType == 'Tous' ||
          book.type == _selectedType;

      final matchesAvailability =
          _selectedAvailability == 'Tous' ||
          (_selectedAvailability == 'Disponibles' &&
              book.isAvailable) ||
          (_selectedAvailability == 'Indisponibles' &&
              !book.isAvailable);

      return matchesSearch &&
          matchesType &&
          matchesAvailability;
    }).toList();
  }

  void _resetFilters() {
    _searchController.clear();

    setState(() {
      _selectedType = 'Tous';
      _selectedAvailability = 'Tous';
    });

    _searchFocusNode.unfocus();
  }

  IconData _getBookIcon(String type) {
    switch (type) {
      case 'DVD':
        return Icons.movie;
      case 'Magazine':
      case 'Revue':
        return Icons.article;
      case 'Support pédagogique':
        return Icons.school;
      default:
        return Icons.menu_book;
    }
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recherche et filtres',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),

          TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.search,
            onChanged: (_) {
              setState(() {});
            },
            decoration: InputDecoration(
              hintText: 'Titre ou auteur...',
              prefixIcon: const Icon(
                Icons.search,
                color: Colors.green,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                        _searchFocusNode.requestFocus();
                      },
                      icon: const Icon(Icons.close),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Colors.green,
                  width: 2,
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          const Text(
            'Type de document',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),

          DropdownButtonFormField<String>(
            initialValue: _selectedType,
            isExpanded: true,
            decoration: InputDecoration(
              prefixIcon: const Icon(
                Icons.library_books,
                color: Colors.green,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: _documentTypes.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(type),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedType = value;
                });
              }
            },
          ),

          const SizedBox(height: 14),

          const Text(
            'Disponibilité',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),

          Wrap(
            spacing: 8,
            children: [
              _buildAvailabilityChip('Tous'),
              _buildAvailabilityChip('Disponibles'),
              _buildAvailabilityChip('Indisponibles'),
            ],
          ),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _resetFilters,
              icon: const Icon(Icons.refresh),
              label: const Text('Réinitialiser'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailabilityChip(String value) {
    final selected = _selectedAvailability == value;

    return ChoiceChip(
      label: Text(value),
      selected: selected,
      selectedColor: Colors.green.shade100,
      checkmarkColor: Colors.green,
      onSelected: (_) {
        setState(() {
          _selectedAvailability = value;
        });
      },
    );
  }

  Widget _buildBookCard(Book book) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 65,
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _getBookIcon(book.type),
                color: Colors.green.shade700,
                size: 30,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    book.author,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${book.type} • ${book.category}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: book.isAvailable
                          ? Colors.green.shade50
                          : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      book.isAvailable
                          ? 'Disponible'
                          : 'Indisponible',
                      style: TextStyle(
                        color: book.isAvailable
                            ? Colors.green.shade800
                            : Colors.red.shade800,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _openEditBook(book);
                } else if (value == 'delete') {
                  _deleteBook(book);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, color: Colors.blue),
                      SizedBox(width: 8),
                      Text('Modifier'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Supprimer'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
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
        title: const Text('Gestion des documents'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Book>>(
        stream: _booksStream,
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
              child: Text(
                'Erreur : ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          final allBooks = snapshot.data ?? [];
          final filteredBooks = _filterBooks(allBooks);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildFilters(),
              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Liste des documents',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${filteredBooks.length} / ${allBooks.length}',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              if (allBooks.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(35),
                  child: Center(
                    child: Text('Aucun document disponible.'),
                  ),
                )
              else if (filteredBooks.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(35),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 55,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Aucun résultat trouvé.',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...filteredBooks.map(_buildBookCard),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddBook,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un document'),
      ),
    );
  }
}
