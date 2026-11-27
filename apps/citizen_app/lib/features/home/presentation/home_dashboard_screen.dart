import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/firebase/firebase_bootstrap.dart';
import '../../../core/firebase/web_browser_notifier.dart';
import '../../../core/models/citizen_models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/distance_utils.dart';
import '../../../core/utils/iterable_utils.dart';
import '../../../shared/widgets/citizen_avatar.dart';

/// Route 12: `/home` — Main Citizen Dashboard matching approved CityFix references.
class HomeDashboardScreen extends ConsumerStatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  ConsumerState<HomeDashboardScreen> createState() =>
      _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends ConsumerState<HomeDashboardScreen> {
  late final CityFixMapController _mapController;

  @override
  void initState() {
    super.initState();
    final userCoords = ref.read(userLocationCoordinatesProvider);
    final preferredStyle = ref.read(settingsProvider).preferredMapStyle;
    _mapController = CityFixMapController(
      initialCenter: userCoords ?? IndiaBounds.defaultCenter,
      initialZoom: userCoords != null ? 6.5 : 1.0,
      initialStyle: preferredStyle,
      userLocation: userCoords,
    );

    ref.listenManual<LatLng?>(userLocationCoordinatesProvider, (_, next) {
      _mapController.setUserLocation(next);
      if (next != null) {
        _mapController.focusOn(next, zoom: 6.5);
      } else {
        _mapController.focusOn(IndiaBounds.defaultCenter, zoom: 1.0);
      }
    });
    ref.listenManual<CitizenSettings>(settingsProvider, (_, next) {
      _mapController.setSurfaceStyle(next.preferredMapStyle);
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final userCoords = ref.watch(userLocationCoordinatesProvider);
    final issues = ref.watch(issuesProvider);
    final nearbyIssues = ref.watch(nearbyIssuesProvider);
    final stats = ref.watch(dashboardStatsProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    final locationLabel = () {
      if (profile?.city != null && profile!.city!.trim().isNotEmpty) {
        final stateCode =
            OfflineIndiaPinLookupService.allStates
                .where(
                  (s) =>
                      s.name.toLowerCase() ==
                      (profile.state ?? '').trim().toLowerCase(),
                )
                .map((s) => s.code)
                .firstOrNull ??
            profile.state ??
            '';
        return stateCode.isNotEmpty
            ? '${profile.city}, $stateCode'
            : profile.city!;
      }
      return 'Set Indian PIN';
    }();

    final hasName = profile != null && profile.displayName.trim().isNotEmpty;
    final categoryCounts = <IssueCategory, int>{
      for (final cat in IssueCategory.values) cat: 0,
    };
    for (final issue in issues) {
      categoryCounts[issue.category] =
          (categoryCounts[issue.category] ?? 0) + 1;
    }

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: <Widget>[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                CityFixSpacing.md,
                CityFixSpacing.sm,
                CityFixSpacing.md,
                CityFixSpacing.xl,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  // Top Location & Action Row
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: InkWell(
                            onTap: () => context.push('/setup/pincode'),
                            borderRadius: CityFixRadii.badgeRadius,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: CityFixSpacing.xxs,
                                vertical: CityFixSpacing.xxs,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Icon(
                                    CityFixIcons.location,
                                    size: 18,
                                    color: CityFixColors.primaryAccent,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      locationLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: CityFixTypography.titleSmall,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 18,
                                    color: CityFixColors.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          IconButton(
                            tooltip: 'Notifications',
                            onPressed: () => context.go('/notifications'),
                            icon: const Icon(CityFixIcons.alerts),
                          ),
                          if (unreadCount > 0)
                            Positioned(
                              right: 8,
                              top: 8,
                              child: Container(
                                width: 9,
                                height: 9,
                                decoration: const BoxDecoration(
                                  color: CityFixColors.critical,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: CityFixSpacing.xxs),
                      CitizenAvatar(
                        profile: profile,
                        size: 36,
                        onTap: () => context.go('/profile'),
                      ),
                    ],
                  ),
                  const SizedBox(height: CityFixSpacing.sm),

                  // Greeting Block (only preserves waving emoji on Home Greeting when user name exists)
                  if (hasName) ...<Widget>[
                    Text(
                      'Hello, ${profile.displayName} 👋',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: CityFixTypography.headlineLarge.copyWith(
                        fontFamilyFallback: const <String>[
                          'Noto Color Emoji',
                          'Segoe UI Emoji',
                          'Apple Color Emoji',
                          'sans-serif',
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      "Let's make our city better together.",
                      style: CityFixTypography.bodyMedium,
                    ),
                  ] else ...<Widget>[
                    const Text(
                      'Welcome to CityFix',
                      style: CityFixTypography.headlineLarge,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Set up your citizen profile and Indian PIN code to report and follow civic issues.',
                      style: CityFixTypography.bodyMedium,
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: CityFixButton(
                        label: 'Complete Profile Setup',
                        variant: CityFixButtonVariant.secondary,
                        size: CityFixButtonSize.small,
                        trailingIcon: Icons.arrow_forward_rounded,
                        onPressed: () => context.push('/setup/profile'),
                      ),
                    ),
                  ],
                  const SizedBox(height: CityFixSpacing.md),
                  if (isCitizenFirebaseReady &&
                      kIsWeb &&
                      !isWebNotificationGranted) ...<Widget>[
                    CityFixCard(
                      variant: CityFixCardVariant.standard,
                      borderColor: CityFixColors.borderTint(
                        CityFixColors.primaryAccent,
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.notifications_active_outlined,
                            color: CityFixColors.primaryAccent,
                            size: 20,
                          ),
                          const SizedBox(width: CityFixSpacing.xs),
                          const Expanded(
                            child: Text(
                              'Turn on notifications to get instant status alerts on your phone.',
                              style: CityFixTypography.bodySmall,
                            ),
                          ),
                          const SizedBox(width: CityFixSpacing.xs),
                          CityFixButton(
                            label: 'Allow',
                            size: CityFixButtonSize.small,
                            onPressed: () async {
                              final granted = await ref
                                  .read(settingsProvider.notifier)
                                  .setNotificationsEnabled(enabled: true);
                              if (!context.mounted) return;
                              setState(() {});
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    granted
                                        ? 'Push notifications enabled for CityFix.'
                                        : 'Allow notifications in Chrome/browser site settings.',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: CityFixSpacing.md),
                  ],

                  // 4 KPI Cards (zero mock figures — computed from real session issues)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final textScale = MediaQuery.textScalerOf(
                        context,
                      ).scale(1);
                      final useFourAcross =
                          constraints.maxWidth >= 380 && textScale <= 1.15;

                      final kpiItems = <Widget>[
                        CityFixKpiCard(
                          label: 'Open',
                          value: '${stats.openCount}',
                          icon: CityFixIcons.warning,
                          accentColor: CityFixColors.critical,
                          compact: true,
                          onTap: () => context.go('/reports/pending'),
                        ),
                        CityFixKpiCard(
                          label: 'In Progress',
                          value: '${stats.inProgressCount}',
                          icon: CityFixIcons.forStatus(IssueStatus.inProgress),
                          accentColor: CityFixColors.secondaryAccent,
                          compact: true,
                          onTap: () => context.go('/reports/in-progress'),
                        ),
                        CityFixKpiCard(
                          label: 'Resolved',
                          value: '${stats.resolvedCount}',
                          icon: CityFixIcons.check,
                          accentColor: CityFixColors.success,
                          compact: true,
                          onTap: () => context.go('/reports/resolved'),
                        ),
                        CityFixKpiCard(
                          label: 'Total',
                          value: '${stats.totalCount}',
                          icon: CityFixIcons.issues,
                          accentColor: CityFixColors.purpleAccent,
                          compact: true,
                          onTap: () => context.go('/reports'),
                        ),
                      ];

                      if (useFourAcross) {
                        return Row(
                          children: <Widget>[
                            Expanded(child: kpiItems[0]),
                            const SizedBox(width: CityFixSpacing.xs),
                            Expanded(child: kpiItems[1]),
                            const SizedBox(width: CityFixSpacing.xs),
                            Expanded(child: kpiItems[2]),
                            const SizedBox(width: CityFixSpacing.xs),
                            Expanded(child: kpiItems[3]),
                          ],
                        );
                      }

                      return Column(
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(child: kpiItems[0]),
                              const SizedBox(width: CityFixSpacing.xs),
                              Expanded(child: kpiItems[1]),
                            ],
                          ),
                          const SizedBox(height: CityFixSpacing.xs),
                          Row(
                            children: <Widget>[
                              Expanded(child: kpiItems[2]),
                              const SizedBox(width: CityFixSpacing.xs),
                              Expanded(child: kpiItems[3]),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: CityFixSpacing.md),

                  // Search Bar -> Global Issue Search
                  CityFixSearchBar(
                    readOnly: true,
                    hintText: 'Search issues...',
                    onTap: () => context.push('/search'),
                    onFilterTap: () => context.push('/map/filters'),
                  ),
                  const SizedBox(height: CityFixSpacing.md),

                  // Interactive Live India Map Preview
                  CityFixMapView(
                    issues: issues,
                    controller: _mapController,
                    compactPreview: true,
                    height: 188,
                    emptyMessage: profile?.city != null
                        ? 'No civic issues reported in ${profile!.city} yet'
                        : 'No civic issues reported yet',
                    onExpandTap: () => context.go('/map'),
                    onIssueTap: (issue) => context.push('/issues/${issue.id}'),
                  ),
                  const SizedBox(height: CityFixSpacing.lg),

                  // Categories 3x2 Section
                  CityFixSectionHeader(
                    title: 'Categories',
                    actionLabel: 'View All',
                    onActionTap: () => context.push('/categories'),
                  ),
                  const SizedBox(height: CityFixSpacing.sm),
                  _CategoryThreeByTwoGrid(
                    counts: categoryCounts,
                    onCategoryTap: (category) =>
                        context.push('/issues/nearby?category=${category.id}'),
                  ),
                  const SizedBox(height: CityFixSpacing.lg),

                  // Nearby Issues Section
                  CityFixSectionHeader(
                    title: 'Nearby Issues',
                    actionLabel: 'See All',
                    onActionTap: () => context.push('/issues/nearby'),
                  ),
                  const SizedBox(height: CityFixSpacing.sm),
                  if (nearbyIssues.isEmpty)
                    CityFixEmptyState(
                      title: 'No nearby issues reported yet',
                      message:
                          'Reports you submit in this session will appear here and on the India map.',
                      icon: CityFixIcons.location,
                      actionLabel: 'Report an Issue',
                      onActionTap: () => context.push('/report'),
                      compact: true,
                    )
                  else
                    Column(
                      children: nearbyIssues.take(3).map((issue) {
                        final dist = DistanceUtils.formatDistance(
                          userCoords,
                          issue.location.coordinates,
                        );
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: CityFixSpacing.xs,
                          ),
                          child: CityFixIssueCard(
                            issue: issue,
                            distanceLabel: dist.isNotEmpty ? dist : null,
                            showUpvote: true,
                            onTap: () => context.push('/issues/${issue.id}'),
                            onUpvoteTap: () => ref
                                .read(issuesProvider.notifier)
                                .toggleUpvote(issue.id),
                          ),
                        );
                      }).toList(),
                    ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryThreeByTwoGrid extends StatelessWidget {
  const _CategoryThreeByTwoGrid({
    required this.counts,
    required this.onCategoryTap,
  });

  final Map<IssueCategory, int> counts;
  final ValueChanged<IssueCategory> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    const configs = CategoryConfig.defaults;
    return Column(
      children: <Widget>[
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List<Widget>.generate(3, (index) {
              final cfg = configs[index];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index < 2 ? CityFixSpacing.xs : 0,
                  ),
                  child: CityFixCategoryTile(
                    config: cfg,
                    count: counts[cfg.category],
                    onTap: () => onCategoryTap(cfg.category),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: CityFixSpacing.xs),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List<Widget>.generate(3, (index) {
              final cfg = configs[index + 3];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index < 2 ? CityFixSpacing.xs : 0,
                  ),
                  child: CityFixCategoryTile(
                    config: cfg,
                    count: counts[cfg.category],
                    onTap: () => onCategoryTap(cfg.category),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
