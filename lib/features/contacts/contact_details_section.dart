import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ContactDetailsSection extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController mobileController;
  final bool allowPhoneCall;
  final bool allowWhatsApp;
  final ValueChanged<bool> onPhoneCallChanged;
  final ValueChanged<bool> onWhatsAppChanged;

  const ContactDetailsSection({
    super.key,
    required this.nameController,
    required this.mobileController,
    required this.allowPhoneCall,
    required this.allowWhatsApp,
    required this.onPhoneCallChanged,
    required this.onWhatsAppChanged,
  });

  static final RegExp _indianMobile = RegExp(r'^(?:\+91)?[6-9]\d{9}$');

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Contact details', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      TextFormField(
        controller: nameController,
        maxLength: 100,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Contact person name'),
        validator: (value) => value == null || value.trim().isEmpty
            ? 'Enter a contact person name'
            : value.trim().length > 100
            ? 'Name must be 100 characters or fewer'
            : null,
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: mobileController,
        keyboardType: TextInputType.phone,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
          LengthLimitingTextInputFormatter(13),
        ],
        decoration: const InputDecoration(
          labelText: 'Contact mobile number',
          hintText: '9876543210 or +919876543210',
        ),
        validator: (value) {
          final mobile = value?.trim() ?? '';
          if (mobile.isEmpty) return 'Enter a contact mobile number';
          if (!_indianMobile.hasMatch(mobile)) {
            return 'Enter a valid Indian 10-digit mobile number, optionally with +91';
          }
          return null;
        },
      ),
      const SizedBox(height: 8),
      FormField<bool>(
        initialValue: allowPhoneCall || allowWhatsApp,
        validator: (_) => allowPhoneCall || allowWhatsApp
            ? null
            : 'Choose at least one contact method',
        builder: (field) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: allowPhoneCall,
              title: const Text('Allow phone calls'),
              onChanged: (value) {
                final selected = value ?? false;
                onPhoneCallChanged(selected);
                field.didChange(selected || allowWhatsApp);
              },
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: allowWhatsApp,
              title: const Text('Allow WhatsApp'),
              onChanged: (value) {
                final selected = value ?? false;
                onWhatsAppChanged(selected);
                field.didChange(allowPhoneCall || selected);
              },
            ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 12, bottom: 8),
                child: Text(
                  field.errorText!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
