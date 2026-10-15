import 'package:flutter/material.dart';

class CategoryItem {
  final String label;
  final IconData icon;

  const CategoryItem({required this.label, required this.icon});
}

class ProductItem {
  final String title;
  final String price;
  final String imageUrl;

  const ProductItem({
    required this.title,
    required this.price,
    required this.imageUrl,
  });
}
