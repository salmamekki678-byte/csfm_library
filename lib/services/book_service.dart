
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/book_model.dart';

class BookService {
  final CollectionReference<Map<String, dynamic>> _booksCollection =
      FirebaseFirestore.instance.collection('books');

  // Récupérer tous les livres
  Stream<List<Book>> getBooks() {
    return _booksCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Book.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Ajouter un livre
  Future<void> addBook(Book book) async {
    await _booksCollection.add(book.toMap());
  }

  // Modifier un livre
  Future<void> updateBook(Book book) async {
    await _booksCollection.doc(book.id).update(book.toMap());
  }

  // Supprimer un livre
  Future<void> deleteBook(String bookId) async {
    await _booksCollection.doc(bookId).delete();
  }

  // Rechercher des livres par titre ou auteur
  Future<List<Book>> searchBooks(String query) async {
    final snapshot = await _booksCollection.get();

    final books = snapshot.docs.map((doc) {
      return Book.fromMap(doc.data(), doc.id);
    }).toList();

    final searchQuery = query.toLowerCase().trim();

    if (searchQuery.isEmpty) return books;

    return books.where((book) {
      return book.title.toLowerCase().contains(searchQuery) ||
          book.author.toLowerCase().contains(searchQuery);
    }).toList();
  }
}
