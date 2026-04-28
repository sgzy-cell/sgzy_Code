import 'package:flutter/material.dart';

import 'Health.dart';
import 'Profile.dart';
import 'Schedule.dart';
import 'Sport.dart';


class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          SchedulePage(),
          SportPage(),
          HealthPage(),
          ProfilePage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "日程"),
          BottomNavigationBarItem(icon: Icon(Icons.directions_run), label: "运动"),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: "健康"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "我的"),
        ],
      ),
    );
  }
}

// ===================== 课表页面（美化版 · 可自定义时间） =====================



// ===================== 运动页面 =====================
// class SportPage extends StatelessWidget {
//   const SportPage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("运动"),
//         centerTitle: true,
//         backgroundColor: Colors.blueAccent,
//         foregroundColor: Colors.white,
//       ),
//       body: const Center(child: Text("🏃 运动页面", style: TextStyle(fontSize: 24))),
//     );
//   }
// }

// ===================== 健康页面 =====================
// class HealthPage extends StatelessWidget {
//   const HealthPage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("健康"),
//         centerTitle: true,
//         backgroundColor: Colors.blueAccent,
//         foregroundColor: Colors.white,
//       ),
//       body: const Center(child: Text("❤️ 健康页面", style: TextStyle(fontSize: 24))),
//     );
//   }
// }

// ===================== 个人中心 =====================
// class ProfilePage extends StatelessWidget {
//   const ProfilePage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("我的"),
//         centerTitle: true,
//         backgroundColor: Colors.blueAccent,
//         foregroundColor: Colors.white,
//       ),
//       body: const Center(child: Text("👤 个人中心", style: TextStyle(fontSize: 24))),
//     );
//   }
// }