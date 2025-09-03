import 'dart:convert'; // Để parse JSON
import 'package:flutter/material.dart';
import 'package:flutter_final_test/ChangePassword.dart';
import 'package:flutter_final_test/EditProfile.dart';
import 'package:flutter_final_test/Home.dart';
import 'package:flutter_final_test/Loading.dart';
import 'package:flutter_final_test/Login.dart';
import 'package:http/http.dart' as http;

class ProfilePage extends StatefulWidget {
  final Map<String, dynamic> userData;
  const ProfilePage({super.key, required this.userData});

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Future<Map<String, dynamic>> fetchUser() async {
    final response = await http.get(Uri.parse('https://dummyjson.com/users/${widget.userData['id']}'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load user');
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,  // Đảm bảo nền màu trắng
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 5, 168, 255),
        automaticallyImplyLeading: false, // Loại bỏ nút back
        title: const Center(
          child: Text(
            'My Profile',
            style: TextStyle(
              color: Colors.white,
              fontFamily: 'Lato',
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: fetchUser(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final user = snapshot.data!;
            return SingleChildScrollView(
              child: Column(
                children: [
                  // User info container with "edit" icon
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.5),
                          spreadRadius: 2,
                          blurRadius: 7,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundImage: NetworkImage(user['image']),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user['firstName'] + ' ' + user['lastName'],
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 18,
                                fontFamily: 'Lato',
                              ),
                            ),
                            Text(
                              'Email: ${user['email']}',
                              style: const TextStyle(
                                color: Colors.black54,
                                fontFamily: 'Lato',
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        // Chỉnh sửa icon thành icon chỉnh sửa
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.black),
                          onPressed: () {
                           Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => EditProfile(userData: widget.userData)),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Other Settings Frame
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.5),
                          spreadRadius: 2,
                          blurRadius: 7,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Other Settings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        ListTile(
                            leading: const Icon(Icons.lock, color: Colors.blue),
                            title: const Text('Password Setting'),
                            onTap: () {
                              // Điều hướng đến trang ChangePassword
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChangePasswordPage(userId: widget.userData['id']),
                                ),
                              );
                            },
                          ),

                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // FAQ/Support
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.5),
                          spreadRadius: 2,
                          blurRadius: 7,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('FAQ / Support', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        ListTile(
                          leading: const Icon(Icons.help, color: Colors.blue),
                          title: const Text('FAQ'),
                          onTap: () {},
                        ),
                        ListTile(
                          leading: const Icon(Icons.support_agent, color: Colors.blue),
                          title: const Text('Support'),
                          onTap: () {},
                        ),
                        const Divider(),
                        ListTile(
                        leading: const Icon(Icons.logout, color: Colors.red),
                        title: const Text('Logout'),
                        onTap: () {                         
                          // Thực hiện điều hướng đến trang Login khi nhấn vào Logout
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => SplashScreen()), // Điều hướng đến LoginScreen
                          );
                        },
                      ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          } else {
            return const Center(child: Text('No data available.'));
          }
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
  currentIndex: 0, // Đảm bảo Home là mục đang được chọn
  selectedItemColor: Colors.black,
  unselectedItemColor: Colors.grey,
  backgroundColor: Colors.white, 
  type: BottomNavigationBarType.fixed,
  onTap: (index) {
    // Kiểm tra xem mục được chọn là Home (index 0)
    if (index == 0) {
      // Điều hướng đến trang Home
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomePage(userData: widget.userData,)), // Trang Home
      );
    } 
    // Bạn có thể thêm các điều hướng cho các mục khác tương tự
    else if (index == 1) {
      // Điều hướng đến trang Bookmark (thêm trang Bookmark nếu cần)
    } 
    else if (index == 2) {
      // Điều hướng đến trang Library (thêm trang Library nếu cần)
    }
    else if (index == 3) {
      // Điều hướng đến trang Profile (thêm trang Profile nếu cần)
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
}
