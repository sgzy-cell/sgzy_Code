import 'base_api.dart';
import '../constants/api_endpoints.dart';

class AdminApi extends BaseApi {
  // 获取用户列表（分页）
  static Future<Map<String, dynamic>> getUserList({
    int pageNum = 1,
    int pageSize = 10,
  }) async {
    final response = await BaseApi.post(ApiEndpoints.getUsers, {
      'pageNum': pageNum,
      'pageSize': pageSize,
    });

    final data = response['data'];
    if (data != null) {
      return {
        'list': data['items'] ?? [],
        'total': data['total'] ?? 0,
        'pageNum': data['pageNum'] ?? pageNum,
        'pageSize': data['pageSize'] ?? pageSize,
        'pages': data['pages'] ?? 0,
      };
    }

    return {
      'list': [],
      'total': 0,
      'pageNum': pageNum,
      'pageSize': pageSize,
      'pages': 0,
    };
  }

  // 获取反馈列表
  static Future<List<Map<String, dynamic>>> getFeedbackList() async {
    final response = await BaseApi.get(ApiEndpoints.getFeedbacks);
    final data = response['data'];
    if (data is List) {
      return List<Map<String, dynamic>>.from(data);
    }
    return [];
  }

  // 更新用户信息
  static Future<Map<String, dynamic>> updateUser(Map<String, dynamic> userData) async {
    final response = await BaseApi.put('${ApiEndpoints.editUser}', userData);
    return response;
  }
}
