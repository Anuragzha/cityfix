import '../models/admin_category_rule.dart';

/// Firebase-ready repository contract for civic categories and SLA targets.
abstract interface class AdminCategoryRepository {
  List<AdminCategoryRule> get currentCategories;

  Stream<List<AdminCategoryRule>> watchCategories();

  Future<AdminCategoryRule> saveCategory(AdminCategoryRule rule);

  Future<AdminCategoryRule> toggleCategoryActive({
    required String categoryId,
    required bool isActive,
  });

  void dispose();
}
