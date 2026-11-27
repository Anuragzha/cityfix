import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/services/image_picker_service.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 21: `/report/media` — Real `image_picker` selection & preview with error handling.
class MediaSelectionScreen extends ConsumerStatefulWidget {
  const MediaSelectionScreen({super.key});

  @override
  ConsumerState<MediaSelectionScreen> createState() =>
      _MediaSelectionScreenState();
}

class _MediaSelectionScreenState extends ConsumerState<MediaSelectionScreen> {
  bool _isPicking = false;
  String? _errorMessage;

  Future<void> _pickMedia(ImageSource source) async {
    final currentCount = ref.read(reportDraftProvider).mediaItems.length;
    if (currentCount >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Maximum 3 compressed photos can be attached per report.',
          ),
        ),
      );
      return;
    }
    setState(() {
      _isPicking = true;
      _errorMessage = null;
    });
    try {
      final media = await ref
          .read(mediaStoreProvider.notifier)
          .pickAndStore(source: source);
      if (!mounted) return;
      if (media != null) {
        ref.read(reportDraftProvider.notifier).addMedia(media);
      }
    } on ImageSelectionException catch (error) {
      if (mounted) {
        setState(() => _errorMessage = error.message);
      }
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaItems = ref.watch(reportDraftProvider).mediaItems;

    return CitizenPageScaffold(
      title: 'Photo Evidence',
      bottomBar: CityFixButton(
        label: mediaItems.isEmpty ? 'Back to Report' : 'Use Selected Photos',
        isExpanded: true,
        size: CityFixButtonSize.large,
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/report');
          }
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'Attach Issue Photos',
              style: CityFixTypography.headlineSmall,
            ),
            const SizedBox(height: CityFixSpacing.xxs),
            const Text(
              'Clear photos help municipal inspection crews verify location and severity quickly.',
              style: CityFixTypography.bodyMedium,
            ),
            const SizedBox(height: CityFixSpacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: CityFixButton(
                    label: 'Take Photo',
                    icon: CityFixIcons.camera,
                    variant: CityFixButtonVariant.secondary,
                    isLoading: _isPicking,
                    onPressed: () => _pickMedia(ImageSource.camera),
                  ),
                ),
                const SizedBox(width: CityFixSpacing.xs),
                Expanded(
                  child: CityFixButton(
                    label: 'Gallery',
                    icon: CityFixIcons.gallery,
                    isLoading: _isPicking,
                    onPressed: () => _pickMedia(ImageSource.gallery),
                  ),
                ),
              ],
            ),
            if (_errorMessage != null) ...<Widget>[
              const SizedBox(height: CityFixSpacing.md),
              CityFixErrorState(
                title: 'Unable to Select Photo',
                message: _errorMessage!,
                compact: true,
                onRetry: () => setState(() => _errorMessage = null),
                retryLabel: 'Dismiss',
              ),
            ],
            const SizedBox(height: CityFixSpacing.lg),
            if (mediaItems.isEmpty)
              const CityFixEmptyState(
                title: 'No photos selected yet',
                message:
                    'Choose a photo from your gallery or capture one with the camera.',
                icon: CityFixIcons.gallery,
              )
            else
              Column(
                children: mediaItems.map((media) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: CityFixSpacing.sm),
                    child: CityFixCard(
                      padding: const EdgeInsets.all(CityFixSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          ClipRRect(
                            borderRadius: CityFixRadii.badgeRadius,
                            child: SizedBox(
                              height: 180,
                              child: media.bytes != null
                                  ? Image.memory(
                                      media.bytes!,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      color: CityFixColors.secondaryBg,
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        CityFixIcons.gallery,
                                        size: 36,
                                        color: CityFixColors.primaryAccent,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: CityFixSpacing.sm),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      media.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: CityFixTypography.titleSmall,
                                    ),
                                    Text(
                                      '${media.sourceLabel} • ${media.formattedSize}',
                                      style: CityFixTypography.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Remove photo',
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: CityFixColors.critical,
                                ),
                                onPressed: () => ref
                                    .read(reportDraftProvider.notifier)
                                    .removeMedia(media.id),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}
