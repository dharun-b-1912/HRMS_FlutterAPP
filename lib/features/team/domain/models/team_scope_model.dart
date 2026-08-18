class TeamScope {
  final String id;
  final String name;
  final int memberCount;

  const TeamScope({
    required this.id,
    required this.name,
    required this.memberCount,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeamScope && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
