// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../services/emergency_contacts_service.dart';
import '../services/language_service.dart';

/// Shared stateful dialog for adding a trusted contact so controllers are cleanly
/// owned and disposed after the dialog route completes its exit animation.
class AddTrustedContactDialog extends StatefulWidget {
  final EmergencyContactsService contactsService;

  const AddTrustedContactDialog({super.key, required this.contactsService});

  @override
  State<AddTrustedContactDialog> createState() => _AddTrustedContactDialogState();
}

class _AddTrustedContactDialogState extends State<AddTrustedContactDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _relationCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _relationCtrl = TextEditingController(text: 'Trusted Contact');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _relationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleController.l10nOf(context);

    return AlertDialog(
      title: Text(l10n.contactDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const ValueKey('sos_add_contact_name'),
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: l10n.contactDialogNameLabel,
                hintText: l10n.contactDialogNameHint,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('sos_add_contact_phone'),
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.contactDialogPhoneLabel,
                hintText: l10n.registerPhoneHint,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _relationCtrl,
              decoration: InputDecoration(
                labelText: l10n.contactDialogRelationLabel,
                hintText: l10n.contactDialogRelationHint,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            FocusScope.of(context).unfocus();
            Navigator.pop(context);
          },
          child: Text(l10n.commonCancel),
        ),
        ElevatedButton(
          key: const ValueKey('sos_add_contact_save'),
          onPressed: () {
            if (_nameCtrl.text.trim().isNotEmpty &&
                _phoneCtrl.text.trim().isNotEmpty) {
              widget.contactsService.addContact(
                name: _nameCtrl.text,
                phone: _phoneCtrl.text,
                relation: _relationCtrl.text,
              );
              FocusScope.of(context).unfocus();
              Navigator.pop(context);
            }
          },
          child: Text(l10n.contactDialogSave),
        ),
      ],
    );
  }
}
