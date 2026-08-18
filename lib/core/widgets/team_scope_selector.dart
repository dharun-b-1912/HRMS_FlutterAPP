import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_radius.dart';
import 'package:hrms_app/features/team/domain/models/team_scope_model.dart';
import 'package:hrms_app/features/team/presentation/providers/team_scope_provider.dart';

class TeamScopeSelector extends ConsumerWidget {
  const TeamScopeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scopesAsync = ref.watch(availableTeamScopesProvider);
    final activeScope = ref.watch(activeTeamScopeProvider);

    return scopesAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (err, stack) => const SizedBox.shrink(),
      data: (scopes) {
        if (scopes.length <= 1) return const SizedBox.shrink();

        final current = activeScope ?? scopes.first;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: AppRadius.borderPill,
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<TeamScope>(
              value: current,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary, size: 18),
              dropdownColor: AppColors.surfaceWhite,
              isDense: true,
              items: scopes.map((scope) {
                return DropdownMenuItem<TeamScope>(
                  value: scope,
                  child: Text(
                    '${scope.name} (${scope.memberCount} members)',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (newScope) {
                if (newScope != null) {
                  ref.read(activeTeamScopeProvider.notifier).state = newScope;
                }
              },
            ),
          ),
        );
      },
    );
  }
}
