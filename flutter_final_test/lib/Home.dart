import 'package:flutter/material.dart';
import 'package:flutter_final_test/BookDetail.dart';
import 'package:flutter_final_test/BookMark.dart';
import 'package:flutter_final_test/Library.dart';
import 'package:flutter_final_test/Profile.dart';
import 'package:flutter_final_test/Search.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'book.dart';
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
  int _currentIndex = 0;
  TextEditingController _searchController = TextEditingController();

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

  void _searchBooks(String query) {
    if (query.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SearchPage(
              query: query), // Truyền từ khóa tìm kiếm vào SearchPage
        ),
      );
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
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Search books...",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(Icons.search),
                      onPressed: () {
                        _searchBooks(_searchController.text);
                      },
                    ),
                  ),
                ),
              ),
            // Special Offer Section
            const Text(
              "#LearnEveryDay",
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
                        "API From dbooks.org",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Welcome to dBooks Library",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Free download open books",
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
                    child: const Text("Read"),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "New Book",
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
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3, // Mỗi hàng sẽ có 3 cuốn sách
                          crossAxisSpacing:
                              16, // Khoảng cách giữa các cuốn sách theo chiều ngang
                          mainAxisSpacing:
                              70, // Khoảng cách giữa các cuốn sách theo chiều dọc
                        ),
                        itemCount: books.length, // Số lượng sách
                        itemBuilder: (context, index) {
                          final book = books[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      BookDetailPage(book: book),
                                ),
                              );
                            },
                            child: BookCard(book: book),
                          );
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
                              .map((book) => GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              BookDetailPage(book: book),
                                        ),
                                      );
                                    },
                                    child: BookCard(book: book),
                                  ))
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
                  AuthorCard(name: "HackSpace Team", imageUrl: "https://th.bing.com/th/id/R.afc525e7aadb938deb30d255a516a5d2?rik=65qB302UftoV%2fA&pid=ImgRaw&r=0"),
                  AuthorCard(name: "Ed Freitas", imageUrl: "https://external-preview.redd.it/ITwbWK-ucSiGNXiYKPo381SSw99nt235a43WdYuepgU.jpg?format=pjpg&auto=webp&s=7b6c654065c2a2a8215e780d308c8c3513a53149"),
                  AuthorCard(name: "Manav Gupta", imageUrl: "https://media-exp1.licdn.com/dms/image/C5603AQHFvTY0p4ED9Q/profile-displayphoto-shrink_800_800/0/1636733730689?e=2147483647&v=beta&t=USc-MY-Zf8ydPatbDGbxpr8iFqNzim0NLytymwfD1Nw"),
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
        onTap: (index) {
          // Điều hướng khi người dùng chọn mục "Profile" (index = 3)
          if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProfilePage(
                  userData: widget.userData,
                ), // Điều hướng đến ProfilePage
              ),
            );
          }
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BookmarkPage(
                  books: books, // Truyền danh sách books
                ),
              ),
            );
          }
          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => LibraryPage(
                  libraryBooks: books, // Truyền danh sách books
                ),
              ),
            );
          }
        },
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

  const CategoryCard({
    super.key,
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

class BookCard extends StatelessWidget {
  final Book book;

  const BookCard({
    super.key,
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
          height: 120, // Giảm chiều cao của ảnh để tránh overflow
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
  final String imageUrl;

  const AuthorCard({super.key, required this.name, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          ClipOval(
            child: Image.network(
              imageUrl,
              width: 80, // Kích thước ảnh
              height: 80, // Kích thước ảnh
              fit: BoxFit.cover, // Đảm bảo ảnh đầy đủ và không bị biến dạng
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center, // Căn giữa tên
          ),
        ],
      ),
    );
  }
}

