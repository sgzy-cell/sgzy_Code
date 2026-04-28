import 'package:flutter/material.dart';

class RopeSport extends StatelessWidget {
  const RopeSport({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("跳绳运动"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          "🪀 跳绳记录页面",
          style: TextStyle(fontSize: 22, color: Colors.grey),
        ),
      ),
    );
  }
}