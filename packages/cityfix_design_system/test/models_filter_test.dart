import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  group('Domain models and MapFilterState', () {
    final now = DateTime(2026, 11, 25, 12, 0);

    CivicIssue buildIssue({
      required String id,
      required String title,
      required IssueCategory category,
      required IssueStatus status,
      required IssueSeverity severity,
      required DateTime createdAt,
      String city = 'Baddi',
      String state = 'Himachal Pradesh',
      String pinCode = '173205',
    }) {
      return CivicIssue(
        id: id,
        title: title,
        description: 'Description for $title',
        category: category,
        status: status,
        severity: severity,
        location: IssueLocation(
          coordinates: const LatLng(30.9578, 76.7914),
          city: city,
          state: state,
          pinCode: pinCode,
        ),
        reporterId: 'user-1',
        createdAt: createdAt,
        updatedAt: createdAt,
      );
    }

    test('enums parse database keys safely', () {
      expect(IssueCategory.fromId('roads'), IssueCategory.roads);
      expect(IssueCategory.fromId('unknown'), IssueCategory.others);
      expect(IssueStatus.fromKey('pending'), IssueStatus.submitted);
      expect(IssueStatus.fromKey('in_progress'), IssueStatus.inProgress);
      expect(IssueSeverity.fromKey('critical'), IssueSeverity.critical);
    });

    test('CitizenProfile calculates initials and resolutionPercent safely', () {
      const emptyProfile = CitizenProfile(uid: 'u1', displayName: 'Resident');
      expect(emptyProfile.resolutionPercent, 0);
      expect(emptyProfile.initials, 'R');

      const activeProfile = CitizenProfile(
        uid: 'u2',
        displayName: 'Ananya Verma',
        reportsCount: 4,
        resolvedReportsCount: 3,
      );
      expect(activeProfile.resolutionPercent, 75);
      expect(activeProfile.initials, 'AV');
    });

    test(
      'MapFilterState filters by category, status, PIN, query, and dates',
      () {
        final issues = <CivicIssue>[
          buildIssue(
            id: 'CF-1',
            title: 'Road pothole near bus stand',
            category: IssueCategory.roads,
            status: IssueStatus.submitted,
            severity: IssueSeverity.high,
            createdAt: now.subtract(const Duration(days: 2)),
          ),
          buildIssue(
            id: 'CF-2',
            title: 'Broken streetlight pole',
            category: IssueCategory.electricity,
            status: IssueStatus.resolved,
            severity: IssueSeverity.low,
            createdAt: now.subtract(const Duration(days: 45)),
            city: 'Shimla',
            pinCode: '171001',
          ),
        ];

        final roadFilter = MapFilterState(
          selectedCategories: const <IssueCategory>{IssueCategory.roads},
          selectedStatuses: const <IssueStatus>{IssueStatus.submitted},
          selectedPinCode: '173',
          searchQuery: 'bus stand',
          dateRange: const DateRangeFilter.last7Days(),
        );

        expect(roadFilter.hasActiveFilters, isTrue);
        final filtered = roadFilter.apply(issues, now: now);
        expect(filtered.length, 1);
        expect(filtered.first.id, 'CF-1');

        final cleared = roadFilter.clear();
        expect(cleared.hasActiveFilters, isFalse);
        expect(cleared.apply(issues, now: now).length, 2);
      },
    );
  });
}
