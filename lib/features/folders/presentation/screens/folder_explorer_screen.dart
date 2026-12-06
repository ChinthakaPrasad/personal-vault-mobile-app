import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_vault/app/router/route_names.dart';
import 'package:personal_vault/app/theme/app_colors.dart';
import 'package:personal_vault/app/theme/app_spacing.dart';
import 'package:personal_vault/app/theme/app_typography.dart';
import 'package:personal_vault/core/extensions/build_context_extensions.dart';
import 'package:personal_vault/core/providers/repository_providers.dart';
import 'package:personal_vault/features/folders/data/repositories/folder_repository.dart';
import 'package:personal_vault/features/folders/presentation/providers/folder_provider.dart';
import 'package:personal_vault/features/records/presentation/providers/record_provider.dart';
import 'package:personal_vault/features/vault/presentation/providers/vault_state_provider.dart';

class FolderExplorerScreen extends ConsumerWidget {
  final String folderId;

  const FolderExplorerScreen({super.key, required this.folderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final vaultId = ref.watch(vaultStateProvider).vaultId ?? '';

    final subfolders = ref.watch(
        foldersProvider((vaultId: vaultId, parentId: folderId)));
    final records = ref.watch(recordsInFolderProvider(folderId));

    final folderRepo = ref.watch(folderRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: FutureBuilder(
          future: folderRepo.getFolderById(folderId),
          builder: (context, snapshot) {
            return Text(snapshot.data?.name ?? 'Folder');
          },
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'rename') {
                await _showRenameDialog(context, ref, folderRepo, folderId);
              } else if (value == 'move') {
                await _showMoveDialog(
                    context, ref, folderRepo, folderId, vaultId);
              } else if (value == 'delete') {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete Folder?'),
                    content: const Text(
                        'This folder and its contents will be moved to trash.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: TextButton.styleFrom(
                            foregroundColor: AppColors.error),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await folderRepo.deleteFolder(folderId);
                  ref.invalidate(folderCountProvider);
                  ref.invalidate(foldersProvider);
                  if (context.mounted) context.pop();
                }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'rename',
                child: Row(
                  children: [
                    Icon(Icons.edit_rounded),
                    SizedBox(width: 8),
                    Text('Rename'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'move',
                child: Row(
                  children: [
                    Icon(Icons.drive_file_move_rounded),
                    SizedBox(width: 8),
                    Text('Move'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded, color: AppColors.error),
                    SizedBox(width: 8),
                    Text('Delete Folder'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
          ),
          children: [
            const SizedBox(height: AppSpacing.md),

            // Subfolders
            if (subfolders.valueOrNull?.isNotEmpty ?? false) ...[
              Text(
                'Subfolders',
                style: AppTypography.labelLarge.copyWith(
                  color: context.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ...subfolders.valueOrNull!.map(
                (folder) => Card(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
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
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      context.go(
                        '${RouteNames.dashboard}/folder/${folder.id}',
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            // Records
            Text(
              'Records',
              style: AppTypography.labelLarge.copyWith(
                color: context.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            if (records.valueOrNull?.isEmpty ?? true)
              Container(
                padding: const EdgeInsets.all(AppSpacing.xxxl),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceVariant.withOpacity(0.2)
                      : AppColors.lightSurfaceVariant.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.note_add_rounded,
                      size: 40,
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.lightTextTertiary,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'No records in this folder',
                      style: AppTypography.titleMedium.copyWith(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...records.valueOrNull!.map(
                (record) => Card(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.article_rounded,
                        color: AppColors.primary,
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
                ),
              ),

            const SizedBox(height: AppSpacing.giant),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.go(
            '${RouteNames.dashboard}/create-record/$folderId',
          );
        },
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Future<void> _showRenameDialog(
    BuildContext context,
    WidgetRef ref,
    FolderRepository folderRepo,
    String folderId,
  ) async {
    final folder = await folderRepo.getFolderById(folderId);
    if (folder == null || !context.mounted) return;

    final controller = TextEditingController(text: folder.name);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename Folder'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Folder name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Rename'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty && context.mounted) {
      await folderRepo.renameFolder(id: folderId, name: result);
      ref.invalidate(foldersProvider);
      if (context.mounted) {
        context.showSnackBar('Folder renamed');
      }
    }
  }

  Future<void> _showMoveDialog(
    BuildContext context,
    WidgetRef ref,
    FolderRepository folderRepo,
    String folderId,
    String vaultId,
  ) async {
    final allFolders = await folderRepo.getAllFolders(vaultId);
    final eligible = allFolders.where((f) => f.id != folderId).toList();

    if (!context.mounted) return;

    final selected = await showDialog<String?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Move to Folder'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                leading: const Icon(Icons.home_rounded),
                title: const Text('Root (no parent)'),
                onTap: () => Navigator.pop(ctx, '__root__'),
              ),
              ...eligible.map(
                (f) => ListTile(
                  leading: Icon(
                    Icons.folder_rounded,
                    color: Color(
                        int.parse(f.color.replaceFirst('#', '0xFF'))),
                  ),
                  title: Text(f.name),
                  onTap: () => Navigator.pop(ctx, f.id),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (selected != null && context.mounted) {
      final newParent = selected == '__root__' ? null : selected;
      await folderRepo.moveFolder(folderId, newParent);
      ref.invalidate(folderCountProvider);
      ref.invalidate(foldersProvider);
      if (context.mounted) {
        context.showSnackBar('Folder moved');
        context.pop();
      }
    }
  }
}
