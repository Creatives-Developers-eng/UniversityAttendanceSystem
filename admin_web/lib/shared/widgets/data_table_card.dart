import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Reusable Card wrapper for Admin Web Data Tables with Search, Filters, and Pagination
class DataTableCard extends StatefulWidget {
  final String title;
  final String? subtitle;
  final Widget? actionButton;
  final Widget? filterBar;
  final ValueChanged<String>? onSearchChanged;
  final String searchHint;
  final Widget table;
  final int totalItems;
  final int currentPage;
  final int pageSize;
  final ValueChanged<int>? onPageChanged;
  final bool isLoading;

  const DataTableCard({
    super.key,
    required this.title,
    this.subtitle,
    this.actionButton,
    this.filterBar,
    this.onSearchChanged,
    this.searchHint = 'البحث في السجلات...',
    required this.table,
    this.totalItems = 0,
    this.currentPage = 1,
    this.pageSize = 10,
    this.onPageChanged,
    this.isLoading = false,
  });

  @override
  State<DataTableCard> createState() => _DataTableCardState();
}

class _DataTableCardState extends State<DataTableCard> {
  late final ScrollController _verticalController;
  late final ScrollController _horizontalController;

  @override
  void initState() {
    super.initState();
    _verticalController = ScrollController();
    _horizontalController = ScrollController();
  }

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = (widget.totalItems / widget.pageSize).ceil().clamp(1, 9999);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Bar
          Padding(
            padding: const EdgeInsets.all(AppSpacing.spacingLG),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title, style: AppTypography.titleMedium),
                    if (widget.subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(widget.subtitle!, style: AppTypography.bodySmall),
                    ],
                  ],
                ),
                if (widget.actionButton != null) widget.actionButton!,
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          // Search & Filter Toolbar
          if (widget.onSearchChanged != null || widget.filterBar != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.spacingLG,
                vertical: AppSpacing.spacingMD,
              ),
              child: Row(
                children: [
                  if (widget.onSearchChanged != null)
                    Expanded(
                      flex: 2,
                      child: TextField(
                        onChanged: widget.onSearchChanged,
                        decoration: InputDecoration(
                          hintText: widget.searchHint,
                          prefixIcon: const Icon(Icons.search_rounded, size: 20),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.spacingMD,
                            vertical: AppSpacing.spacingSM + 2,
                          ),
                        ),
                      ),
                    ),
                  if (widget.filterBar != null) ...[
                    const SizedBox(width: AppSpacing.spacingMD),
                    Expanded(flex: 3, child: widget.filterBar!),
                  ],
                ],
              ),
            ),

          if (widget.onSearchChanged != null || widget.filterBar != null)
            const Divider(height: 1, color: AppColors.border),

          // Scrollable Table Area
          Expanded(
            child: widget.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : Scrollbar(
                    controller: _verticalController,
                    child: SingleChildScrollView(
                      controller: _verticalController,
                      primary: false,
                      scrollDirection: Axis.vertical,
                      child: Scrollbar(
                        controller: _horizontalController,
                        child: SingleChildScrollView(
                          controller: _horizontalController,
                          primary: false,
                          scrollDirection: Axis.horizontal,
                          child: widget.table,
                        ),
                      ),
                    ),
                  ),
          ),

          const Divider(height: 1, color: AppColors.border),

          // Pagination Footer
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacingLG,
              vertical: AppSpacing.spacingSM + 2,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'إجمالي السجلات: ${widget.totalItems} | صفحة ${widget.currentPage} من $totalPages',
                  style: AppTypography.bodySmall,
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded),
                      tooltip: 'الصفحة السابقة',
                      onPressed: widget.currentPage > 1 && widget.onPageChanged != null
                          ? () => widget.onPageChanged!(widget.currentPage - 1)
                          : null,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.spacingMD,
                        vertical: AppSpacing.spacingXS,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusXS),
                      ),
                      child: Text(
                        '${widget.currentPage}',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded),
                      tooltip: 'الصفحة التالية',
                      onPressed: widget.currentPage < totalPages && widget.onPageChanged != null
                          ? () => widget.onPageChanged!(widget.currentPage + 1)
                          : null,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
