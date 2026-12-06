import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_vault/app/theme/app_colors.dart';
import 'package:personal_vault/app/theme/app_spacing.dart';
import 'package:personal_vault/app/theme/app_typography.dart';
import 'package:personal_vault/core/extensions/build_context_extensions.dart';
import 'package:personal_vault/core/providers/repository_providers.dart';
import 'package:personal_vault/core/utilities/validators.dart';
import 'package:personal_vault/shared/widgets/gradient_button.dart';
import 'package:personal_vault/features/folders/presentation/providers/folder_provider.dart';
import 'package:personal_vault/features/vault/presentation/providers/vault_state_provider.dart';

class CreateFolderScreen extends ConsumerStatefulWidget {
  final String? parentId;

  const CreateFolderScreen({super.key, this.parentId});

  @override
  ConsumerState<CreateFolderScreen> createState() =>
      _CreateFolderScreenState();
}

class _CreateFolderScreenState extends ConsumerState<CreateFolderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isCreating = false;
  String _selectedColor = '#4F46E5';
  String _selectedIcon = 'folder';

  static const _colorOptions = [
    '#4F46E5', '#06B6D4', '#10B981', '#F59E0B',
    '#EF4444', '#8B5CF6', '#EC4899', '#6366F1',
  ];

  static const _iconOptions = [
    'folder', 'work', 'home', 'finance',
    'health', 'travel', 'education', 'social',
  ];

  static IconData _getIconData(String name) {
    switch (name) {
      case 'work': return Icons.work_rounded;
      case 'home': return Icons.home_rounded;
      case 'finance': return Icons.account_balance_rounded;
      case 'health': return Icons.favorite_rounded;
      case 'travel': return Icons.flight_rounded;
      case 'education': return Icons.school_rounded;
      case 'social': return Icons.people_rounded;
      default: return Icons.folder_rounded;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _onCreate() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_isCreating) return;

    final vaultId = ref.read(vaultStateProvider).vaultId;
    if (vaultId == null) return;

    setState(() => _isCreating = true);
    try {
      final repo = ref.read(folderRepositoryProvider);
      await repo.createFolder(
        vaultId: vaultId,
        parentId: widget.parentId,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        icon: _selectedIcon,
        color: _selectedColor,
      );

      if (mounted) {
        ref.invalidate(folderCountProvider);
        ref.invalidate(foldersProvider);
        context.showSnackBar('Folder created');
        context.pop();
      }
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Folder'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.xl),

                // Name
                Text(
                  'Folder Name',
                  style: AppTypography.labelLarge.copyWith(
                    color: context.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _nameController,
                  autofocus: true,
                  validator: Validators.folderName,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Work, Personal, Finance',
                    prefixIcon: Icon(Icons.folder_rounded),
                  ),
                ),

                const SizedBox(height: AppSpacing.xl),

                // Description
                Text(
                  'Description (optional)',
                  style: AppTypography.labelLarge.copyWith(
                    color: context.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'What will this folder contain?',
                    prefixIcon: Icon(Icons.description_rounded),
                  ),
                ),

                const SizedBox(height: AppSpacing.xl),

                // Icon picker
                Text(
                  'Icon',
                  style: AppTypography.labelLarge.copyWith(
                    color: context.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: _iconOptions.map((icon) {
                    final isSelected = icon == _selectedIcon;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedIcon = icon),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary.withOpacity(0.15)
                              : context.colorScheme.surfaceContainerHighest
                                  .withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          _getIconData(icon),
                          color: isSelected
                              ? AppColors.primary
                              : context.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: AppSpacing.xl),

                // Color picker
                Text(
                  'Color',
                  style: AppTypography.labelLarge.copyWith(
                    color: context.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: _colorOptions.map((hex) {
                    final color = Color(
                      int.parse(hex.replaceFirst('#', '0xFF')),
                    );
                    final isSelected = hex == _selectedColor;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = hex),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Colors.white : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: color.withOpacity(0.4),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 20,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: AppSpacing.sectionGap),

                GradientButton(
                  text: _isCreating ? 'Creating...' : 'Create Folder',
                  icon: Icons.create_new_folder_rounded,
                  isLoading: _isCreating,
                  onPressed: _isCreating ? null : _onCreate,
                ),

                const SizedBox(height: AppSpacing.xxxl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
