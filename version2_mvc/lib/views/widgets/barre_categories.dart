import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// VUE — Rangée horizontale de puces de catégories.
/// Purement visuelle : reçoit la liste des catégories et remonte la sélection.
class BarreCategories extends StatelessWidget {
  const BarreCategories({
    super.key,
    required this.categories,
    required this.selection,
    required this.onSelect,
  });

  final List<String> categories;
  final String selection;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final active = cat == selection;
          return ChoiceChip(
            label: Text(cat),
            selected: active,
            showCheckmark: false,
            labelStyle: TextStyle(
              fontSize: 12.5,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              color: active ? Colors.white : AppTheme.textePrincipal,
            ),
            selectedColor: AppTheme.violet,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: active ? AppTheme.violet : Colors.grey.shade300,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            onSelected: (_) => onSelect(cat),
          );
        },
      ),
    );
  }
}
