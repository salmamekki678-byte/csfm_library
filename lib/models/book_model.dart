

class Book {
  final String id;
  final String title;
  final String author;
  final String category;
  final int year;
  final bool isAvailable;
  final String imageUrl;
  final String description;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.year,
    required this.isAvailable,
    this.imageUrl = '',
    this.description = '',
  });

  // Convertir un document Firestore en objet Book
  factory Book.fromMap(Map<String, dynamic> data, String documentId) {
    return Book(
      id: documentId,
      title: data['title'] ?? '',
      author: data['author'] ?? '',
      category: data['category'] ?? '',
      year: (data['year'] as num?)?.toInt() ?? 0,
      isAvailable: data['isAvailable'] ?? true,
      imageUrl: data['imageUrl'] ?? '',
      description: data['description'] ?? '',
    );
  }

  // Convertir un objet Book en Map pour Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'category': category,
      'year': year,
      'isAvailable': isAvailable,
      'imageUrl': imageUrl,
      'description': description,
    };
  }
}
