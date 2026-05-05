import 'package:flutter/material.dart';

class Schedule {
  final int id;
  final String scheduleName;
  final int createrId;
  final int role;
  final String address;
  final String teacherName;
  final DateTime createTime;
  final DateTime updateTime;
  final DateTime startTime;
  final DateTime endTime;

  Schedule({
    required this.id,
    required this.scheduleName,
    required this.createrId,
    required this.role,
    required this.address,
    required this.teacherName,
    required this.createTime,
    required this.updateTime,
    required this.startTime,
    required this.endTime,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: json['id'] as int? ?? 0,
      scheduleName: json['scheduleName'] as String? ?? json['schedueName'] as String? ?? '',
      createrId: json['createrId'] as int? ?? 0,
      role: json['role'] as int? ?? 0,
      address: json['address'] as String? ?? '',
      teacherName: json['teacherName'] as String? ?? '',
      createTime: json['createTime'] != null
          ? DateTime.parse(json['createTime'].toString())
          : DateTime.now(),
      updateTime: json['updateTime'] != null
          ? DateTime.parse(json['updateTime'].toString())
          : DateTime.now(),
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'].toString())
          : DateTime.now(),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'].toString())
          : DateTime.now(),
    );
  }


  int get weekDay => startTime.weekday;

  Color get color {
    switch (role) {
      case 0:
        return const Color(0xFF5B86E5);
      case 1:
        return const Color(0xFFFF6B6B);
      case 2:
        return const Color(0xFF4ECDC4);
      default:
        return const Color(0xFF5B86E5);
    }
  }
}
