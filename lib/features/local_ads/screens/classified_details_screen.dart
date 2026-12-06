import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/local_navigation_bar.dart';
import '../../contacts/listing_contact_actions.dart';
import '../../jobs/widgets/job_status_badge.dart';
import '../../localjobs/models/localjobs_models.dart';
import '../../localjobs/providers/localjobs_providers.dart';
import '../widgets/ad_management_controls.dart';

class ClassifiedDetailsScreen extends ConsumerStatefulWidget {
  final String adId;
  final ClassifiedAd? initialAd;

  const ClassifiedDetailsScreen({
    super.key,
    required this.adId,
    this.initialAd,
  });

  @override
  ConsumerState<ClassifiedDetailsScreen> createState() =>
      _ClassifiedDetailsScreenState();
}

class _ClassifiedDetailsScreenState
    extends ConsumerState<ClassifiedDetailsScreen> {
  ClassifiedAd? _updatedAd;

  @override
  Widget build(BuildContext context) {
    final initialHasContactNumber =
        widget.initialAd?.contactMobileNumber?.isNotEmpty == true;
    final AsyncValue<ClassifiedAd> ad = _updatedAd != null
        ? AsyncData(_updatedAd!)
        : initialHasContactNumber
        ? AsyncData(widget.initialAd!)
        : ref.watch(adDetailsProvider(widget.adId));

    return Scaffold(
      appBar: AppBar(title: const Text('Classified details')),
      bottomNavigationBar: const LocalNavigationBar(selectedIndex: 2),
      body: ad.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('This classified could not be loaded.'),
              TextButton(
                onPressed: () => ref.invalidate(adDetailsProvider(widget.adId)),
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
        data: (item) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (item.imageUrls.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      item.imageUrls.first,
                      height: 220,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox(
                        height: 160,
                        child: Center(
                          child: Icon(Icons.image_not_supported_outlined),
                        ),
                      ),
                    ),
                  ),
                Text(
                  item.title.toUpperCase(),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                JobStatusBadge(isActive: item.isActive),
                const SizedBox(height: 8),
                Text('${item.location} ? ${item.postedAt}'),
                const SizedBox(height: 14),
                Chip(
                  label: Text(item.categoryName),
                  visualDensity: VisualDensity.compact,
                ),
                if (item.price != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    item.priceLabel,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  item.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 20),
                Text(
                  'Posted by ${item.userName}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                ListingContactActions(
                  listingId: item.id,
                  listingType: ContactListingType.ad,
                  contactPersonName: item.contactPersonName,
                  allowPhoneCall: item.allowPhoneCall,
                  allowWhatsApp: item.allowWhatsApp,
                ),
                if (item.imageUrls.length > 1) ...[
                  const SizedBox(height: 16),
                  for (final url in item.imageUrls.skip(1))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          url,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 20),
                AdManagementControls(
                  ad: item,
                  onAdChanged: (updated) =>
                      setState(() => _updatedAd = updated),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
