import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'book.dart' as book_model;

void main() {
  WidgetsFlutterBinding.ensureInitialized(); // Đảm bảo Flutter đã khởi tạo
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: ReadBookPage(book: book_model.Book(id: '1', title: 'Example Book', authors: 'Author', image: 'example.jpg')), // Thay đổi theo nhu cầu
    );
  }
}

class ReadBookPage extends StatefulWidget {
  final book_model.Book book;

  const ReadBookPage({super.key, required this.book});

  @override
  _ReadBookPageState createState() => _ReadBookPageState();
}

class _ReadBookPageState extends State<ReadBookPage> {
  late WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (String url) {
          print("Started loading: $url");
        },
        onPageFinished: (String url) {
          print("Finished loading: $url");
        },
      ));
  }

  // Hàm lấy URL sách từ API
  Future<String> getBookUrl(String? id) async {
    if (id == null || id.isEmpty) {
      throw Exception('Book ID is invalid or null');
    }

    final response = await http.get(Uri.parse('https://www.dbooks.org/api/book/$id'));
    if (response.statusCode == 200) {
      final bookData = jsonDecode(response.body);
      return bookData['url'] + 'read'; // Trả về URL đọc sách
    } else {
      throw Exception('Failed to load book details');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Read: ${widget.book.title}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: FutureBuilder<String>(
        future: getBookUrl(widget.book.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            _controller.loadRequest(Uri.parse(snapshot.data!));
            return WebViewWidget(controller: _controller);
          } else {
            return const Center(child: Text('No data available.'));
          }
        },
      ),
    );
  }
}
