import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/features/team/domain/models/team_scope_model.dart';
import 'package:hrms_app/features/team/domain/repositories/team_scope_repository.dart';
import 'package:hrms_app/features/team/data/repositories/mock_team_scope_repository.dart';

final teamScopeRepositoryProvider = Provider<TeamScopeRepository>((ref) {
  return MockTeamScopeRepository();
});

final availableTeamScopesProvider = FutureProvider<List<TeamScope>>((ref) async {
  final repo = ref.watch(teamScopeRepositoryProvider);
  return await repo.getAvailableTeamScopes();
});

final activeTeamScopeProvider = StateProvider<TeamScope?>((ref) {
  final scopesAsync = ref.watch(availableTeamScopesProvider);
  return scopesAsync.whenOrNull(
    data: (scopes) => scopes.isNotEmpty ? scopes.first : null,
  );
});
