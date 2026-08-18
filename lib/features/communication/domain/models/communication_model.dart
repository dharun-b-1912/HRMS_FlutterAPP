enum CommunicationCategory {
  all,
  policy,
  memo,
  circular,
  event,
  general;

  String get displayName {
    switch (this) {
      case CommunicationCategory.all:
        return 'All';
      case CommunicationCategory.policy:
        return 'Policy';
      case CommunicationCategory.memo:
        return 'Memo';
      case CommunicationCategory.circular:
        return 'Circular';
      case CommunicationCategory.event:
        return 'Event';
      case CommunicationCategory.general:
        return 'General';
    }
  }

  static CommunicationCategory fromString(String category) {
    switch (category.toLowerCase()) {
      case 'policy':
        return CommunicationCategory.policy;
      case 'memo':
        return CommunicationCategory.memo;
      case 'circular':
        return CommunicationCategory.circular;
      case 'event':
        return CommunicationCategory.event;
      default:
        return CommunicationCategory.general;
    }
  }
}

class CommunicationItem {
  final String id;
  final String companyId;
  final CommunicationCategory category;
  final String priority; // "Normal", "Important", "Urgent"
  final String title;
  final String summary;
  final String content;
  final String authorName;
  final String publishedDate;
  final bool isUnread;
  final bool requiresAcknowledgement;
  final bool isAcknowledged;
  final String? attachmentName;

  const CommunicationItem({
    required this.id,
    this.companyId = 'TEST-COMPANY-001',
    required this.category,
    this.priority = 'Normal',
    required this.title,
    required this.summary,
    required this.content,
    required this.authorName,
    required this.publishedDate,
    this.isUnread = false,
    this.requiresAcknowledgement = false,
    this.isAcknowledged = false,
    this.attachmentName,
  });

  CommunicationItem copyWith({
    bool? isUnread,
    bool? isAcknowledged,
  }) {
    return CommunicationItem(
      id: id,
      companyId: companyId,
      category: category,
      priority: priority,
      title: title,
      summary: summary,
      content: content,
      authorName: authorName,
      publishedDate: publishedDate,
      isUnread: isUnread ?? this.isUnread,
      requiresAcknowledgement: requiresAcknowledgement,
      isAcknowledged: isAcknowledged ?? this.isAcknowledged,
      attachmentName: attachmentName,
    );
  }

  factory CommunicationItem.fromJson(Map<String, dynamic> json) {
    return CommunicationItem(
      id: json['id'] as String,
      companyId: json['company_id'] as String? ?? '',
      category: CommunicationCategory.fromString(json['category'] as String? ?? 'General'),
      priority: json['priority'] as String? ?? 'Normal',
      title: json['title'] as String? ?? 'Announcement',
      summary: json['summary'] as String? ?? '',
      content: json['content'] as String? ?? '',
      authorName: json['author_name'] as String? ?? 'Executive Office',
      publishedDate: json['published_at'] as String? ?? 'Today',
      isUnread: json['is_unread'] as bool? ?? false,
      requiresAcknowledgement: json['requires_acknowledgement'] as bool? ?? false,
      isAcknowledged: json['is_acknowledged'] as bool? ?? false,
      attachmentName: json['attachment_name'] as String?,
    );
  }
}
