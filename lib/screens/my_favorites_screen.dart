import 'package:flutter/material.dart';

import '../models/book_model.dart';
import '../services/book_service.dart';
import '../services/favorite_service.dart';
import 'catalog/book_details_screen.dart';

class MyFavoritesScreen extends StatefulWidget {
  const MyFavoritesScreen({super.key});

  @override
  State<MyFavoritesScreen> createState() =>
      _MyFavoritesScreenState();
}

class _MyFavoritesScreenState extends State<MyFavoritesScreen> {
  final FavoriteService _favoriteService = FavoriteService();
  final BookService _bookService = BookService();

  late final Stream<Set<String>> _favoriteIdsStream;

  @override
  void initState() {
    super.initState();
    _favoriteIdsStream = _favoriteService.getFavoriteBookIds();
  }

  void _openBookDetails(Book book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookDetailsScreen(book: book),
      ),
    );
  }

  Future<void> _removeFavorite(Book book) async {
    try {
      await _favoriteService.toggleFavorite(book);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${book.title} retiré des favoris'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 1),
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
    }
  }

  Widget _buildBookCard(Book book) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        onTap: () => _openBookDetails(book),
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: book.imageUrl.isNotEmpty
              ? Image.network(
                  book.imageUrl,
                  width: 60,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Auteur : ${book.author}'),
            Text('Catégorie : ${book.category}'),
            const SizedBox(height: 5),
            Text(
              book.isAvailable ? 'Disponible' : 'Indisponible',
              style: TextStyle(
                color: book.isAvailable ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        isThreeLine: true,
        trailing: IconButton(
          tooltip: 'Retirer des favoris',
          icon: const Icon(
            Icons.favorite,
            color: Colors.red,
            size: 27,
          ),
          onPressed: () => _removeFavorite(book),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F2),
      appBar: AppBar(
        title: const Text(
          'Mes favoris',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<Set<String>>(
        stream: _favoriteIdsStream,
        builder: (context, favoriteSnapshot) {
          if (favoriteSnapshot.hasError) {
            return Center(
              child: Text(
                'Erreur des favoris : ${favoriteSnapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          if (!favoriteSnapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.green,
              ),
            );
          }

          final favoriteIds = favoriteSnapshot.data!;

          if (favoriteIds.isEmpty) {
            return _buildEmptyFavorites();
          }

          return StreamBuilder<List<Book>>(
            stream: _bookService.getBooks(),
            builder: (context, bookSnapshot) {
              if (bookSnapshot.hasError) {
                return Center(
                  child: Text(
                    'Erreur de chargement : ${bookSnapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                );
              }

              if (bookSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Colors.green,
                  ),
                );
              }

              final allBooks = bookSnapshot.data ?? [];

              final favoriteBooks = allBooks
                  .where((book) => favoriteIds.contains(book.id))
                  .toList();

              if (favoriteBooks.isEmpty) {
                return _buildEmptyFavorites();
              }

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${favoriteBooks.length} livre(s) favori(s)',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF245C3A),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      itemCount: favoriteBooks.length,
                      itemBuilder: (context, index) {
                        return _buildBookCard(
                          favoriteBooks[index],
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyFavorites() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 75,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucun favori pour le moment',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF245C3A),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ajoutez des livres à vos favoris depuis le catalogue.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}