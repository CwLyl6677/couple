// lib/services/api_service.dart
import 'dart:io';
import 'package:dio/dio.dart';
import '../config.dart';
import 'storage_service.dart';

class ApiService {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConfig.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  static Options get _authOpts => Options(headers: {
    'Authorization': 'Bearer ${StorageService.token}'
  });

  // ===== 认证 =====

  static Future<Map<String, dynamic>> register(String nickname) async {
    final res = await _dio.post('/api/auth/register', data: {'nickname': nickname});
    return res.data;
  }

  static Future<Map<String, dynamic>> getMe() async {
    final res = await _dio.get('/api/auth/me', options: _authOpts);
    return res.data;
  }

  static Future<Map<String, dynamic>> updateProfile({String? nickname, String? avatar}) async {
    final res = await _dio.post('/api/auth/update_profile',
        data: {if (nickname != null) 'nickname': nickname, if (avatar != null) 'avatar': avatar},
        options: _authOpts);
    return res.data;
  }

  static Future<Map<String, dynamic>> joinCouple(String coupleCode) async {
    final res = await _dio.post('/api/auth/couple/join',
        data: {'coupleCode': coupleCode}, options: _authOpts);
    return res.data;
  }

  // ===== 位置（轮询备用）=====

  static Future<void> uploadLocation(double lat, double lng) async {
    await _dio.post('/api/user/location',
        data: {'lat': lat, 'lng': lng}, options: _authOpts);
  }

  static Future<Map<String, dynamic>> getPartnerLocation() async {
    final res = await _dio.get('/api/user/partner_location', options: _authOpts);
    return res.data;
  }

  // ===== 约会计划 =====

  static Future<List> getPlans() async {
    final res = await _dio.get('/api/date/plans', options: _authOpts);
    return res.data;
  }

  static Future<Map<String, dynamic>> createPlan(
      String title, String startDate, String endDate) async {
    final res = await _dio.post('/api/date/plans',
        data: {'title': title, 'startDate': startDate, 'endDate': endDate},
        options: _authOpts);
    return res.data;
  }

  static Future<void> deletePlan(String id) async {
    await _dio.delete('/api/date/plans/$id', options: _authOpts);
  }

  static Future<List> getTasks(String planId) async {
    final res = await _dio.get('/api/date/tasks/$planId', options: _authOpts);
    return res.data;
  }

  static Future<Map<String, dynamic>> createTask(
      String planId, String text, String taskDate) async {
    final res = await _dio.post('/api/date/tasks',
        data: {'planId': planId, 'text': text, 'taskDate': taskDate},
        options: _authOpts);
    return res.data;
  }

  static Future<Map<String, dynamic>> toggleTask(String id) async {
    final res = await _dio.patch('/api/date/tasks/$id/toggle', options: _authOpts);
    return res.data;
  }

  static Future<void> deleteTask(String id) async {
    await _dio.delete('/api/date/tasks/$id', options: _authOpts);
  }

  // ===== 头像上传 =====

  static Future<String> uploadAvatar(File file) async {
    final formData = FormData.fromMap({
      'avatar': await MultipartFile.fromFile(file.path)
    });
    final res = await _dio.post('/api/upload/avatar',
        data: formData, options: _authOpts);
    return res.data['url'];
  }
}
