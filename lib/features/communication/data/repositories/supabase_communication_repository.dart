import 'package:dio/dio.dart';
import 'package:hrms_app/app/config/app_config.dart';
import '../../domain/models/communication_model.dart';
import '../../domain/repositories/communication_repository.dart';
import 'mock_communication_repository.dart';

class SupabaseCommunicationRepository implements CommunicationRepository {
  final Dio _dio;
  final MockCommunicationRepository _fallback;

  SupabaseCommunicationRepository([Dio? dio])
      : _dio = dio ?? Dio(),
        _fallback = MockCommunicationRepository();

  String get _baseUrl => '${AppConfig.current.apiBaseUrl}/rest/v1';

  @override
  Future<List<CommunicationItem>> getCommunicationFeed() async {
    if (AppConfig.current.enableMockData) {
      return await _fallback.getCommunicationFeed();
    }
    try {
      final response = await _dio.get('$_baseUrl/company_announcements?select=*&order=published_at.desc');
      final list = (response.data as List<dynamic>)
          .map((json) => CommunicationItem.fromJson(json as Map<String, dynamic>))
          .toList();
      return list.isEmpty && AppConfig.current.enableMockData ? await _fallback.getCommunicationFeed() : list;
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _fallback.getCommunicationFeed();
      }
      rethrow;
    }
  }

  @override
  Future<void> markAsRead(String id) async {
    if (AppConfig.current.enableMockData) {
      return await _fallback.markAsRead(id);
    }
    try {
      await _dio.post(
        '$_baseUrl/announcement_reads',
        data: {'announcement_id': id, 'read_at': DateTime.now().toIso8601String()},
      );
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _fallback.markAsRead(id);
      }
      rethrow;
    }
  }

  @override
  Future<void> acknowledgeAnnouncement(String id) async {
    if (AppConfig.current.enableMockData) {
      return await _fallback.acknowledgeAnnouncement(id);
    }
    try {
      await _dio.post(
        '$_baseUrl/announcement_acknowledgements',
        data: {'announcement_id': id, 'acknowledged_at': DateTime.now().toIso8601String()},
      );
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _fallback.acknowledgeAnnouncement(id);
      }
      rethrow;
    }
  }
}
