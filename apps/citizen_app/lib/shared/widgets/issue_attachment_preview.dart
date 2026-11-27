import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';
import '../../core/utils/image_compression.dart';

/// Renders an issue's user-uploaded photo attachment if present in session
/// memory, or a clean category-tinted visual placeholder when no photo exists.
class IssueAttachmentPreview extends ConsumerWidget {
  const IssueAttachmentPreview({
    required this.issue,
    super.key,
    this.height = 190,
    this.compact = false,
  });

  final CivicIssue issue;
  final double height;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mediaStore = ref.watch(mediaStoreProvider);
    final categoryConfig = CategoryConfig.forCategory(issue.category);

    for (final item in issue.attachmentUrls) {
      final media = mediaStore[item];
      if (media != null && media.bytes != null) {
        return ClipRRect(
          borderRadius: CityFixRadii.cardRadius,
          child: SizedBox(
            width: compact ? null : double.infinity,
            height: compact ? null : height,
            child: Image.memory(
              media.bytes!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _CategoryPlaceholder(
                    config: categoryConfig,
                    height: height,
                    compact: compact,
                    hasUnresolvedMedia: true,
                  ),
            ),
          ),
        );
      }
      final decodedBytes = tryDecodeImageDataUri(item);
      if (decodedBytes != null) {
        return ClipRRect(
          borderRadius: CityFixRadii.cardRadius,
          child: SizedBox(
            width: compact ? null : double.infinity,
            height: compact ? null : height,
            child: Image.memory(
              decodedBytes,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _CategoryPlaceholder(
                    config: categoryConfig,
                    height: height,
                    compact: compact,
                    hasUnresolvedMedia: true,
                  ),
            ),
          ),
        );
      }
      if (item.startsWith('http://') || item.startsWith('https://')) {
        return ClipRRect(
          borderRadius: CityFixRadii.cardRadius,
          child: SizedBox(
            width: compact ? null : double.infinity,
            height: compact ? null : height,
            child: Image.network(
              item,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _CategoryPlaceholder(
                    config: categoryConfig,
                    height: height,
                    compact: compact,
                    hasUnresolvedMedia: true,
                  ),
            ),
          ),
        );
      }
    }

    return _CategoryPlaceholder(
      config: categoryConfig,
      height: height,
      compact: compact,
      hasUnresolvedMedia: issue.attachmentUrls.isNotEmpty,
    );
  }
}

class _CategoryPlaceholder extends StatelessWidget {
  const _CategoryPlaceholder({
    required this.config,
    required this.height,
    required this.compact,
    required this.hasUnresolvedMedia,
  });

  final CategoryConfig config;
  final double height;
  final bool compact;
  final bool hasUnresolvedMedia;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Container(
        decoration: BoxDecoration(
          color: CityFixColors.tint(config.color, 0.14),
          borderRadius: CityFixRadii.badgeRadius,
          border: Border.all(
            color: CityFixColors.borderTint(config.color, 0.3),
          ),
        ),
        alignment: Alignment.center,
        child: Icon(config.icon, color: config.color, size: 24),
      );
    }

    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: CityFixColors.secondaryBg,
        borderRadius: CityFixRadii.cardRadius,
        border: Border.all(color: CityFixColors.border),
      ),
      padding: const EdgeInsets.all(CityFixSpacing.md),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: CityFixColors.tint(config.color, 0.16),
              borderRadius: CityFixRadii.cardRadius,
              border: Border.all(
                color: CityFixColors.borderTint(config.color, 0.35),
              ),
            ),
            child: Icon(config.icon, color: config.color, size: 26),
          ),
          const SizedBox(height: CityFixSpacing.xs),
          Text(
            hasUnresolvedMedia
                ? 'Photo attachment reference recorded'
                : 'No photo uploaded for this report',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: CityFixTypography.bodySmall.copyWith(
              color: CityFixColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
