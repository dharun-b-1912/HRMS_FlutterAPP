import 'package:hrms_app/features/team/domain/models/team_scope_model.dart';
import 'package:hrms_app/features/team/domain/repositories/team_scope_repository.dart';

class MockTeamScopeRepository implements TeamScopeRepository {
  @override
  Future<List<TeamScope>> getAvailableTeamScopes() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return const [
      TeamScope(id: 'team-eng-core', name: 'Engineering Core Team', memberCount: 8),
      TeamScope(id: 'team-eng-devops', name: 'DevOps & Infrastructure', memberCount: 5),
    ];
  }
}
