import 'package:http/http.dart' as http;
import 'dart:convert';
import 'base_api.dart';
import '../config/app_config.dart';

class AiApi {
  static Future<Map<String, dynamic>> sendAiMessage(String message) async {
    try {
      final token = await BaseApi.getToken();
      if (token == null) {
        throw Exception('未登录，请先登录');
      }

      final url = '${BaseApi.baseUrl}/schedue/ai-chat';
      
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': token,
        },
        body: jsonEncode({
          'message': message,
        }),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['code'] == 0) {
          return result['data'] ?? {};
        } else {
          throw Exception(result['message'] ?? '操作失败');
        }
      } else {
        throw Exception('请求失败：${response.statusCode}');
      }
    } catch (e) {
      throw Exception('AI 服务异常：${e.toString()}');
    }
  }
}
