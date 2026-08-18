import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_app/app/theme/app_colors.dart';
import 'package:hrms_app/app/theme/app_spacing.dart';
import 'package:hrms_app/app/theme/app_text_styles.dart';
import 'package:hrms_app/core/widgets/app_app_bar.dart';
import 'package:hrms_app/core/widgets/app_button.dart';
import 'package:hrms_app/core/widgets/app_card.dart';
import 'package:hrms_app/core/widgets/app_empty_state.dart';
import 'package:hrms_app/core/widgets/app_error_state.dart';
import 'package:hrms_app/core/widgets/app_list_tile.dart';
import 'package:hrms_app/core/widgets/app_loading.dart';
import 'package:hrms_app/core/widgets/app_status_badge.dart';
import 'package:hrms_app/core/widgets/label_value_row.dart';
import 'package:hrms_app/features/documents/domain/models/document_model.dart';
import 'package:hrms_app/features/documents/presentation/providers/documents_provider.dart';

class DocumentsScreen extends ConsumerWidget {
  const DocumentsScreen({super.key});

  static const List<String> categories = [
    'All',
    'Payslips',
    'Policy',
    'ID Cards',
    'Other',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docsAsync = ref.watch(employeeDocumentsProvider);
    final selectedCategory = ref.watch(selectedDocumentCategoryProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppAppBar(title: 'Documents'),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(employeeDocumentsProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Search & Category Chips Filter
                    _buildSearchAndFilters(context, ref, selectedCategory),
                    const SizedBox(height: AppSpacing.section),

                    // 3. Documents List Section
                    docsAsync.when(
                      loading: () => const AppLoading(message: 'Loading documents vault...'),
                      error: (err, stack) => AppErrorState(
                        message: 'Unable to load documents. Please check connection.',
                        onRetry: () => ref.invalidate(employeeDocumentsProvider),
                      ),
                      data: (docs) => _buildDocumentList(context, ref, docs),
                    ),
                    const SizedBox(height: AppSpacing.section),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- SEARCH AND CATEGORY FILTERS ---
  Widget _buildSearchAndFilters(BuildContext context, WidgetRef ref, String selectedCategory) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Instant Search Input Field
        TextField(
          style: AppTextStyles.bodyMedium,
          decoration: InputDecoration(
            hintText: 'Search documents...',
            hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20),
            filled: true,
            fillColor: AppColors.surfaceWhite,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.borderLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.borderLight),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
          onChanged: (val) {
            ref.read(documentSearchQueryProvider.notifier).state = val;
          },
        ),
        const SizedBox(height: 12),

        // Horizontal Category Filter Strip
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categories.map((category) {
              final isSelected = category.toLowerCase() == selectedCategory.toLowerCase();

              return GestureDetector(
                onTap: () {
                  ref.read(selectedDocumentCategoryProvider.notifier).state = category;
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.borderLight,
                    ),
                  ),
                  child: Text(
                    category,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // --- DOCUMENT LIST CONTAINER ---
  Widget _buildDocumentList(BuildContext context, WidgetRef ref, List<DocumentModel> docs) {
    final searchQuery = ref.watch(documentSearchQueryProvider);

    if (docs.isEmpty) {
      if (searchQuery.isNotEmpty) {
        return const AppEmptyState(
          title: 'No Matching Documents',
          message: 'Try searching with a different document title or category.',
          icon: Icons.search_off_rounded,
        );
      }
      return const AppEmptyState(
        title: 'No Documents Found',
        message: 'Your official published documents will appear in this category.',
        icon: Icons.folder_open_rounded,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: List.generate(docs.length, (index) {
          final doc = docs[index];
          final isLast = index == docs.length - 1;
          final dateStr = '${doc.uploadedAt.day}/${doc.uploadedAt.month}/${doc.uploadedAt.year}';

          return Column(
            children: [
              AppListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface, // #ECF7F0 icon container
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getFileTypeIcon(doc.fileType),
                    color: AppColors.primary, // Forest icon
                    size: 20,
                  ),
                ),
                title: doc.title,
                subtitle: '${doc.category} • ${doc.fileSize} • $dateStr',
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppStatusBadge(
                      statusText: 'Available',
                      bgColor: AppColors.primarySurface,
                      textColor: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary, size: 20),
                  ],
                ),
                onTap: () => _showDocumentDetailModal(context, doc),
              ),
              if (!isLast)
                const Divider(height: 1, thickness: 0.5, color: AppColors.borderLight),
            ],
          );
        }),
      ),
    );
  }

  IconData _getFileTypeIcon(String fileType) {
    switch (fileType.toUpperCase()) {
      case 'PDF':
        return Icons.picture_as_pdf_rounded;
      case 'PNG':
      case 'JPG':
      case 'JPEG':
        return Icons.image_rounded;
      default:
        return Icons.description_rounded;
    }
  }

  // --- DOCUMENT DETAIL BOTTOM SHEET MODAL ---
  void _showDocumentDetailModal(BuildContext context, DocumentModel doc) {
    final dateStr = '${doc.uploadedAt.day}/${doc.uploadedAt.month}/${doc.uploadedAt.year}';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.lg,
            bottom: MediaQuery.of(context).padding.bottom + AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title & Icon Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_getFileTypeIcon(doc.fileType), color: AppColors.primary, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(doc.title, style: AppTextStyles.titleLarge),
                        const SizedBox(height: 2),
                        Text(doc.category, style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Metadata Details Card
              AppCard(
                variant: AppCardVariant.flat,
                child: Column(
                  children: [
                    LabelValueRow(label: 'Document ID', value: doc.id),
                    LabelValueRow(label: 'Document Name', value: doc.title),
                    LabelValueRow(label: 'Category', value: doc.category),
                    LabelValueRow(label: 'File Format', value: doc.fileType),
                    LabelValueRow(label: 'File Size', value: doc.fileSize),
                    LabelValueRow(label: 'Uploaded Date', value: dateStr, showDivider: false),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Action Buttons: View Document & Download
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'View Document',
                      icon: Icons.visibility_outlined,
                      variant: AppButtonVariant.primary,
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Opening preview for ${doc.title}... ✓'),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      text: 'Download',
                      icon: Icons.download_rounded,
                      variant: AppButtonVariant.outline,
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Downloading ${doc.fileName}... ✓'),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
