import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_final_test/BookDetail.dart';
import 'package:http/http.dart' as http;
import 'book.dart'; // Import lớp Book

class SearchPage extends StatefulWidget {
  final String query;

  const SearchPage({Key? key, required this.query}) : super(key: key);

  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  List<Book> books = [];
  bool isLoading = true;
  int totalBooks = 0;

  // Hàm fetch sách từ API
  Future<void> fetchBooks() async {
    final response = await http.get(Uri.parse('https://www.dbooks.org/api/search/${widget.query}'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        books = (data['books'] as List).map((book) => Book.fromJson(book)).toList();
        totalBooks = int.parse(data['total']);
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
      throw Exception('Failed to load books');
    }
  }

  @override
  void initState() {
    super.initState();
    fetchBooks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Nền trắng
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 5, 168, 255),
        automaticallyImplyLeading: true,
        title: const Text(
          'Searching Result',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Lato',
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hiển thị số lượng sách tìm được
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    '$totalBooks books found with search keyword: ${widget.query}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                // Danh sách sách
                Expanded(
                  child: books.isEmpty
                      ? const Center(child: Text('No books found'))
                      : ListView.builder(
                          itemCount: books.length,
                          itemBuilder: (context, index) {
                            var book = books[index];
                            return GestureDetector(
                              onTap: () {
                              // Kiểm tra trước khi truyền đối tượng Book
                              if (book != null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BookDetailPage(book: book),  // Đảm bảo book không phải null
                                  ),
                                );
                              } else {
                                print("Book is null!"); // Đảm bảo có thông báo nếu book là null
                              }
                            },
                              child: Card(
                                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                                elevation: 5, // Hiệu ứng bóng
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12), // Bo góc
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(10),
                                  leading: book.image.isNotEmpty
                                      ? Image.network(
                                          book.image,
                                          width: 50,
                                          height: 75,
                                          fit: BoxFit.cover,
                                        )
                                      : Container(
                                          width: 50,
                                          height: 75,
                                          color: Colors.grey,
                                          child: const Icon(Icons.book, color: Colors.white),
                                        ),
                                  title: Text(book.title),
                                  subtitle: Text(book.authors),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
