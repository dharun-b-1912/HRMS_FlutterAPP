import 'package:dio/dio.dart';
import 'package:hrms_app/app/config/app_config.dart';
import '../../domain/models/notification_model.dart';
import '../../domain/repositories/notification_repository.dart';
import 'mock_notification_repository.dart';

class SupabaseNotificationRepository implements NotificationRepository {
  final Dio _dio;
  final MockNotificationRepository _mockFallback;

  SupabaseNotificationRepository([Dio? dio])
      : _dio = dio ?? Dio(),
        _mockFallback = MockNotificationRepository();

  String get _baseUrl => '${AppConfig.current.apiBaseUrl}/rest/v1';

  @override
  Future<List<NotificationModel>> getNotifications() async {
    if (AppConfig.current.enableMockData) {
      return await _mockFallback.getNotifications();
    }
    try {
      final response = await _dio.get('$_baseUrl/employee_notifications?select=*&order=created_at.desc');
      final list = response.data as List<dynamic>;
      final notifs = list.map((json) => NotificationModel.fromJson(json as Map<String, dynamic>)).toList();
      return notifs.isEmpty && AppConfig.current.enableMockData ? await _mockFallback.getNotifications() : notifs;
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _mockFallback.getNotifications();
      }
      rethrow;
    }
  }

  @override
  Future<int> getUnreadCount() async {
    if (AppConfig.current.enableMockData) {
      return await _mockFallback.getUnreadCount();
    }
    try {
      final response = await _dio.get('$_baseUrl/employee_notifications?is_read=eq.false&select=id');
      final list = response.data as List<dynamic>;
      return list.length;
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _mockFallback.getUnreadCount();
      }
      rethrow;
    }
  }

  @override
  Future<void> markAsRead(String id) async {
    if (AppConfig.current.enableMockData) {
      return await _mockFallback.markAsRead(id);
    }
    try {
      await _dio.patch(
        '$_baseUrl/employee_notifications?id=eq.$id',
        data: {
          'is_read': true,
          'read_at': DateTime.now().toIso8601String(),
        },
      );
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _mockFallback.markAsRead(id);
      }
      rethrow;
    }
  }

  @override
  Future<void> markAllAsRead() async {
    if (AppConfig.current.enableMockData) {
      return await _mockFallback.markAllAsRead();
    }
    try {
      await _dio.patch(
        '$_baseUrl/employee_notifications?is_read=eq.false',
        data: {
          'is_read': true,
          'read_at': DateTime.now().toIso8601String(),
        },
      );
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _mockFallback.markAllAsRead();
      }
      rethrow;
    }
  }
}
