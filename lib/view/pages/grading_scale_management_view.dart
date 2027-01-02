import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gpa_calculator/core/notifications/app_notifications.dart';
import 'package:gpa_calculator/core/theme/theme.dart';
import 'package:gpa_calculator/domain/entities/grading_scale_entity.dart';
import 'package:gpa_calculator/view/pages/custom_scale_editor_view.dart';
import 'package:gpa_calculator/view/pages/grading_scale_detail_view.dart';
import 'package:gpa_calculator/viewModels/grading_scale_view_model.dart';

class GradingScaleManagementView extends ConsumerStatefulWidget {
  const GradingScaleManagementView({super.key});

  @override
  ConsumerState<GradingScaleManagementView> createState() =>
      _GradingScaleManagementViewState();
}

class _GradingScaleManagementViewState
    extends ConsumerState<GradingScaleManagementView> {
  final TextEditingController _searchController = TextEditingController();

  static const List<Map<String, String>> _categories = [
    {'id': 'all', 'label': 'All Scales'},
    {'id': 'recommended', 'label': 'Recommended'},
    {'id': 'international', 'label': 'International'},
    {'id': 'country', 'label': 'Country-Based'},
    {'id': 'university', 'label': 'University'},
    {'id': 'custom', 'label': 'Custom'},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final colorScheme = context.colorScheme;
    final activeScale = ref.watch(activeGradingScaleProvider);
    final filteredScalesAsync = ref.watch(filteredGradingScalesProvider);
    final selectedCategory = ref.watch(gradingScaleCategoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'GPA Grading Scales',
          style: context.textTheme.headlineMedium,
        ),
        actions: [
          IconButton(
            tooltip: 'Create Custom Scale',
            icon: Icon(Icons.add_rounded, color: colorScheme.primary, size: 28),
            onPressed: () => _openCustomScaleEditor(context),
          ),
        ],
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Active Grading Scale Banner ──────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: _buildActiveScaleHeader(context, activeScale),
            ),
          ),

          // ── Search Field ─────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.borderSubtle, width: 1),
                ),
                child: TextField(
                  controller: _searchController,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    color: c.textPrimary,
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    filled: false,
                    hintText:
                        'Search by country, university, or scale (e.g. 4.0, India, HD)...',
                    hintStyle: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      color: c.textMuted,
                      fontSize: 13,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: colorScheme.primary,
                      size: 20,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(
                              Icons.clear_rounded,
                              color: c.textSecondary,
                              size: 18,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              ref
                                  .read(gradingScaleSearchQueryProvider.notifier)
                                  .setSearchQuery('');
                              setState(() {});
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 16,
                    ),
                  ),
                  onChanged: (val) {
                    ref
                        .read(gradingScaleSearchQueryProvider.notifier)
                        .setSearchQuery(val);
                    setState(() {});
                  },
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // ── Category Filter Pills ────────────────────────────────────
          SliverToBoxAdapter(
            child: SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categories.length,
                separatorBuilder: (context, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = cat['id'] == selectedCategory;
                  return InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      ref
                          .read(gradingScaleCategoryProvider.notifier)
                          .setCategory(cat['id']!);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? colorScheme.primary : c.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? colorScheme.primary
                              : c.borderSubtle,
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          cat['label']!,
                          style: TextStyle(
                            fontFamily: AppTextStyles.fontFamily,
                            fontSize: 12,
                            fontWeight:
                                isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected
                                ? colorScheme.onPrimary
                                : c.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // ── Scale List ───────────────────────────────────────────────
          filteredScalesAsync.when(
            data: (scales) {
              if (scales.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 60),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 48,
                            color: c.textMuted,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No grading scales found.\nTry a different search or create a custom scale.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              color: c.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final scale = scales[index];
                      final isActive = scale.id == activeScale.id;
                      return _buildScaleCard(context, scale, isActive);
                    },
                    childCount: scales.length,
                  ),
                ),
              );
            },
            loading: () => SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: CircularProgressIndicator(color: colorScheme.primary),
                ),
              ),
            ),
            error: (err, stack) => SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Error: $err',
                    style: TextStyle(color: colorScheme.error),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Create Custom Scale',
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontWeight: FontWeight.bold,
          ),
        ),
        onPressed: () => _openCustomScaleEditor(context),
      ),
    );
  }

  /// Prominent card showing currently active scale
  Widget _buildActiveScaleHeader(
    BuildContext context,
    GradingScaleEntity activeScale,
  ) {
    final c = context.appColors;
    final colorScheme = context.colorScheme;

    return Container(
      decoration: AppDecorations.accentBannerOf(context),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colorScheme.primary, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 14,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'CURRENT ACTIVE SCALE',
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                activeScale.isPredefined ? 'Predefined' : 'Custom',
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 12,
                  color: c.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            activeScale.name,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: c.textPrimary,
            ),
          ),
          if (activeScale.country != null && activeScale.country!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.public_rounded, size: 14, color: c.textSecondary),
                const SizedBox(width: 4),
                Text(
                  activeScale.country!,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 13,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _metricPill(
                context,
                'Max GPA',
                activeScale.maximumGpa.toStringAsFixed(1),
              ),
              _metricPill(
                context,
                'Grades',
                '${activeScale.entries.length} entries',
              ),
              _metricPill(
                context,
                'Direction',
                activeScale.isHigherBetter
                    ? 'Higher is best'
                    : 'Inverted (1.0 best)',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricPill(BuildContext context, String label, String value) {
    final c = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.background.withValues(alpha: context.isDarkMode ? 0.6 : 0.85),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 10,
              color: c.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  /// Scale item card
  Widget _buildScaleCard(
    BuildContext context,
    GradingScaleEntity scale,
    bool isActive,
  ) {
    final c = context.appColors;
    final colorScheme = context.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive ? colorScheme.primary : c.borderSubtle,
              width: isActive ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _openScaleDetails(context, scale),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              scale.name,
                              style: TextStyle(
                                fontFamily: AppTextStyles.fontFamily,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                if (scale.country != null) ...[
                                  Text(
                                    scale.country!,
                                    style: TextStyle(
                                      fontFamily: AppTextStyles.fontFamily,
                                      fontSize: 12,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    ' • ',
                                    style: TextStyle(color: c.textMuted),
                                  ),
                                ],
                                Text(
                                  'Max ${scale.maximumGpa.toStringAsFixed(1)}',
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.fontFamily,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                if (!scale.isHigherBetter) ...[
                                  Text(
                                    ' • ',
                                    style: TextStyle(color: c.textMuted),
                                  ),
                                  const Text(
                                    'Inverted',
                                    style: TextStyle(
                                      fontFamily: AppTextStyles.fontFamily,
                                      fontSize: 11,
                                      color: AppColors.warning,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (isActive)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check,
                                size: 14,
                                color: colorScheme.onPrimary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Active',
                                style: TextStyle(
                                  fontFamily: AppTextStyles.fontFamily,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onPrimary,
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (scale.isCustom)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.edit_outlined,
                                size: 20,
                                color: c.textSecondary,
                              ),
                              tooltip: 'Edit Custom Scale',
                              onPressed: () =>
                                  _openCustomScaleEditor(context, scale: scale),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 20,
                                color: colorScheme.error,
                              ),
                              tooltip: 'Delete Custom Scale',
                              onPressed: () =>
                                  _confirmDeleteCustomScale(context, scale),
                            ),
                          ],
                        ),
                    ],
                  ),
                  if (scale.description != null &&
                      scale.description!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      scale.description!,
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 12,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openScaleDetails(
    BuildContext context,
    GradingScaleEntity scale,
  ) async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => GradingScaleDetailView(scale: scale),
      ),
    );
    if (result != null) {
      AppNotifications.success(
        title: 'Grading Scale Updated',
        message: result,
      );
    }
  }

  void _confirmDeleteCustomScale(
    BuildContext context,
    GradingScaleEntity scale,
  ) {
    final c = context.appColors;
    final colorScheme = context.colorScheme;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Custom Scale?'),
          content: Text(
            'Are you sure you want to delete "${scale.name}"? This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('Cancel', style: TextStyle(color: c.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.error,
                foregroundColor: colorScheme.onError,
                minimumSize: const Size(80, 38),
              ),
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                try {
                  await deleteCustomGradingScale(ref, scale.id);
                  AppNotifications.success(
                    message: 'Custom scale deleted successfully.',
                  );
                } catch (_) {
                  AppNotifications.error(
                    title: 'Delete Failed',
                    message: 'Unable to delete custom scale. Please try again.',
                  );
                }
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _openCustomScaleEditor(
    BuildContext context, {
    GradingScaleEntity? scale,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CustomScaleEditorView(scaleToEdit: scale),
      ),
    );
  }
}
