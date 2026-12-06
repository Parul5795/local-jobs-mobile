import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/network/api_exceptions.dart';
import '../localjobs/data/localjobs_repository.dart';

enum ContactListingType { job, ad }

class ListingContactActions extends ConsumerStatefulWidget {
  final String listingId;
  final ContactListingType listingType;
  final String contactPersonName;
  final bool allowPhoneCall;
  final bool allowWhatsApp;
  final Future<bool> Function(Uri uri)? launch;

  const ListingContactActions({
    super.key,
    required this.listingId,
    required this.listingType,
    required this.contactPersonName,
    required this.allowPhoneCall,
    required this.allowWhatsApp,
    this.launch,
  });

  @override
  ConsumerState<ListingContactActions> createState() =>
      _ListingContactActionsState();
}

class _ListingContactActionsState extends ConsumerState<ListingContactActions> {
  String? _loadingMethod;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Contact person', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 4),
      Text(
        widget.contactPersonName.trim().isEmpty
            ? 'Contact person'
            : widget.contactPersonName,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      if (widget.allowPhoneCall || widget.allowWhatsApp) ...[
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            if (widget.allowPhoneCall)
              OutlinedButton.icon(
                onPressed: _loadingMethod == null
                    ? () => _contact(context, method: 'Call')
                    : null,
                icon: _loadingMethod == 'Call'
                    ? const _ActionProgressIndicator()
                    : const Icon(Icons.call_outlined),
                label: const Text('Call'),
              ),
            if (widget.allowWhatsApp)
              FilledButton.icon(
                onPressed: _loadingMethod == null
                    ? () => _contact(context, method: 'WhatsApp')
                    : null,
                icon: _loadingMethod == 'WhatsApp'
                    ? const _ActionProgressIndicator()
                    : const Icon(Icons.chat_outlined),
                label: const Text('WhatsApp'),
              ),
          ],
        ),
      ],
    ],
  );

  Future<void> _contact(BuildContext context, {required String method}) async {
    setState(() => _loadingMethod = method);
    try {
      final repository = ref.read(localJobsRepositoryProvider);
      final result = switch (widget.listingType) {
        ContactListingType.job => await repository.contactJob(
          widget.listingId,
          method,
        ),
        ContactListingType.ad => await repository.contactAd(
          widget.listingId,
          method,
        ),
      };
      if (!context.mounted) return;
      final phone = result.contactMobileNumber?.trim() ?? '';
      if (phone.isEmpty) {
        _show(context, 'Contact details are unavailable for this listing.');
        return;
      }

      final uri = method == 'Call'
          ? Uri(scheme: 'tel', path: phone)
          : Uri.https('wa.me', '/${_whatsAppNumber(phone)}');
      final opened =
          await (widget.launch?.call(uri) ??
              launchUrl(uri, mode: LaunchMode.externalApplication));
      if (!opened && context.mounted) {
        _show(
          context,
          method == 'Call'
              ? 'Could not open the phone dialer on this device.'
              : 'WhatsApp is unavailable on this device.',
        );
      }
    } on ApiException catch (error) {
      if (context.mounted) _show(context, _apiErrorMessage(error));
    } catch (_) {
      if (context.mounted) {
        _show(
          context,
          'Could not start this contact action. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _loadingMethod = null);
    }
  }

  String _apiErrorMessage(ApiException error) => switch (error.statusCode) {
    401 => 'Please sign in again to contact this listing.',
    403 || 400 => 'This contact option is unavailable for this listing.',
    404 => 'This listing or its contact details are no longer available.',
    null => 'Could not reach the server. Check your connection and try again.',
    >= 500 =>
      'The contact service is temporarily unavailable. Try again later.',
    _ => 'Could not start this contact action. Please try again.',
  };

  String _whatsAppNumber(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.length == 10 ? '91$digits' : digits;
  }

  void _show(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ActionProgressIndicator extends StatelessWidget {
  const _ActionProgressIndicator();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 18,
    child: CircularProgressIndicator(strokeWidth: 2),
  );
}
