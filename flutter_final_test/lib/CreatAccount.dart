import 'package:flutter/material.dart';
import 'package:flutter_final_test/Login.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const CreateAccountScreen(),
      theme: ThemeData(
        primaryColor: Colors.lightBlue,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.lightBlue,
          ),
        ),
      ),
    );
  }
}

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  _CreateAccountScreenState createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String _message = '';

  Future<void> _createAccount() async {
  final username = _usernameController.text;
  final email = _emailController.text;
  final password = _passwordController.text;
  final firstName = 'FirstName';  // Dữ liệu tạm cho firstName
  final lastName = 'LastName';    // Dữ liệu tạm cho lastName
  final age = 25;                 // Dữ liệu tạm cho age

  // Kiểm tra nếu các trường trống
  if (username.isEmpty || email.isEmpty || password.isEmpty) {
    setState(() {
      _message = 'Please fill in all fields';
    });
    return;
  }

  // Kiểm tra email hợp lệ
  if (!_isEmailValid(email)) {
    setState(() {
      _message = 'Please enter a valid email';
    });
    return;
  }

  try {
    // Gửi yêu cầu POST đến API
    final response = await http.post(
      Uri.parse('https://dummyjson.com/users/add'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'firstName': firstName,
        'lastName': lastName,
        'age': age,
        'email': email,
        'username': username,
        'password': password,
      }),
    );

    // In ra mã trạng thái và toàn bộ phản hồi từ API để kiểm tra
    print('Response Status: ${response.statusCode}');  // In ra mã trạng thái HTTP
    print('Response Body: ${response.body}');  // In ra nội dung phản hồi

    // Kiểm tra mã trạng thái từ API
    if (response.statusCode == 201) {
      final data = json.decode(response.body);

      // Kiểm tra nếu phản hồi chứa trường 'id', cho thấy tài khoản đã được tạo thành công
      if (data.containsKey('id')) {
        setState(() {
          _message = 'Tạo tài khoản thành công: ${data['username']}';
        });
      } else {
        // Nếu không có 'id', có thể xảy ra lỗi nào đó trong quá trình tạo tài khoản
        setState(() {
          _message = 'Tại tài khoản thất bại : ${data.toString()}';
        });
      }
    } else {
      // Nếu mã trạng thái không phải 201, hiển thị lỗi
      setState(() {
        _message = 'Tại tài khoản thất bại : ${response.statusCode} - ${response.body}';
      });
    }
  } catch (e) {
    // Nếu có lỗi trong quá trình gửi yêu cầu, hiển thị lỗi
    setState(() {
      _message = 'Tại tài khoản thất bại : $e';
    });
  }
}

// Kiểm tra email hợp lệ (ví dụ đơn giản)
bool _isEmailValid(String email) {
  final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zAZ0-9.-]+\.[a-zA-Z]{2,}$');
  return emailRegex.hasMatch(email);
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
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              Image.asset('assets/logo.png', height: 160),
              const SizedBox(height: 16),
              // Tiêu đề Create Account
              Text(
                'Create Account',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: const Color.fromARGB(255, 17, 34, 42), // Sử dụng ARGB thay vì Opacity
                ),
              ),
              const SizedBox(height: 32),
              // Ô nhập Tên người dùng
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30.0),
                child: TextField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    labelText: 'Username',
                    hintText: 'Enter your username',
                    prefixIcon: Icon(Icons.person, color: const Color.fromARGB(255, 3, 169, 244)),
                    labelStyle: const TextStyle(color: const Color.fromARGB(255, 3, 169, 244)),
                    hintStyle: const TextStyle(color: const Color.fromARGB(255, 3, 169, 244)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: const Color.fromARGB(255, 3, 169, 244)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: const Color.fromARGB(204, 0, 48, 86)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Ô nhập Email
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30.0),
                child: TextField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    hintText: 'Enter your email',
                    prefixIcon: Icon(Icons.email, color: const Color.fromARGB(255, 3, 169, 244)),
                    labelStyle: const TextStyle(color: Color.fromARGB(153, 0, 48, 86)),
                    hintStyle: const TextStyle(color: Color.fromARGB(102, 0, 48, 86)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: const Color.fromARGB(255, 3, 169, 244)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: const Color.fromARGB(204, 0, 48, 86)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Ô nhập Password
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30.0),
                child: TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: 'Enter your password',
                    prefixIcon: Icon(Icons.lock, color: const Color.fromARGB(255, 3, 169, 244)),
                    labelStyle: const TextStyle(color: Color.fromARGB(153, 0, 48, 86)),
                    hintStyle: const TextStyle(color: Color.fromARGB(102, 0, 48, 86)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: const Color.fromARGB(255, 3, 169, 244)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: const Color.fromARGB(255, 3, 169, 244)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Button tạo tài khoản
              ElevatedButton(
                onPressed: _createAccount,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 3, 169, 244),
                  padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text('Create Account', style: GoogleFonts.poppins(color: Colors.white)),
              ),
              const SizedBox(height: 16),
              Text(_message),
              const SizedBox(height: 32),
              // Dòng "Already have an account?"
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Already have an account?", style: GoogleFonts.poppins(color: const Color.fromARGB(255, 79, 79, 79))),
                  TextButton(
                    onPressed: () {
                      // Điều hướng đến trang đăng nhập
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (context) => const LoginScreen()),
                      );
                    },
                    child: Text('Login', style: GoogleFonts.poppins(color: const Color.fromARGB(255, 3, 169, 244))),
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
