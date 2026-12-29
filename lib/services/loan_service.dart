
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/loan_model.dart';

class LoanService {
  final CollectionReference<Map<String, dynamic>> _loansCollection =
      FirebaseFirestore.instance.collection('loans');

  final CollectionReference<Map<String, dynamic>> _booksCollection =
      FirebaseFirestore.instance.collection('books');

  final CollectionReference<Map<String, dynamic>> _notificationsCollection =
      FirebaseFirestore.instance.collection('notifications');

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<List<Loan>> getMyLoans() {
    final user = _auth.currentUser;

    if (user == null) {
      return Stream.value([]);
    }

    return _loansCollection
        .where('userId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Loan.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Stream<List<Loan>> getAllLoans() {
    return _loansCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Loan.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<void> requestLoan({
    required String bookId,
    required String bookTitle,
    required String bookAuthor,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Veuillez vous connecter.');
    }

    await _loansCollection.add({
      'userId': user.uid,
      'bookId': bookId,
      'bookTitle': bookTitle,
      'bookAuthor': bookAuthor,
      'requestDate': FieldValue.serverTimestamp(),
      'borrowDate': null,
      'returnDate': null,
      'status': 'En attente',
    });
  }

  Future<void> updateLoanStatus(
    String loanId,
    String status,
  ) async {
    if (status != 'Accepté' && status != 'Refusé') {
      throw ArgumentError('Statut invalide.');
    }

    final loanRef = _loansCollection.doc(loanId);
    final notificationRef = _notificationsCollection.doc();

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final loanSnapshot = await transaction.get(loanRef);

      if (!loanSnapshot.exists) {
        throw Exception('Demande introuvable.');
      }

      final loanData = loanSnapshot.data()!;
      final currentStatus = loanData['status'];

      if (currentStatus != 'En attente') {
        throw Exception('Cette demande a déjà été traitée.');
      }

      final userId = loanData['userId'] as String?;
      final bookTitle = loanData['bookTitle'] ?? 'Votre livre';

      if (userId == null || userId.isEmpty) {
        throw Exception('Utilisateur introuvable.');
      }

      if (status == 'Refusé') {
        transaction.update(loanRef, {
          'status': 'Refusé',
        });

        transaction.set(notificationRef, {
          'userId': userId,
          'title': 'Demande refusée',
          'message': 'Votre demande pour "$bookTitle" a été refusée.',
          'type': 'loan_rejected',
          'createdAt': FieldValue.serverTimestamp(),
          'isRead': false,
        });

        return;
      }

      final bookId = loanData['bookId'] as String?;

      if (bookId == null || bookId.isEmpty) {
        throw Exception('Identifiant du livre introuvable.');
      }

      final bookRef = _booksCollection.doc(bookId);
      final bookSnapshot = await transaction.get(bookRef);

      if (!bookSnapshot.exists) {
        throw Exception('Livre introuvable.');
      }

      final bookData = bookSnapshot.data()!;

      if (bookData['isAvailable'] != true) {
        throw Exception('Ce livre n’est plus disponible.');
      }

      transaction.update(loanRef, {
        'status': 'Accepté',
        'borrowDate': FieldValue.serverTimestamp(),
      });

      transaction.update(bookRef, {
        'isAvailable': false,
      });

      transaction.set(notificationRef, {
        'userId': userId,
        'title': 'Demande acceptée',
        'message': 'Votre demande pour "$bookTitle" a été acceptée.',
        'type': 'loan_accepted',
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
      });
    });
  }

  Future<void> returnLoan(String loanId) async {
    final loanRef = _loansCollection.doc(loanId);
    final notificationRef = _notificationsCollection.doc();

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final loanSnapshot = await transaction.get(loanRef);

      if (!loanSnapshot.exists) {
        throw Exception('Emprunt introuvable.');
      }

      final loanData = loanSnapshot.data()!;

      if (loanData['status'] != 'Accepté') {
        throw Exception('Cet emprunt ne peut pas être retourné.');
      }

      final userId = loanData['userId'] as String?;
      final bookTitle = loanData['bookTitle'] ?? 'Votre livre';

      if (userId == null || userId.isEmpty) {
        throw Exception('Utilisateur introuvable.');
      }

      final bookId = loanData['bookId'] as String?;

      if (bookId == null || bookId.isEmpty) {
        throw Exception('Identifiant du livre introuvable.');
      }

      final bookRef = _booksCollection.doc(bookId);
      final bookSnapshot = await transaction.get(bookRef);

      if (!bookSnapshot.exists) {
        throw Exception('Livre introuvable.');
      }

      transaction.update(loanRef, {
        'status': 'Retourné',
        'returnDate': FieldValue.serverTimestamp(),
      });

      transaction.update(bookRef, {
        'isAvailable': true,
      });

      transaction.set(notificationRef, {
        'userId': userId,
        'title': 'Livre retourné',
        'message': 'Le retour de "$bookTitle" a été enregistré.',
        'type': 'loan_returned',
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
      });
    });
  }
}
