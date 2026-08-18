import '../models/team_scope_model.dart';

abstract class TeamScopeRepository {
  Future<List<TeamScope>> getAvailableTeamScopes();
}
