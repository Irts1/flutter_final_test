import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_final_test/Profile.dart';
import 'package:http/http.dart' as http;

class ChangePasswordPage extends StatefulWidget {
  final int userId;
  const ChangePasswordPage({super.key, required this.userId});

  @override
  _ChangePasswordPageState createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isPasswordMatch = true;
  String _errorMessage = '';
  String? _storedOldPassword; // Biến lưu mật khẩu cũ từ API

  // Hàm lấy thông tin người dùng từ API
  Future<void> _getOldPassword() async {
    final response = await http.get(
      Uri.parse('https://dummyjson.com/users/${widget.userId}'),
    );

    if (response.statusCode == 200) {
      // Giải mã JSON và lấy mật khẩu cũ
      final data = jsonDecode(response.body);
      setState(() {
        _storedOldPassword = data['password'];
      });
    } else {
      setState(() {
        _errorMessage = 'Failed to load user data!';
      });
    }
  }

  // Hàm kiểm tra mật khẩu cũ, mới và xác nhận mật khẩu
  Future<void> _updatePassword() async {
    setState(() {
      _errorMessage = ''; // Reset lỗi trước khi kiểm tra
      _isPasswordMatch = true;
    });

    // Kiểm tra nếu các trường trống
    if (_oldPasswordController.text.isEmpty ||
        _newPasswordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      setState(() {
        _errorMessage = 'All fields must be filled!';
      });
      return;
    }

    // Kiểm tra mật khẩu cũ có đúng không (chỉ kiểm tra nếu mật khẩu cũ đã được tải)
    if (_storedOldPassword == null) {
      setState(() {
        _errorMessage = 'Loading user data, please try again!';
      });
      return;
    }

    if (_oldPasswordController.text != _storedOldPassword) {
      setState(() {
        _errorMessage = 'Old password is incorrect!';
      });
      return;
    }

    // Kiểm tra mật khẩu mới có ít nhất 6 ký tự
    if (_newPasswordController.text.length < 6) {
      setState(() {
        _errorMessage = 'New password must be at least 6 characters long!';
      });
      return;
    }

    // Kiểm tra mật khẩu mới và xác nhận mật khẩu có khớp không
    if (_newPasswordController.text != _confirmPasswordController.text) {
      setState(() {
        _isPasswordMatch = false;
      });
      return;
    }

    final response = await http.put(
      Uri.parse('https://dummyjson.com/users/${widget.userId}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'password': _newPasswordController.text,
      }),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated successfully!')),
      );

      // Quay lại trang ProfilePage sau khi cập nhật thành công
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ProfilePage(userData: {
            'id': widget.userId,
          }),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update password')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _getOldPassword(); // Gọi API để lấy mật khẩu cũ khi trang được khởi tạo
  }

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 5, 168, 255),
        title: const Text(
          'Change Password',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Lato',
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: Container(
        padding: const EdgeInsets.all(16.0),
        color: Colors.white, // Nền trắng cho body
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 32),

            // Frame chứa các TextField
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 1,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nhập mật khẩu cũ
                  TextField(
                    controller: _oldPasswordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Old Password',
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Nhập mật khẩu mới
                  TextField(
                    controller: _newPasswordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'New Password',
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Nhập lại mật khẩu mới
                  TextField(
                    controller: _confirmPasswordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Confirm New Password',
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Thông báo lỗi nếu mật khẩu không khớp
                  if (!_isPasswordMatch)
                    const Text(
                      'Passwords do not match!',
                      style: TextStyle(color: Colors.red),
                    ),

                  // Hiển thị thông báo lỗi chung nếu có
                  if (_errorMessage.isNotEmpty)
                    Text(
                      _errorMessage,
                      style: const TextStyle(color: Colors.red),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Nút cập nhật mật khẩu
            Center(
              child: ElevatedButton(
                onPressed: _updatePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 5, 168, 255), // Nền nút xanh
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 12),
                  textStyle: const TextStyle(fontSize: 16),
                ),
                child: const Text(
                  'Update Password',
                  style: TextStyle(color: Colors.white), // Chữ nút màu trắng
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
