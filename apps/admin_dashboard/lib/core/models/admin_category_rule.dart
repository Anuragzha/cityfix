import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';

/// Configurable civic category rule and municipal SLA target.
@immutable
class AdminCategoryRule {
  const AdminCategoryRule({
    required this.id,
    required this.baseCategory,
    required this.label,
    required this.description,
    required this.departmentName,
    required this.slaTargetHours,
    required this.priorityWeight,
    required this.icon,
    required this.color,
    this.isActive = true,
  });

  final String id;
  final IssueCategory baseCategory;
  final String label;
  final String description;
  final String departmentName;
  final int slaTargetHours;
  final double priorityWeight;
  final IconData icon;
  final Color color;
  final bool isActive;

  /// Canonical category schema entries matching [CategoryConfig.defaults].
  static List<AdminCategoryRule> get defaultRules => <AdminCategoryRule>[
    for (final config in CategoryConfig.defaults)
      AdminCategoryRule(
        id: config.category.id,
        baseCategory: config.category,
        label: config.label,
        description: config.description,
        departmentName: config.departmentName,
        slaTargetHours: switch (config.category) {
          IssueCategory.safety => 12,
          IssueCategory.electricity => 24,
          IssueCategory.drainage => 24,
          IssueCategory.sanitation => 24,
          IssueCategory.roads => 48,
          IssueCategory.others => 72,
        },
        priorityWeight: switch (config.category) {
          IssueCategory.safety => 4.5,
          IssueCategory.drainage => 3.5,
          IssueCategory.electricity => 3.5,
          IssueCategory.roads => 3.0,
          IssueCategory.sanitation => 3.0,
          IssueCategory.others => 2.0,
        },
        icon: config.icon,
        color: config.color,
      ),
  ];

  AdminCategoryRule copyWith({
    String? id,
    IssueCategory? baseCategory,
    String? label,
    String? description,
    String? departmentName,
    int? slaTargetHours,
    double? priorityWeight,
    IconData? icon,
    Color? color,
    bool? isActive,
  }) {
    return AdminCategoryRule(
      id: id ?? this.id,
      baseCategory: baseCategory ?? this.baseCategory,
      label: label ?? this.label,
      description: description ?? this.description,
      departmentName: departmentName ?? this.departmentName,
      slaTargetHours: slaTargetHours ?? this.slaTargetHours,
      priorityWeight: priorityWeight ?? this.priorityWeight,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AdminCategoryRule &&
            other.id == id &&
            other.baseCategory == baseCategory &&
            other.label == label &&
            other.description == description &&
            other.departmentName == departmentName &&
            other.slaTargetHours == slaTargetHours &&
            other.priorityWeight == priorityWeight &&
            other.icon == icon &&
            other.color == color &&
            other.isActive == isActive;
  }

  @override
  int get hashCode => Object.hash(
    id,
    baseCategory,
    label,
    description,
    departmentName,
    slaTargetHours,
    priorityWeight,
    icon,
    color,
    isActive,
  );
}
