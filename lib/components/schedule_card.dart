import 'package:flutter/material.dart';
import '../viewmodels/schedule.dart';

class ScheduleCard extends StatelessWidget {
  final Schedule schedule;
  final VoidCallback onTap;

  const ScheduleCard({super.key, required this.schedule, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              schedule.color.withOpacity(0.2),
              schedule.color.withOpacity(0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(8),
          border: Border(
            left: BorderSide(color: schedule.color, width: 3),
          ),
          boxShadow: [
            BoxShadow(
              color: schedule.color.withOpacity(0.15),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                schedule.scheduleName,
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: schedule.color,
                  height: 1.1,
                ),
                softWrap: true,
                maxLines: null,
              ),
              if (schedule.address != null && schedule.address.isNotEmpty) ...[
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 9,
                      color: schedule.color.withOpacity(0.8),
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        schedule.address,
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 9,
                          color: schedule.color.withOpacity(0.8),
                          fontWeight: FontWeight.w500,
                          height: 1.1,
                        ),
                        softWrap: true,
                        maxLines: null,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
