import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/distance_utils.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 15: `/issues/nearby` — Nearby civic issues sorted by distance from user's India PIN/location.
class NearbyIssuesScreen extends ConsumerStatefulWidget {
  const NearbyIssuesScreen({super.key, this.initialCategoryId});

  final String? initialCategoryId;

  @override
  ConsumerState<NearbyIssuesScreen> createState() => _NearbyIssuesScreenState();
}

class _NearbyIssuesScreenState extends ConsumerState<NearbyIssuesScreen> {
  IssueCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    if (widget.initialCategoryId != null &&
        widget.initialCategoryId!.isNotEmpty) {
      _selectedCategory = IssueCategory.fromId(widget.initialCategoryId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nearby = ref.watch(nearbyIssuesProvider);
    final profile = ref.watch(userProfileProvider);
    final userCoords = ref.watch(userLocationCoordinatesProvider);

    final visible = _selectedCategory == null
        ? nearby
        : nearby.where((i) => i.category == _selectedCategory).toList();

    return CitizenPageScaffold(
      title: 'Nearby Issues',
      actions: <Widget>[
        IconButton(
          tooltip: 'Search',
          icon: const Icon(CityFixIcons.search),
          onPressed: () => context.push('/search'),
        ),
      ],
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              CityFixSpacing.md,
              CityFixSpacing.xs,
              CityFixSpacing.md,
              CityFixSpacing.xs,
            ),
            child: CityFixCard(
              variant: CityFixCardVariant.subtle,
              padding: const EdgeInsets.symmetric(
                horizontal: CityFixSpacing.sm,
                vertical: CityFixSpacing.xs,
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    CityFixIcons.location,
                    size: 18,
                    color: CityFixColors.primaryAccent,
                  ),
                  const SizedBox(width: CityFixSpacing.xs),
                  Expanded(
                    child: Text(
                      profile?.city != null
                          ? 'Centered on ${profile!.city}, ${profile.state ?? ''} (${profile.pinCode ?? ''})'
                          : 'Set your Indian PIN code to rank nearest issues.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CityFixTypography.bodySmall.copyWith(
                        color: CityFixColors.textPrimary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/setup/pincode'),
                    child: Text(
                      profile?.pinCode != null ? 'Change' : 'Set PIN',
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: CityFixSpacing.md,
              ),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: CityFixSpacing.xs),
                  child: CityFixFilterChip(
                    label: 'All',
                    count: nearby.length,
                    isSelected: _selectedCategory == null,
                    onTap: () => setState(() => _selectedCategory = null),
                  ),
                ),
                ...CategoryConfig.defaults.map((cfg) {
                  final catCount = nearby
                      .where((i) => i.category == cfg.category)
                      .length;
                  return Padding(
                    padding: const EdgeInsets.only(right: CityFixSpacing.xs),
                    child: CityFixFilterChip(
                      label: cfg.label,
                      count: catCount,
                      icon: cfg.icon,
                      isSelected: _selectedCategory == cfg.category,
                      onTap: () => setState(() {
                        _selectedCategory = _selectedCategory == cfg.category
                            ? null
                            : cfg.category;
                      }),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: CityFixSpacing.xs),
          Expanded(
            child: visible.isEmpty
                ? SingleChildScrollView(
                    padding: const EdgeInsets.all(CityFixSpacing.lg),
                    child: CityFixEmptyState(
                      title: 'No nearby issues reported yet',
                      message: _selectedCategory != null
                          ? 'No reports exist for ${_selectedCategory!.label} right now.'
                          : 'When citizens report issues nearby, they will appear here ranked by distance.',
                      icon: CityFixIcons.location,
                      actionLabel: _selectedCategory != null
                          ? 'Show All Categories'
                          : 'Report an Issue',
                      onActionTap: _selectedCategory != null
                          ? () => setState(() => _selectedCategory = null)
                          : () => context.push('/report'),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(CityFixSpacing.md),
                    itemCount: visible.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: CityFixSpacing.xs),
                    itemBuilder: (context, index) {
                      final issue = visible[index];
                      final dist = DistanceUtils.formatDistance(
                        userCoords,
                        issue.location.coordinates,
                      );
                      return CityFixIssueCard(
                        issue: issue,
                        distanceLabel: dist.isNotEmpty ? dist : null,
                        showUpvote: true,
                        onTap: () => context.push('/issues/${issue.id}'),
                        onUpvoteTap: () => ref
                            .read(issuesProvider.notifier)
                            .toggleUpvote(issue.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
