import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_vault/app/router/route_names.dart';
import 'package:personal_vault/app/theme/app_colors.dart';
import 'package:personal_vault/app/theme/app_spacing.dart';
import 'package:personal_vault/app/theme/app_typography.dart';
import 'package:personal_vault/core/extensions/build_context_extensions.dart';
import 'package:personal_vault/features/records/presentation/providers/record_provider.dart';
import 'package:personal_vault/features/vault/presentation/providers/vault_state_provider.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final vaultId = ref.watch(vaultStateProvider).vaultId;

    if (vaultId == null) {
      return const Scaffold(
        body: Center(child: Text('No vault')),
      );
    }

    final favorites = ref.watch(favoriteRecordsProvider(vaultId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
      ),
      body: favorites.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (records) {
          if (records.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.star_outline_rounded,
                    size: 64,
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.lightTextTertiary,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'No favorites yet',
                    style: AppTypography.titleMedium.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Star records to find them quickly here',
                    style: AppTypography.bodySmall.copyWith(
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.lightTextTertiary,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            itemCount: records.length,
            itemBuilder: (context, index) {
              final record = records[index];
              return Card(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _recordTypeIcon(record.type),
                      color: AppColors.warning,
                      size: 20,
                    ),
                  ),
                  title: Text(record.title),
                  subtitle: Text(
                    record.username ?? record.email ?? record.type,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    context.go(
                      '${RouteNames.dashboard}/record/${record.id}',
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  IconData _recordTypeIcon(String type) {
    switch (type) {
      case 'login': return Icons.language_rounded;
      case 'socialMedia': return Icons.people_rounded;
      case 'apiKey': return Icons.key_rounded;
      case 'creditCard': return Icons.credit_card_rounded;
      case 'note': return Icons.note_rounded;
      case 'identity': return Icons.person_rounded;
      case 'wifi': return Icons.wifi_rounded;
      default: return Icons.edit_note_rounded;
    }
  }
}
