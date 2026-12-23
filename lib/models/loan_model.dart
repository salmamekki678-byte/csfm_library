
import 'package:cloud_firestore/cloud_firestore.dart';

class Loan {
  final String id;
  final String userId;
  final String bookId;
  final String bookTitle;
  final String bookAuthor;
  final DateTime requestDate;
  final DateTime? borrowDate;
  final DateTime? returnDate;
  final String status;

  const Loan({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.bookTitle,
    required this.bookAuthor,
    required this.requestDate,
    this.borrowDate,
    this.returnDate,
    this.status = 'En attente',
  });

  factory Loan.fromMap(
    Map<String, dynamic> data,
    String documentId,
  ) {
    return Loan(
      id: documentId,
      userId: data['userId'] ?? '',
      bookId: data['bookId'] ?? '',
      bookTitle: data['bookTitle'] ?? '',
      bookAuthor: data['bookAuthor'] ?? '',
      requestDate:
          (data['requestDate'] as Timestamp?)?.toDate() ??
              DateTime.now(),
      borrowDate:
          (data['borrowDate'] as Timestamp?)?.toDate(),
      returnDate:
          (data['returnDate'] as Timestamp?)?.toDate(),
      status: data['status'] ?? 'En attente',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'bookId': bookId,
      'bookTitle': bookTitle,
      'bookAuthor': bookAuthor,
      'requestDate': Timestamp.fromDate(requestDate),
      'borrowDate': borrowDate == null
          ? null
          : Timestamp.fromDate(borrowDate!),
      'returnDate': returnDate == null
          ? null
          : Timestamp.fromDate(returnDate!),
      'status': status,
    };
  }
}
