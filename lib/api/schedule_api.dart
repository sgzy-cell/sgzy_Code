import '../constants/api_endpoints.dart';
import '../viewmodels/schedule.dart';
import 'base_api.dart';

class ScheduleApi extends BaseApi {
  static Future<List<Schedule>> getSchedules(String weekStartTime) async {
    // 构建带查询参数的URL，weekStartTime为周一的日期
    final endpoint = '${ApiEndpoints.getSchedules}?weekStartTime=${Uri.encodeComponent(weekStartTime)}';

    final response = await BaseApi.get(endpoint);

    if (response['code'] == 0) {
      final data = response['data'];
      if (data == null) {
        return [];
      }

      List<dynamic> scheduleList;

      if (data is String) {
        scheduleList = BaseApi.parseJsonArray(data);
      } else {
        scheduleList = data as List<dynamic>;
      }

      return scheduleList
          .where((item) => item != null)
          .map((item) => Schedule.fromJson(item as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception(response['message'] ?? '获取日程失败');
    }
  }

  static Future<Schedule?> createSchedule(Map<String, dynamic> scheduleData) async {
    final response = await BaseApi.post(ApiEndpoints.addSchedule, scheduleData);

    if (response['code'] == 0) {
      final data = response['data'];
      if (data == null) {
        return null;
      }
      if (data is String) {
        final parsed = BaseApi.parseJson(data);
        if (parsed == null) {
          return null;
        }
        return Schedule.fromJson(parsed);
      }
      return Schedule.fromJson(data as Map<String, dynamic>);
    } else {
      throw Exception(response['message'] ?? '创建日程失败');
    }
  }

  static Future<void> deleteSchedule(int id) async {
    final response = await BaseApi.delete('${ApiEndpoints.deleteSchedule}/$id');

    if (response['code'] != 0) {
      throw Exception(response['message'] ?? '删除日程失败');
    }
  }
}
