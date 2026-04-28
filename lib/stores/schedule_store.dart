import 'package:flutter/material.dart';

class Schedule {
  final String id;
  final String title;
  final String location; // 新增
  final String remark;
  final int weekDay;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final Color color;

  Schedule({
    required this.id,
    required this.title,
    required this.location, // 新增
    required this.remark,
    required this.weekDay,
    required this.startTime,
    required this.endTime,
    required this.color,
  });

  // 后端 JSON 转换（预留）
  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      location: json['location'] ?? '',
      remark: json['remark'] ?? '',
      weekDay: json['weekDay'] ?? 1,
      startTime: TimeOfDay(
        hour: json['startHour'] ?? 8,
        minute: json['startMinute'] ?? 0,
      ),
      endTime: TimeOfDay(
        hour: json['endHour'] ?? 9,
        minute: json['endMinute'] ?? 0,
      ),
      color: Color(json['color'] ?? 0xFF5B86E5),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'location': location,
      'remark': remark,
      'weekDay': weekDay,
      'startHour': startTime.hour,
      'startMinute': startTime.minute,
      'endHour': endTime.hour,
      'endMinute': endTime.minute,
      'color': color.value,
    };
  }
}