import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ListingContactActions extends StatelessWidget {
  final String contactPersonName;
  final String? contactMobileNumber;
  final bool allowPhoneCall;
  final bool allowWhatsApp;
  final Future<bool> Function(Uri uri)? launch;

  const ListingContactActions({
    super.key,
    required this.contactPersonName,
    required this.contactMobileNumber,
    required this.allowPhoneCall,
    required this.allowWhatsApp,
    this.launch,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Contact person', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 4),
      Text(
        contactPersonName.trim().isEmpty ? 'Contact person' : contactPersonName,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      if (allowPhoneCall || allowWhatsApp) ...[
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            if (allowPhoneCall)
              OutlinedButton.icon(
                onPressed: () => _open(context, call: true),
                icon: const Icon(Icons.call_outlined),
                label: const Text('Call'),
              ),
            if (allowWhatsApp)
              FilledButton.icon(
                onPressed: () => _open(context, call: false),
                icon: const Icon(Icons.chat_outlined),
                label: const Text('WhatsApp'),
              ),
          ],
        ),
      ],
    ],
  );

  Future<void> _open(BuildContext context, {required bool call}) async {
    final phone = contactMobileNumber?.trim() ?? '';
    if (phone.isEmpty) {
      _show(
        context,
        'Contact details are unavailable. Please try again later.',
      );
      return;
    }

    final uri = call
        ? Uri(scheme: 'tel', path: phone)
        : Uri.https('wa.me', '/${_whatsAppNumber(phone)}');
    try {
      final opened =
          await (launch?.call(uri) ??
              launchUrl(uri, mode: LaunchMode.externalApplication));
      if (!opened && context.mounted) {
        _show(
          context,
          call
              ? 'Could not open the phone dialer on this device.'
              : 'WhatsApp is unavailable on this device.',
        );
      }
    } catch (_) {
      if (context.mounted) {
        _show(
          context,
          call
              ? 'Could not open the phone dialer on this device.'
              : 'WhatsApp is unavailable on this device.',
        );
      }
    }
  }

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
