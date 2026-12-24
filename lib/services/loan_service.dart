
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/loan_model.dart';

class LoanService {
  final CollectionReference<Map<String, dynamic>> _loansCollection =
      FirebaseFirestore.instance.collection('loans');

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Récupérer les emprunts de l'utilisateur connecté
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

  // Récupérer tous les emprunts pour l'administrateur
  Stream<List<Loan>> getAllLoans() {
    return _loansCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Loan.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Envoyer une demande d'emprunt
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

  // Accepter ou refuser une demande
  Future<void> updateLoanStatus(
    String loanId,
    String status,
  ) async {
    if (status != 'Accepté' && status != 'Refusé') {
      throw ArgumentError('Statut invalide.');
    }

    await _loansCollection.doc(loanId).update({
      'status': status,
    });
  }
}
