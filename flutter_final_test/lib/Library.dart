import 'package:flutter/material.dart';
import 'book.dart';

class LibraryPage extends StatefulWidget {
  final List<Book> libraryBooks; // Danh sách sách trong thư viện

  LibraryPage({required this.libraryBooks});

  @override
  _LibraryPageState createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  late List<Book> displayedBooks;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    displayedBooks = widget.libraryBooks; // Hiển thị toàn bộ sách ban đầu
  }

  void filterBooks(String query) {
    setState(() {
      searchQuery = query;
      displayedBooks = widget.libraryBooks
          .where((book) =>
              book.title.toLowerCase().contains(query.toLowerCase()) ||
              book.authors.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void removeBook(Book book) {
    setState(() {
      widget.libraryBooks.remove(book);
      displayedBooks.remove(book);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(
          'My Library',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Container(
        color: Colors.white, // Đặt màu nền trắng
        child: Column(
          children: [
            // Thanh tìm kiếm
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                onChanged: filterBooks,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Book Search...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            // Danh sách sách trong thư viện
            Expanded(
              child: displayedBooks.isEmpty
                  ? Center(
                      child: Text(
                        'No book found in Library.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: displayedBooks.length,
                      itemBuilder: (context, index) {
                        final book = displayedBooks[index];
                        return Card(
                          color: Colors.grey[200], // Nền trắng hơi xám cho từng mục
                          margin:
                              EdgeInsets.symmetric(vertical: 4, horizontal: 8),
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
                            subtitle: Text(book.authors),
                            trailing: IconButton(
                              icon: Icon(Icons.delete, color: const Color.fromARGB(255, 178, 178, 178)),
                              onPressed: () => removeBook(book),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
