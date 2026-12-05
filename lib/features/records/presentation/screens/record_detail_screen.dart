import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_vault/app/theme/app_colors.dart';
import 'package:personal_vault/app/theme/app_spacing.dart';
import 'package:personal_vault/app/theme/app_typography.dart';
import 'package:personal_vault/core/extensions/build_context_extensions.dart';
import 'package:personal_vault/core/providers/repository_providers.dart';
import 'package:personal_vault/features/records/presentation/providers/record_provider.dart';

class RecordDetailScreen extends ConsumerStatefulWidget {
  const RecordDetailScreen({super.key, required this.recordId});

  final String recordId;

  @override
  ConsumerState<RecordDetailScreen> createState() =>
      _RecordDetailScreenState();
}

class _RecordDetailScreenState extends ConsumerState<RecordDetailScreen> {
  final Set<String> _revealedFields = {};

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
          if (fields.isEmpty) {
            return Center(
              child: Text(
                'No fields',
                style: AppTypography.bodyMedium.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            itemCount: fields.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final field = fields[index];
              final isRevealed = _revealedFields.contains(field.id);
              final displayValue = field.displayValue ?? '';
              final maskedValue = field.isSecret && !isRevealed
                  ? '••••••••••••'
                  : displayValue;

              return Card(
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
                                fontFamily:
                                    field.isSecret ? 'monospace' : null,
                                color: context.colorScheme.onSurface,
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
                            icon: const Icon(Icons.copy_rounded, size: 20),
                            onPressed: () {
                              Clipboard.setData(
                                  ClipboardData(text: displayValue));
                              context.showSnackBar('Copied to clipboard');
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
