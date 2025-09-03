class Book {
  final String title;
  final String authors;
  final String image;
  final String? id; // Có thể null

  Book({
    required this.title,
    required this.authors,
    required this.image,
    this.id,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      title: json['title'] ?? 'Unknown Title',
      authors: json['authors'] ?? 'Unknown Author',
      image: json['image'] ?? '',
      id: json['id'], // Nếu không có id, để giá trị là null
    );
  }
}
