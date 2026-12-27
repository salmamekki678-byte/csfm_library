
import 'package:flutter/material.dart';

import '../../models/book_model.dart';
import '../../services/book_service.dart';
import 'book_details_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final BookService _bookService = BookService();
  final TextEditingController _searchController =
      TextEditingController();

  String _selectedCategory = 'Toutes';
  String _searchQuery = '';
  String _availabilityFilter = 'Tous';

  final List<String> _categories = [
    'Toutes',
    'Roman',
    'Informatique',
    'Science',
    'Histoire',
    'Littérature',
    'Autre',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openBookDetails(Book book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookDetailsScreen(book: book),
      ),
    );
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedCategory = 'Toutes';
      _availabilityFilter = 'Tous';
    });
  }

  List<Book> _filterBooks(List<Book> books) {
    return books.where((book) {
      final query = _searchQuery.toLowerCase().trim();

      final matchesSearch =
          book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query);

      final matchesCategory = _selectedCategory == 'Toutes' ||
          book.category.toLowerCase() ==
              _selectedCategory.toLowerCase();

      final matchesAvailability =
          _availabilityFilter == 'Tous' ||
          (_availabilityFilter == 'Disponibles' &&
              book.isAvailable) ||
          (_availabilityFilter == 'Indisponibles' &&
              !book.isAvailable);

      return matchesSearch &&
          matchesCategory &&
          matchesAvailability;
    }).toList();
  }

  Widget _buildCategoryFilters() {
    return SizedBox(
      height: 45,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: Text(category),
              selected: _selectedCategory == category,
              selectedColor: Colors.green.shade200,
              onSelected: (_) {
                setState(() {
                  _selectedCategory = category;
                });
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvailabilityFilters() {
    const filters = [
      'Tous',
      'Disponibles',
      'Indisponibles',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        children: filters.map((filter) {
          final selected = _availabilityFilter == filter;

          return ChoiceChip(
            avatar: Icon(
              filter == 'Tous'
                  ? Icons.library_books
                  : filter == 'Disponibles'
                      ? Icons.check_circle
                      : Icons.cancel,
              size: 16,
              color: selected ? Colors.white : Colors.green,
            ),
            label: Text(filter),
            selected: selected,
            selectedColor: Colors.green,
            labelStyle: TextStyle(
              color: selected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w500,
            ),
            onSelected: (_) {
              setState(() {
                _availabilityFilter = filter;
              });
            },
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F2),
      appBar: AppBar(
        title: const Text(
          'Catalogue',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Rechercher un livre ou un auteur...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          _buildCategoryFilters(),

          const SizedBox(height: 10),

          _buildAvailabilityFilters(),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Résultats de recherche',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF245C3A),
                  ),
                ),
                TextButton.icon(
                  onPressed: _resetFilters,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Réinitialiser'),
                ),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder<List<Book>>(
              stream: _bookService.getBooks(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Colors.green,
                    ),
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

                final allBooks = snapshot.data ?? [];
                final books = _filterBooks(allBooks);

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 4,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${books.length} livre(s) trouvé(s)',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: books.isEmpty
                          ? const Center(
                              child: Text(
                                'Aucun livre trouvé.',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: books.length,
                              itemBuilder: (context, index) {
                                final book = books[index];

                                return Card(
                                  color: Colors.white,
                                  margin: const EdgeInsets.only(
                                    bottom: 14,
                                  ),
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(14),
                                  ),
                                  child: ListTile(
                                    onTap: () =>
                                        _openBookDetails(book),
                                    contentPadding:
                                        const EdgeInsets.all(12),
                                    leading: ClipRRect(
                                      borderRadius:
                                          BorderRadius.circular(8),
                                      child: book.imageUrl.isNotEmpty
                                          ? Image.network(
                                              book.imageUrl,
                                              width: 60,
                                              height: 80,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (_, __, ___) =>
                                                      const Icon(
                                                Icons.menu_book,
                                                size: 45,
                                                color: Colors.green,
                                              ),
                                            )
                                          : const SizedBox(
                                              width: 60,
                                              height: 80,
                                              child: Icon(
                                                Icons.menu_book,
                                                size: 45,
                                                color: Colors.green,
                                              ),
                                            ),
                                    ),
                                    title: Text(
                                      book.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text('Auteur : ${book.author}'),
                                        Text(
                                            'Catégorie : ${book.category}'),
                                        Text('Année : ${book.year}'),
                                        const SizedBox(height: 5),
                                        Text(
                                          book.isAvailable
                                              ? 'Disponible'
                                              : 'Indisponible',
                                          style: TextStyle(
                                            color: book.isAvailable
                                                ? Colors.green
                                                : Colors.red,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    isThreeLine: true,
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
