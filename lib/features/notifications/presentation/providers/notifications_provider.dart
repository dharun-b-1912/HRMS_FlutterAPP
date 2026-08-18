import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/config/app_config.dart';
import 'package:hrms_app/features/auth/presentation/providers/test_account_provider.dart';
import '../../domain/models/notification_model.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../data/repositories/mock_notification_repository.dart';
import '../../data/repositories/supabase_notification_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  if (AppConfig.current.enableMockData) {
    return MockNotificationRepository();
  }
  return SupabaseNotificationRepository();
});

class NotificationsNotifier extends StateNotifier<AsyncValue<List<NotificationModel>>> {
  final NotificationRepository _repository;

  NotificationsNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    state = const AsyncValue.loading();
    try {
      final list = await _repository.getNotifications();
      if (mounted) {
        state = AsyncValue.data(list);
      }
    } catch (e, st) {
      if (mounted) {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<void> markAsRead(String id) async {
    final currentList = state.valueOrNull;
    if (currentList != null) {
      final updated = currentList.map((n) {
        if (n.id == id) {
          return n.copyWith(isRead: true, readAt: DateTime.now());
        }
        return n;
      }).toList();
      if (mounted) {
        state = AsyncValue.data(updated);
      }
    }

    try {
      await _repository.markAsRead(id);
    } catch (_) {
      // Retain optimistic read state locally
    }
  }

  Future<void> markAllAsRead() async {
    final currentList = state.valueOrNull;
    if (currentList != null) {
      final updated = currentList.map((n) => n.copyWith(isRead: true, readAt: DateTime.now())).toList();
      if (mounted) {
        state = AsyncValue.data(updated);
      }
    }

    try {
      await _repository.markAllAsRead();
    } catch (_) {
      // Retain optimistic read state locally
    }
  }
}

final notificationsNotifierProvider = StateNotifierProvider<NotificationsNotifier, AsyncValue<List<NotificationModel>>>((ref) {
  final repo = ref.watch(notificationRepositoryProvider);
  final notifier = NotificationsNotifier(repo);

  ref.listen(testAccountNotifierProvider.select((s) => s.activeAccount.employeeId), (previous, next) {
    if (previous != null && previous.isNotEmpty && previous != next) {
      notifier.loadNotifications();
    }
  });

  return notifier;
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final asyncNotifications = ref.watch(notificationsNotifierProvider);
  return asyncNotifications.maybeWhen(
    data: (list) => list.where((n) => !n.isRead).length,
    orElse: () => 0,
  );
});
