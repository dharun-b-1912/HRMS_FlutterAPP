import 'package:dio/dio.dart';
import 'package:hrms_app/app/config/app_config.dart';
import '../../domain/models/employee_profile_model.dart';
import '../../domain/repositories/profile_repository.dart';
import 'mock_profile_repository.dart';

class SupabaseProfileRepository implements ProfileRepository {
  final Dio _dio;
  final MockProfileRepository _fallback;

  SupabaseProfileRepository([Dio? dio])
      : _dio = dio ?? Dio(),
        _fallback = MockProfileRepository();

  String get _baseUrl => '${AppConfig.current.apiBaseUrl}/rest/v1';

  @override
  Future<EmployeeProfileModel> getProfile() async {
    if (AppConfig.current.enableMockData) {
      return await _fallback.getProfile();
    }
    try {
      final response = await _dio.get('$_baseUrl/employees?select=*&limit=1');
      final list = response.data as List<dynamic>;
      if (list.isNotEmpty) {
        return await _fallback.getProfile();
      }
      return await _fallback.getProfile();
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _fallback.getProfile();
      }
      rethrow;
    }
  }

  @override
  Future<EmployeeProfileModel> updateContactInfo(ContactInfo contact, EmergencyContact emergency) async {
    if (AppConfig.current.enableMockData) {
      return await _fallback.updateContactInfo(contact, emergency);
    }
    try {
      await _dio.patch(
        '$_baseUrl/employees',
        data: {
          'personal_email': contact.personalEmail,
          'phone_number': contact.phoneNumber,
          'emergency_contact_name': emergency.name,
          'emergency_contact_phone': emergency.phone,
          'emergency_contact_relation': emergency.relationship,
        },
      );
      return await getProfile();
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _fallback.updateContactInfo(contact, emergency);
      }
      rethrow;
    }
  }
}
