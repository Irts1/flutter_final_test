import 'package:path_provider/path_provider.dart';
import 'dart:io';

Future<void> printDirectoryPath() async {
  final directory = await getApplicationDocumentsDirectory();
  print('Directory path: ${directory.path}'); // In ra đường dẫn thư mục
}

void main() {
  printDirectoryPath();
}