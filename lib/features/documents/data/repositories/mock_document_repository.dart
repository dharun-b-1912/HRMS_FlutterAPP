import 'dart:async';
import '../../domain/models/document_model.dart';
import '../../domain/repositories/document_repository.dart';

class MockDocumentRepository implements DocumentRepository {
  final List<DocumentModel> _mockDocs = [
    DocumentModel(
      id: 'doc_1',
      title: 'Employment Agreement Contract',
      category: 'Employment',
      description: 'Official full-time employment agreement contract signed on joining.',
      fileName: 'Employment_Agreement_Arun_Kumar.pdf',
      fileType: 'PDF',
      fileSize: '2.4 MB',
      storagePath: 'employee-documents/TEST-COMPANY-001/EMP001/doc_1/contract.pdf',
      status: 'Available',
      uploadedAt: DateTime(2025, 1, 15),
    ),
    DocumentModel(
      id: 'doc_2',
      title: 'Company Code of Conduct 2026',
      category: 'Employment',
      description: 'Standard workplace ethics and company policy compliance documentation.',
      fileName: 'Code_of_Conduct_2026.pdf',
      fileType: 'PDF',
      fileSize: '1.1 MB',
      storagePath: 'employee-documents/TEST-COMPANY-001/EMP001/doc_2/code_of_conduct.pdf',
      status: 'Available',
      uploadedAt: DateTime(2026, 3, 1),
    ),
    DocumentModel(
      id: 'doc_3',
      title: 'Form 16 Tax Certificate FY 25-26',
      category: 'Tax',
      description: 'Income Tax Form 16 certificate for Financial Year 2025–2026.',
      fileName: 'Form16_FY25-26.pdf',
      fileType: 'PDF',
      fileSize: '850 KB',
      storagePath: 'employee-documents/TEST-COMPANY-001/EMP001/doc_3/form16.pdf',
      status: 'Available',
      uploadedAt: DateTime(2026, 6, 10),
    ),
    DocumentModel(
      id: 'doc_4',
      title: 'National Identity & Address Proof',
      category: 'Identity',
      description: 'Verified copy of Aadhar and PAN identity card records.',
      fileName: 'Identity_Verification_Docs.pdf',
      fileType: 'PDF',
      fileSize: '1.8 MB',
      storagePath: 'employee-documents/TEST-COMPANY-001/EMP001/doc_4/id_proof.pdf',
      status: 'Available',
      uploadedAt: DateTime(2025, 1, 16),
    ),
    DocumentModel(
      id: 'doc_5',
      title: 'Group Health Insurance Card',
      category: 'Benefits',
      description: 'Medical insurance policy e-card and cashless hospitalization details.',
      fileName: 'Health_Insurance_Card.pdf',
      fileType: 'PDF',
      fileSize: '620 KB',
      storagePath: 'employee-documents/TEST-COMPANY-001/EMP001/doc_5/insurance.pdf',
      status: 'Available',
      uploadedAt: DateTime(2026, 1, 5),
    ),
  ];

  @override
  Future<List<DocumentModel>> getEmployeeDocuments({
    String? category,
    String? searchQuery,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    var results = List<DocumentModel>.from(_mockDocs);

    if (category != null && category.isNotEmpty && category != 'All') {
      results = results.where((d) => d.category.toLowerCase() == category.toLowerCase()).toList();
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.toLowerCase().trim();
      results = results.where((d) =>
        d.title.toLowerCase().contains(q) ||
        d.category.toLowerCase().contains(q) ||
        d.fileName.toLowerCase().contains(q)
      ).toList();
    }

    return results;
  }

  @override
  Future<DocumentModel?> getDocumentById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _mockDocs.firstWhere(
      (d) => d.id == id,
      orElse: () => _mockDocs.first,
    );
  }
}
