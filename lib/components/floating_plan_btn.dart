import 'package:flutter/material.dart';

class FloatingPlanBtn extends StatelessWidget {
  // 点击事件由外部传入，UI 本身不写逻辑
  final VoidCallback onPressed;

  const FloatingPlanBtn({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: Colors.blueAccent,
      foregroundColor: Colors.white,
      elevation: 4,
      onPressed: onPressed,
      child: const Icon(Icons.add),
    );
  }
}