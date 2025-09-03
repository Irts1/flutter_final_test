  import 'package:flutter/material.dart';
  import 'package:flutter_final_test/CreatAccount.dart';
  import 'package:flutter_final_test/Home.dart';
  import 'package:http/http.dart' as http;
  import 'dart:convert';
  import 'package:google_fonts/google_fonts.dart';

  void main() {
    runApp(const MyApp());
  }

  class MyApp extends StatelessWidget {
    const MyApp({super.key});

    @override
    Widget build(BuildContext context) {
      return MaterialApp(
        home: const LoginScreen(),
        theme: ThemeData(
          primaryColor: const Color.fromARGB(255, 3, 169, 244), // Màu chủ đạo là xanh biển nhạt
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.lightBlue, // Màu nền của button
            ),
          ),
        ),
      );
    }
  }

  class LoginScreen extends StatefulWidget {
    const LoginScreen({super.key});

    @override
    _LoginScreenState createState() => _LoginScreenState();
  }

  class _LoginScreenState extends State<LoginScreen> {
    final TextEditingController _usernameController = TextEditingController();
    final TextEditingController _passwordController = TextEditingController();
    String _message = '';
    bool _rememberMe = false; // Biến để lưu trạng thái của ô Remember me

    // Hàm đăng nhập
    Future<void> _login() async {
      final username = _usernameController.text;
      final password = _passwordController.text;

      // Kiểm tra nếu tên đăng nhập hoặc mật khẩu trống
      if (username.isEmpty || password.isEmpty) {
        setState(() {
          _message = 'Username và Password không được để trống';
        });
        return;
      }

      // Gửi yêu cầu đăng nhập
      final response = await http.post(
        Uri.parse('https://dummyjson.com/user/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'username': username,
          'password': password,
          'expiresInMins': 30,
        }),
      );

            if (response.statusCode == 200) {
    final data = json.decode(response.body);
    print('Response data: $data'); // In ra toàn bộ dữ liệu phản hồi để kiểm tra key

    // Kiểm tra nếu phản hồi chứa key 'access_token'
    if (data.containsKey('accessToken')) {
      setState(() {
        _message = 'Đăng nhập thành công';
      });
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => HomePage(userData: data),
        ),
      );
    } else {
      // In toàn bộ dữ liệu để kiểm tra
      setState(() {
        _message = 'Không có accessToken trong phản hồi, dữ liệu trả về: $data';
      });
    }
  } else {
    final data = json.decode(response.body);
    setState(() {
      _message = 'Đăng nhập thất bại: ${data['message']}';
    });
  }




    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.of(context).pop(); // Quay lại trang trước đó
            },
          ),
        ),
        backgroundColor: Colors.white, // Nền màu trắng
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Image.asset('assets/logo.png', height: 160), // Thêm logo ở đây

                const SizedBox(height: 16),

                // Tiêu đề Login
                Text(
                  'Login to access',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: const Color.fromARGB(255, 0, 0, 0), // Chữ nhạt đi một chút
                  ),
                ),
                const SizedBox(height: 8),
                
                const SizedBox(height: 32),

                // Ô nhập Email
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30.0), // Cách đều hai bên 30px
                  child: TextField(
                    controller: _usernameController,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      hintText: 'Enter your email',
                      prefixIcon: Icon(Icons.email, color: const Color.fromARGB(255, 3, 169, 244)), // Nhạt icon
                      labelStyle: TextStyle(color: const Color.fromARGB(255, 0, 0, 0)), // Nhạt chữ label
                      hintStyle: TextStyle(color: const Color.fromARGB(255, 0, 0, 0)), // Nhạt chữ hint
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: const Color.fromARGB(255, 3, 169, 244)), // Nhạt viền
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: const Color.fromARGB(255, 3, 169, 244)), // Nhạt viền khi focus
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Ô nhập Password
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30.0), // Cách đều hai bên 30px
                  child: TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: 'Enter your password',
                      prefixIcon: Icon(Icons.lock, color: const Color.fromARGB(187, 3, 168, 244)), // Nhạt icon
                      labelStyle: TextStyle(color: const Color.fromARGB(164, 0, 0, 0)), // Nhạt chữ label
                      hintStyle: TextStyle(color: const Color.fromARGB(102, 0, 0, 0)), // Nhạt chữ hint
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: const Color.fromARGB(182, 3, 168, 244)), // Nhạt viền
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: const Color.fromARGB(190, 3, 168, 244)), // Nhạt viền khi focus
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Dòng "Remember me" và "Forgot Password"
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30.0), // Cách đều hai bên 30px
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            onChanged: (bool? value) {
                              setState(() {
                                _rememberMe = value ?? false;
                              });
                            },
                          ),
                          Text('Remember me', style: GoogleFonts.poppins(color: const Color.fromARGB(172, 0, 0, 0))),
                        ],
                      ),
                      TextButton(
                        onPressed: () {},
                        child: Text('Forgot Password', style: GoogleFonts.poppins(color: Colors.lightBlue)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                // Button đăng nhập
                ElevatedButton(
                  onPressed: _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.lightBlue,
                    padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text('Continue', style: GoogleFonts.poppins(color: Colors.white)),
                ),
                const SizedBox(height: 16),
                Text(_message),
                const SizedBox(height: 32),

                // Các nút đăng nhập với Google, Facebook, Apple
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Image.asset('assets/google.png', height: 30, width: 30), // Giảm kích thước icon
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: Image.asset('assets/facebook.png', height: 30, width: 30), // Giảm kích thước icon
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: Image.asset('assets/apple.png', height: 30, width: 30), // Giảm kích thước icon
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Dòng "Don't have an account?"
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Don't have an account?", style: GoogleFonts.poppins(color: const Color.fromARGB(172, 0, 0, 0))),
                    TextButton(
                      onPressed: () {
                        // Điều hướng đến trang đăng nhập
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (context) => const CreateAccountScreen()),
                        );
                      },
                      child: Text('Create Acount', style: GoogleFonts.poppins(color: Colors.lightBlue)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }
  }
  