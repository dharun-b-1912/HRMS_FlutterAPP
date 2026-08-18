import 'package:dio/dio.dart';
import 'package:hrms_app/app/config/app_config.dart';
import '../../domain/models/document_model.dart';
import '../../domain/repositories/document_repository.dart';
import 'mock_document_repository.dart';

class SupabaseDocumentRepository implements DocumentRepository {
  final Dio _dio;
  final MockDocumentRepository _mockFallback;

  SupabaseDocumentRepository([Dio? dio])
      : _dio = dio ?? Dio(),
        _mockFallback = MockDocumentRepository();

  String get _baseUrl => '${AppConfig.current.apiBaseUrl}/rest/v1';

  @override
  Future<List<DocumentModel>> getEmployeeDocuments({
    String? category,
    String? searchQuery,
  }) async {
    if (AppConfig.current.enableMockData) {
      return await _mockFallback.getEmployeeDocuments(category: category, searchQuery: searchQuery);
    }
    try {
      var query = '$_baseUrl/employee_documents?select=*&order=uploaded_at.desc';
      if (category != null && category.isNotEmpty && category != 'All') {
        query += '&category=eq.$category';
      }
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        query += '&title=ilike.*${searchQuery.trim()}*';
      }

      final response = await _dio.get(query);
      final list = response.data as List<dynamic>;
      final docs = list.map((json) => DocumentModel.fromJson(json as Map<String, dynamic>)).toList();
      return docs.isEmpty && AppConfig.current.enableMockData
          ? await _mockFallback.getEmployeeDocuments(category: category, searchQuery: searchQuery)
          : docs;
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _mockFallback.getEmployeeDocuments(category: category, searchQuery: searchQuery);
      }
      rethrow;
    }
  }

  @override
  Future<DocumentModel?> getDocumentById(String id) async {
    if (AppConfig.current.enableMockData) {
      return await _mockFallback.getDocumentById(id);
    }
    try {
      final response = await _dio.get('$_baseUrl/employee_documents?id=eq.$id&select=*');
      final list = response.data as List<dynamic>;
      if (list.isNotEmpty) {
        return DocumentModel.fromJson(list.first as Map<String, dynamic>);
      }
      if (AppConfig.current.enableMockData) {
        return await _mockFallback.getDocumentById(id);
      }
      return null;
    } catch (_) {
      if (AppConfig.current.enableMockData) {
        return await _mockFallback.getDocumentById(id);
      }
      rethrow;
    }
  }
}
