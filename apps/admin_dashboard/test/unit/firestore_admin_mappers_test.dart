import 'package:admin_dashboard/core/firebase/firestore_admin_mappers.dart';
import 'package:admin_dashboard/core/models/admin_category_rule.dart';
import 'package:admin_dashboard/core/models/admin_user_record.dart';
import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Admin Firestore mappers', () {
    test('adminUserRecordToMap and adminUserRecordFromMap preserve roles', () {
      final createdAt = DateTime(2026, 11, 27, 9, 15);
      final record = AdminUserRecord(
        uid: 'staff_101',
        displayName: 'Vikram Singh',
        role: AdminUserRole.dispatcher,
        accountStatus: AdminUserStatus.active,
        email: 'vikram@cityfix.in',
        city: 'Jaipur',
        state: 'Rajasthan',
        pinCode: '302001',
        departmentName: 'Public Works & Roads',
        createdAt: createdAt,
      );

      final map = adminUserRecordToMap(record, includeCreatedAt: true);
      expect(map['role'], 'dispatcher');
      expect(map['accountStatus'], 'active');
      expect(map['createdAt'], isA<Timestamp>());

      final roundTrip = adminUserRecordFromMap(map, documentId: 'staff_101');
      expect(roundTrip.uid, 'staff_101');
      expect(roundTrip.role, AdminUserRole.dispatcher);
      expect(roundTrip.accountStatus, AdminUserStatus.active);
      expect(roundTrip.departmentName, 'Public Works & Roads');
      expect(roundTrip.createdAt, createdAt);
    });

    test('adminCategoryRuleToMap and fromMap preserve SLA and icons', () {
      final defaultRoads = AdminCategoryRule.defaultRules.first;
      final edited = defaultRoads.copyWith(slaTargetHours: 36, isActive: false);

      final map = adminCategoryRuleToMap(edited);
      final parsed = adminCategoryRuleFromMap(map, documentId: edited.id);

      expect(parsed.id, edited.id);
      expect(parsed.baseCategory, IssueCategory.roads);
      expect(parsed.slaTargetHours, 36);
      expect(parsed.isActive, isFalse);
      expect(parsed.icon, defaultRoads.icon);
    });
  });
}
