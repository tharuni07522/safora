import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/safora_models.dart';
import '../state/safora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/safora_card.dart';

/// Emergency SOS hub with two-step SOS activation, "I'm Safe" check-in,
/// universal emergency hotlines, and personal contacts CRUD.
class SosScreen extends StatelessWidget {
  const SosScreen({
    super.key,
    required this.controller,
    required this.onOpenSettings,
  });

  final SaforaController controller;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final sosActive = controller.profile.sosActive;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency SOS'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Settings',
            onPressed: onOpenSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: <Widget>[
          // SOS Activation Banner
          SaforaCard(
            padding: const EdgeInsets.all(20),
            color: sosActive
                ? SaforaTheme.criticalColor
                : SaforaTheme.criticalColor.withValues(alpha: 0.1),
            borderColor: SaforaTheme.criticalColor.withValues(alpha: 0.6),
            child: Column(
              children: <Widget>[
                Icon(
                  sosActive
                      ? Icons.warning_amber_rounded
                      : Icons.sos_rounded,
                  size: 46,
                  color: sosActive ? Colors.white : SaforaTheme.criticalColor,
                ),
                const SizedBox(height: 8),
                Text(
                  sosActive ? 'SOS Alert Is Active' : 'Need Urgent Help?',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: sosActive ? Colors.white : SaforaTheme.criticalColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  sosActive
                      ? 'Copy your pre-filled emergency message below and send it via SMS, WhatsApp, or phone call.'
                      : 'Activates an urgent status banner and prepares a copy-ready SOS message with your saved area.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: sosActive
                        ? Colors.white.withValues(alpha: 0.92)
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                if (sosActive)
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: <Widget>[
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: SaforaTheme.criticalColor,
                        ),
                        onPressed: () => _copyText(
                          context,
                          controller.buildSosMessage(),
                          'SOS message copied to clipboard',
                        ),
                        icon: const Icon(Icons.copy_rounded),
                        label: const Text('Copy SOS message'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white),
                        ),
                        onPressed: () => controller.setSosActive(false),
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Stand down'),
                      ),
                    ],
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: SaforaTheme.criticalColor,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _confirmSosActivation(context),
                      icon: const Icon(Icons.emergency_share_outlined),
                      label: const Text('Activate Emergency SOS'),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // "I'm Safe" Check-in Card
          SaforaCard(
            color: SaforaTheme.safeColor.withValues(alpha: 0.08),
            borderColor: SaforaTheme.safeColor.withValues(alpha: 0.3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.verified_user_outlined,
                      color: SaforaTheme.safeColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Quick "I\'m Safe" Check-In',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Create a timestamped safety message for family and save a local check-in record.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: SaforaTheme.safeColor,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _showCheckInDialog(context),
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('Record & copy "I\'m Safe"'),
                  ),
                ),
                if (controller.checkIns.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  Text(
                    'Last check-in: ${controller.checkIns.first.message}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Personal Emergency Contacts
          Row(
            children: <Widget>[
              Text(
                'My Emergency Contacts (${controller.contacts.length})',
                style: textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _showContactSheet(context),
                icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (controller.contacts.isEmpty)
            SaforaCard(
              onTap: () => _showContactSheet(context),
              child: const Row(
                children: <Widget>[
                  Icon(Icons.contacts_outlined, size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'No personal contacts saved yet. Tap to add a trusted family member or friend.',
                    ),
                  ),
                ],
              ),
            )
          else
            ...controller.contacts.map(
              (contact) => SaforaCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: <Widget>[
                    CircleAvatar(
                      backgroundColor: contact.isPrimary
                          ? SaforaTheme.criticalColor.withValues(alpha: 0.14)
                          : colorScheme.primaryContainer,
                      child: Icon(
                        contact.isPrimary
                            ? Icons.star_rounded
                            : Icons.person_outline,
                        color: contact.isPrimary
                            ? SaforaTheme.criticalColor
                            : colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            contact.isPrimary
                                ? '${contact.name} (Primary)'
                                : contact.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '${contact.relation} • ${contact.phone}',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Copy phone number',
                      icon: const Icon(Icons.copy_rounded, size: 20),
                      onPressed: () => _copyText(
                        context,
                        contact.phone,
                        'Copied ${contact.name}\'s number',
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit contact',
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      onPressed: () =>
                          _showContactSheet(context, existing: contact),
                    ),
                    IconButton(
                      tooltip: 'Delete contact',
                      icon: const Icon(Icons.delete_outline, size: 20),
                      onPressed: () => controller.deleteContact(contact.id),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 20),

          // Emergency Hotlines
          Text(
            'Emergency Helplines',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap copy and dial from your phone app. Numbers vary by country.',
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          ...controller.hotlines.map(
            (hotline) => SaforaCard(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              onTap: () => _copyText(
                context,
                hotline.number,
                'Copied ${hotline.label} (${hotline.number})',
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      hotline.icon,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          hotline.label,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          hotline.description,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    children: <Widget>[
                      Text(
                        hotline.number,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colorScheme.primary,
                        ),
                      ),
                      const Icon(Icons.copy_rounded, size: 14),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmSosActivation(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Activate SOS Alert?'),
          content: const Text(
            'This turns on the SOS status banner inside Safora and prepares an emergency message you can copy and share immediately. In a real emergency, call your local helpline right away.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: SaforaTheme.criticalColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                controller.setSosActive(true);
                Navigator.of(dialogContext).pop();
                _copyText(
                  context,
                  controller.buildSosMessage(),
                  'SOS activated & message copied',
                );
              },
              child: const Text('Activate SOS'),
            ),
          ],
        );
      },
    );
  }

  void _showCheckInDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => _CheckInDialog(
        controller: controller,
        onCopy: (message) => _copyText(
          context,
          message,
          'Check-in saved & message copied',
        ),
      ),
    );
  }

  void _showContactSheet(
    BuildContext context, {
    EmergencyContact? existing,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ContactSheet(
        controller: controller,
        existing: existing,
      ),
    );
  }

  Future<void> _copyText(
    BuildContext context,
    String text,
    String feedback,
  ) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(feedback)),
    );
  }
}

class _CheckInDialog extends StatefulWidget {
  const _CheckInDialog({
    required this.controller,
    required this.onCopy,
  });

  final SaforaController controller;
  final ValueChanged<String> onCopy;

  @override
  State<_CheckInDialog> createState() => _CheckInDialogState();
}

class _CheckInDialogState extends State<_CheckInDialog> {
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Send "I\'m Safe" Check-In'),
      content: TextField(
        controller: _noteController,
        textCapitalization: TextCapitalization.sentences,
        maxLines: 2,
        decoration: const InputDecoration(
          labelText: 'Optional note',
          hintText: 'e.g., At home with family, battery 70%',
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: SaforaTheme.safeColor,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            final record = widget.controller.recordSafeCheckIn(
              customNote: _noteController.text,
            );
            Navigator.of(context).pop();
            widget.onCopy(record.message);
          },
          child: const Text('Save & copy'),
        ),
      ],
    );
  }
}

class _ContactSheet extends StatefulWidget {
  const _ContactSheet({
    required this.controller,
    this.existing,
  });

  final SaforaController controller;
  final EmergencyContact? existing;

  @override
  State<_ContactSheet> createState() => _ContactSheetState();
}

class _ContactSheetState extends State<_ContactSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _relationController;
  late final TextEditingController _phoneController;
  late bool _isPrimary;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.existing?.name ?? '');
    _relationController =
        TextEditingController(text: widget.existing?.relation ?? '');
    _phoneController =
        TextEditingController(text: widget.existing?.phone ?? '');
    _isPrimary =
        widget.existing?.isPrimary ?? widget.controller.contacts.isEmpty;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _relationController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              widget.existing == null
                  ? 'Add Emergency Contact'
                  : 'Edit Emergency Contact',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Full name',
                hintText: 'e.g., Priya Sharma',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _relationController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Relationship',
                hintText: 'e.g., Parent, Neighbor, Friend',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                hintText: 'e.g., +91 98765 43210',
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Set as primary SOS contact'),
              value: _isPrimary,
              onChanged: (value) => setState(() => _isPrimary = value),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  if (_nameController.text.trim().isEmpty ||
                      _phoneController.text.trim().isEmpty) {
                    return;
                  }
                  widget.controller.saveContact(
                    existingId: widget.existing?.id,
                    name: _nameController.text,
                    relation: _relationController.text,
                    phone: _phoneController.text,
                    isPrimary: _isPrimary,
                  );
                  Navigator.of(context).pop();
                },
                child: Text(
                  widget.existing == null ? 'Save contact' : 'Update contact',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
