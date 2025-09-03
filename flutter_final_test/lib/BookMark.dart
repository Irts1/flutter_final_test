import 'dart:math';
import 'package:flutter/material.dart';
import 'book.dart';

class BookmarkPage extends StatefulWidget {
  final List<Book> books;

  BookmarkPage({required this.books});

  @override
  _BookmarkPageState createState() => _BookmarkPageState();
}

class _BookmarkPageState extends State<BookmarkPage> {
  late List<Book> readBooks; // Sách đã đọc
  late List<Map<String, dynamic>> readingBooks; // Sách đang đọc

  @override
  void initState() {
    super.initState();
    setupBooks();
  }

  void setupBooks() {
    final random = Random();
    final shuffledBooks = List<Book>.from(widget.books)..shuffle(random);

    // Random 4 cuốn sách đã đọc
    readBooks = shuffledBooks.take(4).toList();

    // Random 5 cuốn sách đang đọc, đảm bảo không trùng với sách đã đọc
    readingBooks = shuffledBooks
        .skip(4)
        .take(5)
        .map((book) {
          return {
            'book': book,
            'readPercentage': random.nextInt(99) + 1, // Random từ 1% -> 99%
          };
        })
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(
          'My Bookmarks',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Container(
        color: Colors.white, // Nền trắng
        padding: EdgeInsets.all(8),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tiến độ 100%
              Text(
                'Book Readed',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: readBooks.length,
                itemBuilder: (context, index) {
                  final book = readBooks[index];
                  return Card(
                    color: Colors.grey[200], // Nền trắng hơi xám
                    margin: EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: Image.network(
                        book.image,
                        width: 50,
                        height: 75,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(Icons.book),
                      ),
                      title: Text(book.title),
                      subtitle: Text('Tiến độ: 100%'),
                    ),
                  );
                },
              ),
              SizedBox(height: 16),
              // Tiến độ chưa hoàn thành
              Text(
                'Book Reading',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: readingBooks.length,
                itemBuilder: (context, index) {
                  final item = readingBooks[index];
                  final book = item['book'] as Book;
                  final readPercentage = item['readPercentage'] as int;
                  return Card(
                    color: Colors.grey[200], // Nền trắng hơi xám
                    margin: EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: Image.network(
                        book.image,
                        width: 50,
                        height: 75,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(Icons.book),
                      ),
                      title: Text(book.title),
                      subtitle: Text('Tiến độ: $readPercentage%'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
