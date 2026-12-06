import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_vault/app/theme/app_colors.dart';
import 'package:personal_vault/app/theme/app_spacing.dart';
import 'package:personal_vault/app/theme/app_typography.dart';
import 'package:personal_vault/core/extensions/build_context_extensions.dart';
import 'package:personal_vault/core/providers/repository_providers.dart';
import 'package:personal_vault/features/records/domain/entities/record_field.dart';
import 'package:personal_vault/features/records/domain/entities/record_type.dart';
import 'package:personal_vault/features/records/presentation/providers/record_provider.dart';
import 'package:personal_vault/shared/widgets/gradient_button.dart';

class CreateRecordScreen extends ConsumerStatefulWidget {
  final String folderId;

  const CreateRecordScreen({super.key, required this.folderId});

  @override
  ConsumerState<CreateRecordScreen> createState() =>
      _CreateRecordScreenState();
}

class _CreateRecordScreenState extends ConsumerState<CreateRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _urlController = TextEditingController();

  RecordType _selectedType = RecordType.login;
  bool _isCreating = false;

  final List<_FieldEntry> _fieldEntries = [];

  @override
  void initState() {
    super.initState();
    _populateFieldsForType(_selectedType);
  }

  void _populateFieldsForType(RecordType type) {
    _fieldEntries.clear();
    for (final f in type.fields) {
      _fieldEntries.add(_FieldEntry(
        label: f.label,
        fieldType: f.type,
        isSecret: f.isSecret,
        controller: TextEditingController(),
      ));
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _titleController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _urlController.dispose();
    for (final e in _fieldEntries) {
      if (e.isSecret) e.controller.clear();
      e.controller.dispose();
    }
    super.dispose();
  }

  Future<void> _onCreate() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_isCreating) return;

    setState(() => _isCreating = true);
    try {
      final repo = ref.read(recordRepositoryProvider);
      await repo.createRecord(
        folderId: widget.folderId,
        type: _selectedType.value,
        title: _titleController.text.trim(),
        username: _usernameController.text.trim().isEmpty
            ? null
            : _usernameController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        url: _urlController.text.trim().isEmpty
            ? null
            : _urlController.text.trim(),
        fields: _fieldEntries.map((e) => (
              label: e.label,
              fieldType: e.fieldType.name,
              isSecret: e.isSecret,
              value: e.controller.text.isEmpty ? null : e.controller.text,
            )).toList(),
      );

      if (mounted) {
        ref.invalidate(recordsInFolderProvider);
        ref.invalidate(recordCountProvider);
        ref.invalidate(recentRecordsProvider);
        context.showSnackBar('Record created');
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
        title: const Text('New Record'),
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

                // Record type selector
                Text(
                  'Record Type',
                  style: AppTypography.labelLarge.copyWith(
                    color: context.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: RecordType.values.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final type = RecordType.values[index];
                      final isSelected = type == _selectedType;
                      return ChoiceChip(
                        label: Text(type.label),
                        avatar: Icon(type.icon, size: 18),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _selectedType = type);
                            _populateFieldsForType(type);
                          }
                        },
                        selectedColor: AppColors.primary.withOpacity(0.15),
                        labelStyle: AppTypography.labelMedium.copyWith(
                          color: isSelected
                              ? AppColors.primary
                              : context.colorScheme.onSurface,
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: AppSpacing.xl),

                // Title
                Text(
                  'Title',
                  style: AppTypography.labelLarge.copyWith(
                    color: context.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _titleController,
                  autofocus: true,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Title is required';
                    }
                    if (v.length > 200) return 'Title too long';
                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: 'e.g. GitHub, Gmail, AWS Console',
                    prefixIcon: Icon(_selectedType.icon),
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // Optional metadata fields
                if (_selectedType != RecordType.note &&
                    _selectedType != RecordType.custom) ...[
                  TextFormField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      hintText: 'Username (optional)',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'Email (optional)',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _urlController,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      hintText: 'URL (optional)',
                      prefixIcon: Icon(Icons.link_rounded),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],

                // Dynamic fields
                if (_fieldEntries.isNotEmpty) ...[
                  Text(
                    'Fields',
                    style: AppTypography.labelLarge.copyWith(
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ..._fieldEntries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: _buildFieldInput(entry),
                    );
                  }),
                ],

                const SizedBox(height: AppSpacing.sectionGap),

                GradientButton(
                  text: _isCreating ? 'Saving...' : 'Save Record',
                  icon: Icons.save_rounded,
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

  Widget _buildFieldInput(_FieldEntry entry) {
    final isPassword = entry.isSecret;
    return StatefulBuilder(
      builder: (context, setFieldState) {
        return TextFormField(
          controller: entry.controller,
          obscureText: isPassword && !entry.isVisible,
          maxLines: entry.fieldType == FieldType.text && !isPassword ? 2 : 1,
          keyboardType: _keyboardType(entry.fieldType),
          decoration: InputDecoration(
            labelText: entry.label,
            prefixIcon: Icon(
              isPassword ? Icons.lock_outline_rounded : _fieldIcon(entry.fieldType),
            ),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      entry.isVisible
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded,
                    ),
                    onPressed: () {
                      setFieldState(() => entry.isVisible = !entry.isVisible);
                    },
                  )
                : null,
          ),
        );
      },
    );
  }

  TextInputType _keyboardType(FieldType type) {
    switch (type) {
      case FieldType.email:
        return TextInputType.emailAddress;
      case FieldType.url:
        return TextInputType.url;
      case FieldType.number:
        return TextInputType.number;
      default:
        return TextInputType.text;
    }
  }

  IconData _fieldIcon(FieldType type) {
    switch (type) {
      case FieldType.email:
        return Icons.email_outlined;
      case FieldType.url:
        return Icons.link_rounded;
      case FieldType.number:
        return Icons.numbers_rounded;
      case FieldType.date:
        return Icons.calendar_today_rounded;
      case FieldType.toggle:
        return Icons.toggle_on_rounded;
      default:
        return Icons.text_fields_rounded;
    }
  }
}

class _FieldEntry {
  final String label;
  final FieldType fieldType;
  final bool isSecret;
  final TextEditingController controller;
  bool isVisible;

  _FieldEntry({
    required this.label,
    required this.fieldType,
    required this.isSecret,
    required this.controller,
    this.isVisible = false,
  });
}
