import 'package:flutter/material.dart';

class Schedule {
  final String id;
  final String title;
  final String location; // 新增 地点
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
}