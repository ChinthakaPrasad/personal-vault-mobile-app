import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_vault/app/theme/app_colors.dart';
import 'package:personal_vault/app/theme/app_spacing.dart';
import 'package:personal_vault/app/theme/app_typography.dart';
import 'package:personal_vault/core/extensions/build_context_extensions.dart';
import 'package:personal_vault/features/backup/domain/backup_data.dart';
import 'package:personal_vault/features/backup/domain/backup_service.dart';
import 'package:personal_vault/features/backup/presentation/providers/backup_provider.dart';
import 'package:personal_vault/features/vault/presentation/providers/vault_state_provider.dart';
import 'package:personal_vault/shared/widgets/gradient_button.dart';
import 'dart:typed_data';

class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isProcessing = false;
  String? _error;

  String? _selectedFileName;
  Uint8List? _selectedFileBytes;
  VaultBackup? _decryptedBackup;
  ImportResult? _importResult;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Import Backup',
          style: AppTypography.headlineMedium.copyWith(
            color: context.colorScheme.onSurface,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
          vertical: AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_importResult != null)
              _buildSuccessView(isDark)
            else if (_decryptedBackup != null)
              _buildPreviewView(isDark)
            else
              _buildPickerView(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildPickerView(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.accent.withOpacity(0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.accent.withOpacity(0.2),
            ),
          ),
          child: Column(
            children: [
              Icon(Icons.restore_rounded, size: 48, color: AppColors.accent),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Restore from Backup',
                style: AppTypography.titleLarge.copyWith(
                  color: context.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Select a .pvault backup file and enter the password '
                'used when the backup was created.',
                style: AppTypography.bodyMedium.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),

        // File picker
        GestureDetector(
          onTap: _isProcessing ? null : _pickFile,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceVariant
                  : AppColors.lightSurfaceVariant,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _selectedFileName != null
                    ? AppColors.primary
                    : (isDark
                        ? AppColors.darkDivider
                        : AppColors.lightDivider),
                width: _selectedFileName != null ? 2 : 1,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  _selectedFileName != null
                      ? Icons.check_circle_rounded
                      : Icons.upload_file_rounded,
                  size: 36,
                  color: _selectedFileName != null
                      ? AppColors.success
                      : (isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.lightTextTertiary),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _selectedFileName ?? 'Tap to select backup file',
                  style: AppTypography.bodyMedium.copyWith(
                    color: _selectedFileName != null
                        ? context.colorScheme.onSurface
                        : (isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary),
                    fontWeight: _selectedFileName != null
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (_selectedFileBytes != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${(_selectedFileBytes!.length / 1024).toStringAsFixed(1)} KB',
                    style: AppTypography.bodySmall.copyWith(
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.lightTextTertiary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        Text(
          'Backup Password',
          style: AppTypography.titleMedium.copyWith(
            color: context.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            labelText: 'Password',
            hintText: 'Enter the backup password',
            prefixIcon: const Icon(Icons.lock_outline_rounded),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
          onChanged: (_) => _clearError(),
        ),

        if (_error != null) ...[
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline_rounded,
                    color: AppColors.error, size: 20),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    _error!,
                    style: AppTypography.bodySmall
                        .copyWith(color: AppColors.error),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: AppSpacing.sectionGap),

        GradientButton(
          text: _isProcessing ? 'Decrypting...' : 'Decrypt Backup',
          icon: _isProcessing
              ? Icons.hourglass_top_rounded
              : Icons.lock_open_rounded,
          onPressed: (_isProcessing || _selectedFileBytes == null)
              ? null
              : _doDecrypt,
        ),
      ],
    );
  }

  Widget _buildPreviewView(bool isDark) {
    final backup = _decryptedBackup!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.success.withOpacity(0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.success.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Icon(Icons.check_circle_rounded,
                  size: 48, color: AppColors.success),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Backup Decrypted',
                style: AppTypography.titleLarge.copyWith(
                  color: context.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Review the contents below and tap Import to restore.',
                style: AppTypography.bodyMedium.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        _InfoRow(label: 'Vault name', value: backup.vaultName, isDark: isDark),
        _InfoRow(
          label: 'Created',
          value: _formatDate(backup.createdAt),
          isDark: isDark,
        ),
        _InfoRow(
          label: 'Folders',
          value: backup.folders.length.toString(),
          isDark: isDark,
        ),
        _InfoRow(
          label: 'Records',
          value: backup.records.length.toString(),
          isDark: isDark,
        ),
        _InfoRow(
          label: 'Attachments',
          value: backup.attachments.length.toString(),
          isDark: isDark,
        ),

        if (_error != null) ...[
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _error!,
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
        ],

        const SizedBox(height: AppSpacing.sectionGap),

        GradientButton(
          text: _isProcessing ? 'Importing...' : 'Import Backup',
          icon: _isProcessing
              ? Icons.hourglass_top_rounded
              : Icons.restore_rounded,
          onPressed: _isProcessing ? null : _doImport,
        ),

        const SizedBox(height: AppSpacing.md),

        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _isProcessing
                ? null
                : () => setState(() {
                      _decryptedBackup = null;
                      _error = null;
                    }),
            child: const Text('Cancel'),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessView(bool isDark) {
    final result = _importResult!;
    return Column(
      children: [
        const SizedBox(height: AppSpacing.xxxl),
        Icon(Icons.check_circle_rounded, size: 72, color: AppColors.success),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Import Complete',
          style: AppTypography.displaySmall.copyWith(
            color: context.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        _InfoRow(
          label: 'Folders imported',
          value: result.foldersImported.toString(),
          isDark: isDark,
        ),
        _InfoRow(
          label: 'Records imported',
          value: result.recordsImported.toString(),
          isDark: isDark,
        ),
        _InfoRow(
          label: 'Fields imported',
          value: result.fieldsImported.toString(),
          isDark: isDark,
        ),
        _InfoRow(
          label: 'Attachments imported',
          value: result.attachmentsImported.toString(),
          isDark: isDark,
        ),
        if (result.skipped > 0)
          _InfoRow(
            label: 'Skipped (duplicates)',
            value: result.skipped.toString(),
            isDark: isDark,
          ),

        const SizedBox(height: AppSpacing.sectionGap),

        GradientButton(
          text: 'Done',
          icon: Icons.check_rounded,
          onPressed: () => context.pop(),
        ),
      ],
    );
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.first;
      if (file.bytes == null) {
        setState(() => _error = 'Could not read the selected file');
        return;
      }
      setState(() {
        _selectedFileName = file.name;
        _selectedFileBytes = Uint8List.fromList(file.bytes!);
        _error = null;
      });
    } catch (e) {
      setState(() => _error = 'Failed to pick file: ${e.toString()}');
    }
  }

  Future<void> _doDecrypt() async {
    final password = _passwordController.text;
    if (password.isEmpty) {
      setState(() => _error = 'Please enter the backup password');
      return;
    }
    if (_selectedFileBytes == null) {
      setState(() => _error = 'Please select a backup file first');
      return;
    }

    setState(() {
      _isProcessing = true;
      _error = null;
    });

    try {
      final backupService = ref.read(backupServiceProvider);
      final backup = await backupService.decryptBackup(
        fileBytes: _selectedFileBytes!,
        backupPassword: password,
      );
      if (mounted) {
        setState(() => _decryptedBackup = backup);
      }
    } on FormatException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) {
        setState(
            () => _error = 'Wrong password or corrupted backup file');
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _doImport() async {
    setState(() {
      _isProcessing = true;
      _error = null;
    });

    try {
      final vaultState = ref.read(vaultStateProvider);
      final vaultId = vaultState.vaultId;
      if (vaultId == null) {
        setState(() => _error = 'No vault is currently open');
        return;
      }

      final backupService = ref.read(backupServiceProvider);
      final result = await backupService.importBackup(
        vaultId: vaultId,
        backup: _decryptedBackup!,
      );

      if (mounted) {
        setState(() => _importResult = result);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Import failed: ${e.toString()}');
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  String _formatDate(int millisSinceEpoch) {
    final dt = DateTime.fromMillisecondsSinceEpoch(millisSinceEpoch);
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.isDark,
  });

  final String label;
  final String value;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
          Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              color: context.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
