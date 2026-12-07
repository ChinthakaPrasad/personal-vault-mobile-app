import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_vault/app/router/route_names.dart';
import 'package:personal_vault/app/theme/app_colors.dart';
import 'package:personal_vault/app/theme/app_spacing.dart';
import 'package:personal_vault/app/theme/app_typography.dart';
import 'package:personal_vault/core/constants/app_constants.dart';
import 'package:personal_vault/core/extensions/build_context_extensions.dart';
import 'package:personal_vault/features/vault/presentation/providers/vault_state_provider.dart';
import 'package:personal_vault/features/folders/presentation/providers/folder_provider.dart';
import 'package:personal_vault/features/records/presentation/providers/record_provider.dart';
import 'package:personal_vault/features/vault/presentation/widgets/dashboard_stat_card.dart';
import 'package:personal_vault/features/vault/presentation/widgets/quick_action_button.dart';
import 'package:personal_vault/features/vault/presentation/widgets/recent_record_tile.dart';

class VaultDashboardScreen extends ConsumerWidget {
  const VaultDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final vaultState = ref.watch(vaultStateProvider);
    final vaultId = vaultState.vaultId;

    final folderCount = vaultId != null
        ? ref.watch(folderCountProvider(vaultId))
        : null;
    final recordCount = vaultId != null
        ? ref.watch(recordCountProvider(vaultId))
        : null;
    final favoriteCount = vaultId != null
        ? ref.watch(favoriteCountProvider(vaultId))
        : null;
    final recentRecords = vaultId != null
        ? ref.watch(recentRecordsProvider(vaultId))
        : null;
    final favorites = vaultId != null
        ? ref.watch(favoriteRecordsProvider(vaultId))
        : null;
    final rootFolders = vaultId != null
        ? ref.watch(foldersProvider((vaultId: vaultId, parentId: null)))
        : null;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              automaticallyImplyLeading: false,
              title: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.shield_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    AppConstants.appName,
                    style: AppTypography.headlineMedium.copyWith(
                      color: context.colorScheme.onSurface,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.search_rounded),
                  onPressed: () =>
                      context.go('${RouteNames.dashboard}/search'),
                ),
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () =>
                      context.go('${RouteNames.dashboard}/settings'),
                ),
                IconButton(
                  icon: const Icon(Icons.lock_outline_rounded),
                  tooltip: 'Lock vault',
                  onPressed: () {
                    ref.read(vaultStateProvider.notifier).lock();
                    context.go(RouteNames.lock);
                  },
                ),
              ],
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: AppSpacing.lg),

                  // Stats row
                  Row(
                    children: [
                      Expanded(
                        child: DashboardStatCard(
                          icon: Icons.folder_rounded,
                          label: 'Folders',
                          value: folderCount?.valueOrNull?.toString() ?? '0',
                          color: AppColors.primary,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: DashboardStatCard(
                          icon: Icons.article_rounded,
                          label: 'Records',
                          value: recordCount?.valueOrNull?.toString() ?? '0',
                          color: AppColors.accent,
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: DashboardStatCard(
                          icon: Icons.star_rounded,
                          label: 'Favorites',
                          value:
                              favoriteCount?.valueOrNull?.toString() ?? '0',
                          color: AppColors.warning,
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.sectionGap),

                  // Quick Actions
                  Text(
                    'Quick Actions',
                    style: AppTypography.titleLarge.copyWith(
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: QuickActionButton(
                          icon: Icons.create_new_folder_rounded,
                          label: 'New Folder',
                          onTap: () {
                            context.go(
                                '${RouteNames.dashboard}/create-folder');
                          },
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: QuickActionButton(
                          icon: Icons.note_add_rounded,
                          label: 'New Record',
                          onTap: () {
                            _showFolderPicker(context, ref, vaultId);
                          },
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: QuickActionButton(
                          icon: Icons.password_rounded,
                          label: 'Generator',
                          onTap: () {
                            context.go(
                                '${RouteNames.dashboard}/generator');
                          },
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.sectionGap),

                  // Folders section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Folders',
                        style: AppTypography.titleLarge.copyWith(
                          color: context.colorScheme.onSurface,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          context.go(
                              '${RouteNames.dashboard}/create-folder');
                        },
                        child: const Text('+ New'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  if (rootFolders?.valueOrNull?.isEmpty ?? true)
                    _EmptyState(
                      isDark: isDark,
                      icon: Icons.folder_open_rounded,
                      message: 'No folders yet',
                      subtitle: 'Create folders to organize your records',
                    )
                  else
                    ...rootFolders!.valueOrNull!.map(
                      (folder) => Card(
                        margin:
                            const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Color(int.parse(
                                folder.color.replaceFirst('#', '0xFF'),
                              )).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.folder_rounded,
                              color: Color(int.parse(
                                folder.color.replaceFirst('#', '0xFF'),
                              )),
                            ),
                          ),
                          title: Text(folder.name),
                          subtitle: folder.description != null
                              ? Text(folder.description!)
                              : null,
                          trailing:
                              const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            context.go(
                              '${RouteNames.dashboard}/folder/${folder.id}',
                            );
                          },
                        ),
                      ),
                    ),

                  const SizedBox(height: AppSpacing.sectionGap),

                  // Recent Records
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Records',
                        style: AppTypography.titleLarge.copyWith(
                          color: context.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  if (recentRecords?.valueOrNull?.isEmpty ?? true)
                    _EmptyState(isDark: isDark)
                  else
                    ...recentRecords!.valueOrNull!.map(
                      (record) => Card(
                        margin:
                            const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              _recordTypeIcon(record.type),
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          title: Text(record.title),
                          subtitle: Text(
                            record.username ?? record.email ?? record.type,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (record.isFavorite)
                                Icon(
                                  Icons.star_rounded,
                                  color: AppColors.warning,
                                  size: 18,
                                ),
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                          onTap: () {
                            context.go(
                              '${RouteNames.dashboard}/record/${record.id}',
                            );
                          },
                        ),
                      ),
                    ),

                  const SizedBox(height: AppSpacing.giant),
                ]),
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSheet(context, ref, vaultId),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  void _showAddSheet(BuildContext context, WidgetRef ref, String? vaultId) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.create_new_folder_rounded),
              title: const Text('New Folder'),
              onTap: () {
                Navigator.pop(ctx);
                context.go('${RouteNames.dashboard}/create-folder');
              },
            ),
            ListTile(
              leading: const Icon(Icons.note_add_rounded),
              title: const Text('New Record'),
              onTap: () {
                Navigator.pop(ctx);
                _showFolderPicker(context, ref, vaultId);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showFolderPicker(
      BuildContext context, WidgetRef ref, String? vaultId) {
    if (vaultId == null) return;
    final folders =
        ref.read(foldersProvider((vaultId: vaultId, parentId: null)));
    final folderList = folders.valueOrNull ?? [];

    if (folderList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Create a folder first to add records'),
        ),
      );
      return;
    }

    if (folderList.length == 1) {
      context.go(
        '${RouteNames.dashboard}/create-record/${folderList.first.id}',
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'Select Folder',
                style: AppTypography.headlineSmall,
              ),
            ),
            ...folderList.map(
              (f) => ListTile(
                leading: const Icon(Icons.folder_rounded),
                title: Text(f.name),
                onTap: () {
                  Navigator.pop(ctx);
                  context.go(
                    '${RouteNames.dashboard}/create-record/${f.id}',
                  );
                },
              ),
            ),
          ],
        ),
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.isDark,
    this.icon = Icons.inbox_rounded,
    this.message = 'No records yet',
    this.subtitle = 'Create your first record to get started',
  });

  final bool isDark;
  final IconData icon;
  final String message;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.xxxl,
        horizontal: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceVariant.withOpacity(0.2)
            : AppColors.lightSurfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.darkDivider.withOpacity(0.2)
              : AppColors.lightDivider,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 40,
            color: isDark
                ? AppColors.darkTextTertiary
                : AppColors.lightTextTertiary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            message,
            style: AppTypography.titleMedium.copyWith(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            style: AppTypography.bodySmall.copyWith(
              color: isDark
                  ? AppColors.darkTextTertiary
                  : AppColors.lightTextTertiary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
