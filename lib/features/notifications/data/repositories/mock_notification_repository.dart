import 'dart:async';
import '../../domain/models/notification_model.dart';
import '../../domain/repositories/notification_repository.dart';

class MockNotificationRepository implements NotificationRepository {
  late List<NotificationModel> _mockNotifications;

  MockNotificationRepository() {
    _resetMockData();
  }

  void _resetMockData() {
    _mockNotifications = [
      NotificationModel(
        id: 'notif_1',
        type: 'Leave',
        title: 'Leave Request Approved',
        message: 'Your Casual Leave request for 22 August 2026 has been approved by Priya Sundaram.',
        sourceModule: 'Leave',
        referenceType: 'leave_request',
        referenceId: 'lr_2026_08',
        priority: 'Important',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
      ),
      NotificationModel(
        id: 'notif_2',
        type: 'Payroll',
        title: 'August Payslip Disbursed',
        message: 'Your monthly salary payslip for August 2026 is published and available for download.',
        sourceModule: 'Payroll',
        referenceType: 'payslip',
        referenceId: 'ps_aug_2026',
        priority: 'Normal',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      NotificationModel(
        id: 'notif_3',
        type: 'Request',
        title: 'WFH Request Approved',
        message: 'Your Work-From-Home request for 25 August 2026 has been approved.',
        sourceModule: 'Requests',
        referenceType: 'request',
        referenceId: 'req_wfh_01',
        priority: 'Normal',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      ),
      NotificationModel(
        id: 'notif_4',
        type: 'Document',
        title: 'New Document Added',
        message: 'Form 16 Tax Certificate FY 25-26 has been published to your Documents Vault.',
        sourceModule: 'Documents',
        referenceType: 'document',
        referenceId: 'doc_3',
        priority: 'Normal',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 5)),
      ),
      NotificationModel(
        id: 'notif_5',
        type: 'HR',
        title: 'Quarterly Townhall Announcement',
        message: 'All-Hands Company Townhall scheduled for Friday at 3:00 PM IST in Main Hall.',
        sourceModule: 'HR',
        referenceType: 'announcement',
        referenceId: 'ann_q3',
        priority: 'Important',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ];
  }

  @override
  Future<List<NotificationModel>> getNotifications() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return List<NotificationModel>.from(_mockNotifications);
  }

  @override
  Future<int> getUnreadCount() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return _mockNotifications.where((n) => !n.isRead).length;
  }

  @override
  Future<void> markAsRead(String id) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final index = _mockNotifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _mockNotifications[index] = _mockNotifications[index].copyWith(
        isRead: true,
        readAt: DateTime.now(),
      );
    }
  }

  @override
  Future<void> markAllAsRead() async {
    await Future.delayed(const Duration(milliseconds: 50));
    for (int i = 0; i < _mockNotifications.length; i++) {
      _mockNotifications[i] = _mockNotifications[i].copyWith(
        isRead: true,
        readAt: DateTime.now(),
      );
    }
  }
}
