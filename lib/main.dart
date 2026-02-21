import 'package:flutter/material.dart';
import 'package:gym_app_fix/pages/home_page.dart';
import 'package:gym_app_fix/pages/signup_page.dart';
import 'package:gym_app_fix/pages/students_list_page.dart';
import 'pages/login_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const StudentsListPage(), 
    );
  }
}
