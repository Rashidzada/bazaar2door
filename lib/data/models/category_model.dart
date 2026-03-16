import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String name;
  final IconData icon;
  final String? imageUrl;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    this.imageUrl,
  });

  static List<CategoryModel> get defaults => [
        const CategoryModel(id: 'all', name: 'All', icon: Icons.grid_view),
        const CategoryModel(id: 'groceries', name: 'Groceries', icon: Icons.shopping_basket),
        const CategoryModel(id: 'sanitary', name: 'Sanitary', icon: Icons.clean_hands),
        const CategoryModel(id: 'cleaning', name: 'Cleaning', icon: Icons.cleaning_services),
        const CategoryModel(id: 'personal_care', name: 'Personal Care', icon: Icons.face),
      ];
}
