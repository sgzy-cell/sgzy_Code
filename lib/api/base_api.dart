import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class BaseApi {
  // 从配置类获取baseUrl
  static const String baseUrl = AppConfig.baseUrl;

  // 获取存储的Token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // 保存Token
  static Future<void>  saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  // 清除Token
  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  // 通用GET请求
  static Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final token = await getToken();
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(milliseconds: AppConfig.connectTimeout),
        onTimeout: () {
          throw Exception('请求超时，请检查网络连接');
        },
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('网络请求失败: ${e.toString()}');
    }
  }

  // 通用POST请求
  static Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data) async {
    try {
      final token = await getToken();
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      ).timeout(
        const Duration(milliseconds: AppConfig.connectTimeout),
        onTimeout: () {
          throw Exception('请求超时，请检查网络连接');
        },
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('网络请求失败: ${e.toString()}');
    }
  }

  // 通用PUT请求
  static Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> data) async {
    try {
      final token = await getToken();
      final response = await http.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      ).timeout(
        const Duration(milliseconds: AppConfig.connectTimeout),
        onTimeout: () {
          throw Exception('请求超时，请检查网络连接');
        },
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('网络请求失败: ${e.toString()}');
    }
  }

  // 通用DELETE请求
  static Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final token = await getToken();
      final response = await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(milliseconds: AppConfig.connectTimeout),
        onTimeout: () {
          throw Exception('请求超时，请检查网络连接');
        },
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('网络请求失败: ${e.toString()}');
    }
  }

  // 处理响应
  static Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return data;
      } else if (response.statusCode == 401) {
        throw Exception('未授权，请重新登录');
      } else if (response.statusCode == 403) {
        throw Exception('禁止访问');
      } else if (response.statusCode == 404) {
        throw Exception('请求的资源不存在');
      } else if (response.statusCode >= 500) {
        throw Exception('服务器错误，请稍后重试');
      } else {
        throw Exception(data['message'] ?? '请求失败');
      }
    } catch (e) {
      if (e is FormatException) {
        throw Exception('响应数据格式错误');
      }
      rethrow;
    }
  }
}

