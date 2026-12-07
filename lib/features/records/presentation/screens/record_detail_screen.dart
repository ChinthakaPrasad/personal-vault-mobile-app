import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_vault/app/theme/app_colors.dart';
import 'package:personal_vault/app/theme/app_spacing.dart';
import 'package:personal_vault/app/theme/app_typography.dart';
import 'package:personal_vault/core/extensions/build_context_extensions.dart';
import 'package:personal_vault/core/providers/repository_providers.dart';
import 'package:personal_vault/features/records/domain/entities/attachment.dart';
import 'package:personal_vault/features/records/presentation/providers/record_provider.dart';
import 'package:personal_vault/features/authentication/services/clipboard_clear_service.dart';
import 'package:personal_vault/features/settings/presentation/providers/security_settings_provider.dart';

class RecordDetailScreen extends ConsumerStatefulWidget {
  const RecordDetailScreen({super.key, required this.recordId});

  final String recordId;

  @override
  ConsumerState<RecordDetailScreen> createState() =>
      _RecordDetailScreenState();
}

class _RecordDetailScreenState extends ConsumerState<RecordDetailScreen> {
  final Set<String> _revealedFields = {};

  Widget _buildAttachmentTile(BuildContext context, Attachment attachment) {
    final isDark = context.isDarkMode;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            attachment.isImage
                ? Icons.image_rounded
                : Icons.insert_drive_file_rounded,
            color: AppColors.primary,
            size: 20,
          ),
        ),
        title: Text(
          attachment.fileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(attachment.sizeDisplay),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline_rounded, size: 20),
          onPressed: () async {
            final repo = ref.read(attachmentRepositoryProvider);
            await repo.deleteAttachment(attachment.id);
            ref.invalidate(attachmentsProvider);
            if (mounted) {
              context.showSnackBar('Attachment deleted');
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final repo = ref.watch(recordRepositoryProvider);
    final fieldsAsync = ref.watch(recordFieldsProvider(widget.recordId));

    return Scaffold(
      appBar: AppBar(
        title: FutureBuilder(
          future: repo.getRecordsInFolder('').then((_) => null),
          builder: (context, _) {
            return const Text('Record');
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.star_outline_rounded),
            onPressed: () async {
              await repo.toggleFavorite(widget.recordId, true);
              ref.invalidate(favoriteRecordsProvider);
              ref.invalidate(favoriteCountProvider);
              if (mounted) {
                context.showSnackBar('Added to favorites');
              }
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'delete') {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete Record?'),
                    content: const Text(
                        'This record will be moved to trash.'),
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
                  await repo.deleteRecord(widget.recordId);
                  ref.invalidate(recordsInFolderProvider);
                  ref.invalidate(recordCountProvider);
                  ref.invalidate(recentRecordsProvider);
                  ref.invalidate(favoriteRecordsProvider);
                  ref.invalidate(favoriteCountProvider);
                  if (mounted) context.pop();
                }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded,
                        color: AppColors.error),
                    SizedBox(width: 8),
                    Text('Delete'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: fieldsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (fields) {
          final attachmentsAsync =
              ref.watch(attachmentsProvider(widget.recordId));

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            children: [
              if (fields.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Center(
                    child: Text(
                      'No fields',
                      style: AppTypography.bodyMedium.copyWith(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ),
                )
              else
                ...fields.map((field) {
                  final isRevealed = _revealedFields.contains(field.id);
                  final displayValue = field.displayValue ?? '';
                  final maskedValue = field.isSecret && !isRevealed
                      ? '••••••••••••'
                      : displayValue;

                  return Padding(
                    padding:
                        const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              field.label,
                              style: AppTypography.labelMedium.copyWith(
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    maskedValue,
                                    style: AppTypography.bodyLarge.copyWith(
                                      fontFamily: field.isSecret
                                          ? 'monospace'
                                          : null,
                                      color:
                                          context.colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                if (field.isSecret)
                                  IconButton(
                                    icon: Icon(
                                      isRevealed
                                          ? Icons.visibility_off_rounded
                                          : Icons.visibility_rounded,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        if (isRevealed) {
                                          _revealedFields.remove(field.id);
                                        } else {
                                          _revealedFields.add(field.id);
                                        }
                                      });
                                    },
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.copy_rounded,
                                      size: 20),
                                  onPressed: () {
                                    Clipboard.setData(
                                        ClipboardData(text: displayValue));
                                    final clearSec = ref.read(
                                            securitySettingsProvider)
                                        ?.clipboardClearSeconds ?? 30;
                                    if (clearSec > 0) {
                                      ClipboardClearService.scheduleClean(
                                          clearSec);
                                    }
                                    context.showSnackBar(
                                        'Copied to clipboard');
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

              // Attachments section
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Attachments',
                    style: AppTypography.titleMedium.copyWith(
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.attach_file_rounded, size: 18),
                    label: const Text('Add'),
                    onPressed: () {
                      context.showSnackBar(
                          'File picker available on mobile devices');
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              attachmentsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2)),
                ),
                error: (e, _) => Text('Error loading attachments: $e'),
                data: (attachments) {
                  if (attachments.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceVariant.withOpacity(0.2)
                            : AppColors.lightSurfaceVariant
                                .withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          'No attachments',
                          style: AppTypography.bodyMedium.copyWith(
                            color: isDark
                                ? AppColors.darkTextTertiary
                                : AppColors.lightTextTertiary,
                          ),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: attachments
                        .map((a) => _buildAttachmentTile(context, a))
                        .toList(),
                  );
                },
              ),

              const SizedBox(height: AppSpacing.giant),
            ],
          );
        },
      ),
    );
  }
}
