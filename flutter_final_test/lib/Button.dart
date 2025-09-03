import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(userData: {
        'firstName': 'Hồ Phước',
        'lastName': 'Trí',
        'email': 'hphuoctri@gmail.com'
      }),
    );
  }
}

class HomePage extends StatefulWidget {
  final Map<String, dynamic> userData;
  const HomePage({super.key, required this.userData});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String selectedCategory = "All";
  bool isSearchActive = false;
  String? userImage;
  int? userId;
  List<Book> books = [];
  bool showAllBooks =
      false; // Biến trạng thái để xác định có hiển thị tất cả sách hay không

  @override
  void initState() {
    super.initState();
    fetchUserImage();
    fetchRecentBooks();
  }

  Future<void> fetchUserImage() async {
    final response = await http
        .get(Uri.parse('https://dummyjson.com/users/${widget.userData['id']}'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        userImage = data[
            'image']; // Giả sử API trả về một trường 'image' chứa URL của ảnh người dùng
      });
    } else {
      throw Exception('Failed to load user image');
    }
  }

  Future<void> fetchRecentBooks() async {
    final response =
        await http.get(Uri.parse('https://www.dbooks.org/api/recent'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        books =
            (data['books'] as List).map((book) => Book.fromJson(book)).toList();
      });
    } else {
      throw Exception('Failed to load books');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            CircleAvatar(
                backgroundColor: Colors.grey[300],
                radius: 20,
                backgroundImage:
                    userImage != null ? NetworkImage(userImage!) : null,
                child: userImage == null
                    ? const Icon(Icons.person, color: Colors.white)
                    : null),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hello, ${widget.userData['firstName']} ${widget.userData['lastName']}!",
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  "Let's start reading",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                isSearchActive = !isSearchActive;
              });
            },
            icon: const Icon(Icons.search, color: Colors.black),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications, color: Colors.black),
          ),
        ],
      ),
      body: Container(
        color: Colors.white,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            if (isSearchActive)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "Search books...",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            // Special Offer Section
            const Text(
              "#SpecialForYou",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[100],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "BEST SELLER BOOKS",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Get Special Offer",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Up to 40%",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text("Claim"),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Top Selling",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                    onPressed: () {
                      setState(() {
                        showAllBooks = !showAllBooks;
                      });
                    },
                    child: Text(showAllBooks ? "See Less" : "See All")),
              ],
            ),
            const SizedBox(height: 6),
            showAllBooks
                ? Flexible(
                    // Dùng Flexible thay vì Expanded
                    child: SingleChildScrollView(
                      // Đảm bảo toàn bộ nội dung có thể cuộn nếu cần
                      child: GridView.builder(
                        shrinkWrap:
                            true, // Đảm bảo GridView chỉ chiếm không gian cần thiết
                        physics:
                            const NeverScrollableScrollPhysics(), // Tắt khả năng cuộn của GridView
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3, // Mỗi hàng sẽ có 3 cuốn sách
                          crossAxisSpacing:
                              16, // Khoảng cách giữa các cuốn sách theo chiều ngang
                          mainAxisSpacing:
                              70, // Khoảng cách giữa các cuốn sách theo chiều dọc
                        ),
                        itemCount: books.length, // Số lượng sách
                        itemBuilder: (context, index) {
                          return BookCard(book: books[index]);
                        },
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: books.isEmpty
                          ? [
                              const Text("No books available",
                                  style: TextStyle(
                                      fontSize: 16, color: Colors.grey))
                            ]
                          : books
                              .take(3)
                              .map((book) => BookCard(book: book))
                              .toList(),
                    ),
                  ),
            const SizedBox(height: 50),
            // Top Authors Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Top Authors",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(onPressed: () {}, child: const Text("See All"))
              ],
            ),
            const SizedBox(height: 8),
            const SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  AuthorCard(name: "Leslie Alex"),
                  AuthorCard(name: "Jenny Wilson"),
                  AuthorCard(name: "Robert Fox"),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white, // Sử dụng màu nền trung tính hơn
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark),
            label: "Bookmark",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.library_books),
            label: "Library",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }

  void updateCategory(String category) {
    setState(() {
      selectedCategory = category;
    });
  }
}

class CategoryCard extends StatelessWidget {
  final String category;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryCard({super.key, 
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey[400]!,
          ),
        ),
        child: Text(
          category,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class Book {
  final String title;
  final String authors;
  final String image;

  Book({
    required this.title,
    required this.authors,
    required this.image,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      title: json['title'],
      authors: json['authors'],
      image: json['image'],
    );
  }
}

class BookCard extends StatelessWidget {
  final Book book;

  const BookCard({super.key, 
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Giới hạn chiều cao ảnh và sử dụng BoxFit.cover
          Container(
            width: 120,
            height: 150, // Giới hạn chiều cao ảnh
            decoration: BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(book.image),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Giới hạn tên sách, dùng ellipsis khi tên quá dài
          Text(
            book.title,
            maxLines: 1, // Giới hạn tối đa 2 dòng cho tên sách
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          // Hiển thị tên tác giả
          Text(
            book.authors,
            maxLines: 1, // Giới hạn tối đa 2 dòng cho tên sách
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class AuthorCard extends StatelessWidget {
  final String name;

  const AuthorCard({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.grey[300],
            child: const Icon(Icons.person, size: 50, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(name,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
