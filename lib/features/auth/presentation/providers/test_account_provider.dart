import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/core/storage/local_storage_service.dart';
import 'package:hrms_app/features/auth/domain/models/test_account.dart';
import 'package:hrms_app/features/auth/data/repositories/test_account_repository.dart';
import 'package:hrms_app/features/dashboard/presentation/providers/dashboard_view_mode_provider.dart';
import 'package:hrms_app/shared/models/user_role.dart';
import 'auth_provider.dart';

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  throw UnimplementedError('LocalStorageService must be overridden in ProviderScope');
});

final testAccountRepositoryProvider = Provider<TestAccountRepository>((ref) {
  final localStorage = ref.watch(localStorageServiceProvider);
  return TestAccountRepository(localStorage);
});

class TestAccountState {
  final TestAccount activeAccount;
  final bool isLoading;

  const TestAccountState({
    required this.activeAccount,
    this.isLoading = false,
  });

  TestAccountState copyWith({
    TestAccount? activeAccount,
    bool? isLoading,
  }) {
    return TestAccountState(
      activeAccount: activeAccount ?? this.activeAccount,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  UserRole get role => activeAccount.role;
}

class TestAccountNotifier extends StateNotifier<TestAccountState> {
  final TestAccountRepository _repository;
  final Ref _ref;

  TestAccountNotifier(this._repository, this._ref)
      : super(TestAccountState(activeAccount: _repository.defaultAccount)) {
    loadActiveAccount();
  }

  Future<void> loadActiveAccount() async {
    state = state.copyWith(isLoading: true);
    final account = await _repository.getActiveTestAccount();
    state = TestAccountState(activeAccount: account, isLoading: false);
    _syncWithAuthNotifier(account);
  }

  Future<void> switchAccount(UserRole newRole) async {
    state = state.copyWith(isLoading: true);
    await _repository.setActiveTestAccount(newRole);
    final account = await _repository.getActiveTestAccount();
    state = TestAccountState(activeAccount: account, isLoading: false);
    _syncWithAuthNotifier(account);
    _ref.invalidate(dashboardViewModeProvider);
  }

  Future<void> resetToDefault() async {
    state = state.copyWith(isLoading: true);
    await _repository.resetToDefault();
    final account = _repository.defaultAccount;
    state = TestAccountState(activeAccount: account, isLoading: false);
    _syncWithAuthNotifier(account);
    _ref.invalidate(dashboardViewModeProvider);
  }

  void _syncWithAuthNotifier(TestAccount account) {
    // Sync the active test account with the authNotifier so current user is available globally
    final authNotifier = _ref.read(authNotifierProvider.notifier);
    authNotifier.state = AuthState.authenticated(account.user);
  }
}

final testAccountNotifierProvider =
    StateNotifierProvider<TestAccountNotifier, TestAccountState>((ref) {
  final repo = ref.watch(testAccountRepositoryProvider);
  return TestAccountNotifier(repo, ref);
});
