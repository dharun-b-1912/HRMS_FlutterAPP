import '../models/document_model.dart';

abstract class DocumentRepository {
  Future<List<DocumentModel>> getEmployeeDocuments({
    String? category,
    String? searchQuery,
  });

  Future<DocumentModel?> getDocumentById(String id);
}
