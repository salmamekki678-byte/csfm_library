

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/book_model.dart';

class FavoriteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _favoritesCollection {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Utilisateur non connecté.');
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('favorites');
  }

  // Récupérer les IDs des livres favoris
  Stream<Set<String>> getFavoriteBookIds() {
    return _favoritesCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => doc.id).toSet();
    });
  }

  // Vérifier si un livre est dans les favoris
  Future<bool> isFavorite(String bookId) async {
    final document = await _favoritesCollection.doc(bookId).get();
    return document.exists;
  }

  // Ajouter ou supprimer un favori
  Future<void> toggleFavorite(Book book) async {
    final favoriteRef = _favoritesCollection.doc(book.id);
    final document = await favoriteRef.get();

    if (document.exists) {
      await favoriteRef.delete();
    } else {
      await favoriteRef.set({
        'bookId': book.id,
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
