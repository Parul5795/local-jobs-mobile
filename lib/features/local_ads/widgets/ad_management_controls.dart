import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/route_names.dart';
import '../../auth/models/auth_state.dart';
import '../../auth/providers/auth_provider.dart';
import '../../localjobs/data/localjobs_repository.dart';
import '../../localjobs/models/localjobs_models.dart';
import '../../localjobs/models/localjobs_requests.dart';
import '../../localjobs/providers/localjobs_providers.dart';

class AdManagementControls extends ConsumerStatefulWidget {
  final ClassifiedAd ad;
  final ValueChanged<ClassifiedAd>? onAdChanged;

  const AdManagementControls({super.key, required this.ad, this.onAdChanged});

  @override
  ConsumerState<AdManagementControls> createState() =>
      _AdManagementControlsState();
}

class _AdManagementControlsState extends ConsumerState<AdManagementControls> {
  bool _busy = false;

  bool get _isOwner {
    final auth = ref.watch(authStateProvider);
    return auth is Authenticated && auth.user.id == widget.ad.userId;
  }

  @override
  Widget build(BuildContext context) {
    if (!_isOwner) return const SizedBox.shrink();
    final activate = !widget.ad.isActive;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: _busy ? null : _edit,
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit Advertisement'),
        ),
        activate
            ? FilledButton.icon(
                onPressed: _busy ? null : () => _changeStatus(true),
                icon: _busy
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.visibility_outlined),
                label: const Text('Reactivate Advertisement'),
              )
            : OutlinedButton.icon(
                onPressed: _busy ? null : () => _changeStatus(false),
                icon: const Icon(Icons.visibility_off_outlined),
                label: const Text('Deactivate Advertisement'),
              ),
      ],
    );
  }

  Future<void> _edit() async {
    final result = await context.pushNamed(
      RouteNames.localAdEdit,
      pathParameters: {'id': widget.ad.id},
      extra: widget.ad,
    );
    _invalidate();
    if (result is ClassifiedAd && mounted) widget.onAdChanged?.call(result);
  }

  Future<void> _changeStatus(bool activate) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          activate
              ? 'Reactivate this advertisement?'
              : 'Deactivate this advertisement?',
        ),
        content: Text(
          activate
              ? 'This advertisement will appear in public listings again.'
              : 'This advertisement will be removed from public listings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(activate ? 'Reactivate' : 'Deactivate'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final repository = ref.read(localJobsRepositoryProvider);
      final ClassifiedAd updated;
      if (activate) {
        updated = await repository.updateAd(
          widget.ad.id,
          AdWriteRequest.fromAd(widget.ad, isActive: true),
        );
      } else {
        await repository.deactivateAd(widget.ad.id);
        updated = widget.ad.copyWith(isActive: false);
      }
      _invalidate();
      widget.onAdChanged?.call(updated);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              activate
                  ? 'Advertisement reactivated.'
                  : 'Advertisement deactivated.',
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              activate
                  ? 'Could not reactivate this advertisement. Please try again.'
                  : 'Could not deactivate this advertisement. Please try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _invalidate() {
    ref.invalidate(myAdsProvider);
    ref.invalidate(localAdsFeedProvider);
    ref.invalidate(adDetailsProvider(widget.ad.id));
  }
}
