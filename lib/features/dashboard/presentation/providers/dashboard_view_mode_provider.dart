import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DashboardViewMode { myView, teamView }

final dashboardViewModeProvider = StateProvider<DashboardViewMode>((ref) => DashboardViewMode.teamView);
