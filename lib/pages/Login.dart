import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:schedule_hub/routes/app_routes.dart';
import 'package:schedule_hub/utils/jwt_util.dart';

import '../api/auth_api.dart';
import '../stores/user_store.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> with SingleTickerProviderStateMixin {
  final TextEditingController _usernameCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _slideAnimation = Tween<double>(begin: 50, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24F2FE)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32.0),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _slideAnimation.value),
                  child: Opacity(
                    opacity: _fadeAnimation.value,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: Card(
                        elevation: 20,
                        shadowColor: Colors.cyanAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(28.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                '登录',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blueAccent,
                                ),
                              ),
                              const SizedBox(height: 32),
                              _buildAnimatedTextField(
                                controller: _usernameCtrl,
                                label: '用户名',
                                icon: Icons.person,
                              ),
                              const SizedBox(height: 16),
                              _buildAnimatedTextField(
                                controller: _passwordCtrl,
                                label: '密码',
                                icon: Icons.lock,
                                isPassword: true,
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    backgroundColor: Colors.blueAccent,
                                  ),
                                  onPressed: _handleLogin,
                                  child: const Text(
                                    '登录',
                                    style: TextStyle(fontSize: 16, color: Colors.white),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: () {
                                  Navigator.pushNamed(context, '/register');
                                },
                                child: const Text(
                                  '没有账号？去注册',
                                  style: TextStyle(color: Colors.blueAccent),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // 修复后的输入框
  Widget _buildAnimatedTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
  }) {
    return Focus(
      child: Builder(
        builder: (context) {
          final focusNode = Focus.of(context);
          return TextField(
            controller: controller,
            obscureText: isPassword,
            decoration: InputDecoration(
              labelText: label,
              prefixIcon: Icon(
                icon,
                color: focusNode.hasFocus ? Colors.blueAccent : Colors.grey,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: focusNode.hasFocus ? Colors.blueAccent : Colors.grey,
                  width: 2,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.grey, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleLogin() async {
    final username = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('用户名和密码不能为空')),
      );
      return;
    }
    // Navigator.pushReplacementNamed(context, '/home'); //前端测试使用，直接跳转主页
    try {
      // 显示加载状态
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // 调用后端接口
      final result = await AuthApi.login(username, password);

      // 关闭加载对话框
      Navigator.pop(context);
      final code = result['code'];
      final message = result['message'] ?? '未知错误';

      if (code == 0 && result['data'] != null) {
        final token = result['data'].toString();
        final jwtUsername = JwtUtil.getUsername(token) ?? username;
        final jwtNickname = JwtUtil.getNickname(token) ?? username;
        final role = JwtUtil.getRole(token);
        final height = JwtUtil.getHeight(token) ?? 0.0;
        final weight = JwtUtil.getWeight(token) ?? 0.0;
        final bmi  = JwtUtil.getBMI(token);
        final studentId = JwtUtil.getStudentId(token);
        final jwPassword = JwtUtil.getJwPassword(token);

          // 保存用户信息到 UserStore
          UserStore().updateBasicInfo(
            jwtUsername,
            jwtNickname, // 昵称暂时使用用户名
          );
          UserStore().updateHeightWeight(height, weight);
          if (bmi != null) {
            UserStore().updateBMI(bmi);
          }
          UserStore().updateStudentInfo(studentId, jwPassword);

        // 跳转到首页
          if (role == 1) {
            Navigator.pushReplacementNamed(context, AppRoutes.admin);
          }
          else {
            Navigator.pushReplacementNamed(context, AppRoutes.home);
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('登录失败：$message')),
          );
        }
    } catch (e) {
      // 关闭加载对话框
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('登录失败：${e.toString()}')),
      );
    }
  }
}