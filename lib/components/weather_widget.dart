import 'package:flutter/material.dart';

class WeatherWidget extends StatelessWidget {
  // 预留后台数据字段
  final String weather;
  final int temperature;
  final String city;

  const WeatherWidget({
    super.key,
    required this.weather,
    required this.temperature,
    this.city = "当前位置",
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // 清新渐变背景
        gradient: LinearGradient(
          colors: [Colors.lightBlue.shade50, Colors.blue.shade100],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // 大尺寸天气图标
          Icon(
            weather == "多云" ? Icons.cloud : Icons.sunny,
            color: Colors.orangeAccent,
            size: 46,
          ),
          const SizedBox(width: 16),

          // 温度 + 天气
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "$temperature°C",
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "$weather · $city",
                style: const TextStyle(fontSize: 13, color: Colors.blueGrey),
              ),
            ],
          ),

          const Spacer(),

          // 运动温馨提示
          const Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text("适宜运动", style: TextStyle(color: Colors.green, fontSize: 12)),
              SizedBox(height: 4),
              Text("空气良好", style: TextStyle(color: Colors.grey, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}