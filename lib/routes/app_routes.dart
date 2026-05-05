import 'package:flutter/material.dart';
import '../pages/Login.dart';
import '../pages/Register.dart';
import '../pages/Home.dart';
import '../pages/AdminHome.dart';

class AppRoutes {
  // 路由名称常量
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String admin = '/admin';

  // 路由配置
  static Map<String, WidgetBuilder> getRoutes() {
    return {
      login: (context) => const Login(),
      register: (context) => const Register(),
      home: (context) => const Home(),
      admin: (context) => const AdminHome(),
    };
  }

  // 初始路由
  static const String initialRoute = login;
}
