import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

class BookReadPage extends StatefulWidget {
  final String title;

  BookReadPage({required this.title});

  @override
  _BookReadPageState createState() => _BookReadPageState();
}

class _BookReadPageState extends State<BookReadPage> {
  late PdfController _pdfController;

  @override
  void initState() {
    super.initState();
    // Mở file PDF từ đường dẫn cụ thể
    _pdfController = PdfController(
      document: PdfDocument.openFile(
          'C:/Users/hphuo/OneDrive/Documents/Books/${widget.title}.pdf'),
    );
  }

  @override
  void dispose() {
    _pdfController.dispose();  // Giải phóng tài nguyên khi thoát trang
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Read Book'),
        backgroundColor: Colors.blue, // Có thể thay đổi màu sắc
      ),
      body: Container(
        color: Colors.white,  // Đặt màu nền là trắng
        padding: const EdgeInsets.all(8.0),
        child: PdfView(
          controller: _pdfController,
          scrollDirection: Axis.vertical, // Cuộn theo chiều dọc
          onPageChanged: (int page) {
            print('Current page: $page');
          },
        ),
      ),
    );
  }
}
