class DocumentModel {
  final String id;
  final String companyId;
  final String employeeId;
  final String title;
  final String category;
  final String description;
  final String fileName;
  final String fileType;
  final String fileSize;
  final String storagePath;
  final String status;
  final DateTime uploadedAt;

  const DocumentModel({
    required this.id,
    this.companyId = 'TEST-COMPANY-001',
    this.employeeId = 'EMP001',
    required this.title,
    required this.category,
    this.description = '',
    required this.fileName,
    this.fileType = 'PDF',
    required this.fileSize,
    required this.storagePath,
    this.status = 'Available',
    required this.uploadedAt,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'] as String,
      companyId: json['company_id'] as String? ?? '',
      employeeId: json['employee_id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled Document',
      category: json['category'] as String? ?? 'Employment',
      description: json['description'] as String? ?? '',
      fileName: json['file_name'] as String? ?? 'document.pdf',
      fileType: json['file_type'] as String? ?? 'PDF',
      fileSize: json['file_size'] as String? ?? '1.0 MB',
      storagePath: json['storage_path'] as String? ?? '',
      status: json['status'] as String? ?? 'Available',
      uploadedAt: json['uploaded_at'] != null
          ? DateTime.parse(json['uploaded_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'employee_id': employeeId,
      'title': title,
      'category': category,
      'description': description,
      'file_name': fileName,
      'file_type': fileType,
      'file_size': fileSize,
      'storage_path': storagePath,
      'status': status,
      'uploaded_at': uploadedAt.toIso8601String(),
    };
  }
}
