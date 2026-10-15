import 'package:flutter/material.dart';

import '../../../models/models.dart';
import 'app_colors.dart';

class CategoryChip extends StatelessWidget {
  final CategoryItem item;
  final VoidCallback? onTap;

  const CategoryChip({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.primaryLight,
            child: Icon(item.icon, color: AppColors.primary),
          ),
          const SizedBox(height: 6),
          Text(
            item.label,
            style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
