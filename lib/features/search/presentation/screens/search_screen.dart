import 'dart:async';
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

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() => _query = query.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final vaultId = ref.watch(vaultStateProvider).vaultId;

    final results = _query.isNotEmpty && vaultId != null
        ? ref.watch(
            searchResultsProvider((vaultId: vaultId, query: _query)))
        : null;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          focusNode: _focusNode,
          decoration: InputDecoration(
            hintText: 'Search records…',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            hintStyle: AppTypography.bodyLarge.copyWith(
              color: isDark
                  ? AppColors.darkTextTertiary
                  : AppColors.lightTextTertiary,
            ),
          ),
          style: AppTypography.bodyLarge.copyWith(
            color: context.colorScheme.onSurface,
          ),
          onChanged: _onSearchChanged,
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear_rounded),
              onPressed: () {
                _controller.clear();
                setState(() => _query = '');
              },
            ),
        ],
      ),
      body: _query.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_rounded,
                    size: 64,
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.lightTextTertiary,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Search your vault',
                    style: AppTypography.titleMedium.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            )
          : results?.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (records) {
                  if (records.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 64,
                            color: isDark
                                ? AppColors.darkTextTertiary
                                : AppColors.lightTextTertiary,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'No results found',
                            style: AppTypography.titleMedium.copyWith(
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(
                        AppSpacing.screenHorizontal),
                    itemCount: records.length,
                    itemBuilder: (context, index) {
                      final record = records[index];
                      return Card(
                        margin: const EdgeInsets.only(
                            bottom: AppSpacing.sm),
                        child: ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color:
                                  AppColors.primary.withOpacity(0.1),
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
                            record.username ??
                                record.email ??
                                record.type,
                          ),
                          trailing: const Icon(
                              Icons.chevron_right_rounded),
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
              ) ??
              const SizedBox.shrink(),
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
