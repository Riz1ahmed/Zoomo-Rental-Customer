import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_customer/presentation/auth/session_actions.dart';

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:ebike_customer/domain/entities/client_model.dart';

import 'info_form_view.dart';
import 'info_form_feedback.dart';
import '../../core/utils/validation_utils.dart';
import '../../core/utils/phone_number_utils.dart';
import 'info_form_notifier.dart';
import '../common/rental_design.dart';
import '../common/widgets/rental_header.dart';
import '../common/widgets/rental_primary_button.dart';
import '../common/widgets/rental_form_field.dart';
import '../common/widgets/phone_number_formatter.dart';
import '../common/widgets/rental_surface.dart';

import '../auth/confirm_logout.dart';

class InfoFormScreen extends ConsumerStatefulWidget {
  final ClientModel client;

  const InfoFormScreen({super.key, required this.client});

  @override
  ConsumerState<InfoFormScreen> createState() => _InfoFormScreenState();
}

class _InfoFormScreenState extends ConsumerState<InfoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  InfoFormView get _view => ref.read(infoFormViewProvider(widget.client));
  InfoFormNotifier get _notifier =>
      ref.read(infoFormProvider(widget.client.id).notifier);
  bool get _saving => _view.saving;

  late final _fullNameCtrl = TextEditingController(
    text: widget.client.fullName,
  );
  late final _phoneCtrl = TextEditingController(text: widget.client.phone);
  late final _addressCtrl = TextEditingController(text: widget.client.address);
  late final _referrerNameCtrl = TextEditingController(
    text: widget.client.referrerName,
  );
  late final _referrerPhoneCtrl = TextEditingController(
    text: widget.client.referrerPhone,
  );

  // Note: bike number, battery numbers, and rental amount stay out of this
  // form on purpose — only the admin sets those.

  Future<File?> _pickFile() async {
    final result = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
    );
    final path = result?.path;
    return path == null ? null : File(path);
  }

  Future<void> _submit() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;
    try {
      final message = await _notifier.submitForm(
        client: widget.client,
        fields: {
          'fullName': _fullNameCtrl.text,
          'phone': _phoneCtrl.text,
          'address': _addressCtrl.text,
          'referrerName': _referrerNameCtrl.text,
          'referrerPhone': _referrerPhoneCtrl.text,
        },
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(informationSaveFailed)));
    }
  }

  void _previewDocument(String label, File? file, String existingUrl) {
    Widget imageError(
      BuildContext context,
      Object error,
      StackTrace? stackTrace,
    ) {
      return const Center(child: Text('Unable to preview this document.'));
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: RentalHeader(title: label, showBack: true),
          body: SafeArea(
            top: false,
            child: SizedBox.expand(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 6,
                child: file != null
                    ? Image.file(
                        file,
                        fit: BoxFit.contain,
                        cacheWidth: 2400,
                        errorBuilder: imageError,
                      )
                    : Image.network(
                        existingUrl,
                        fit: BoxFit.contain,
                        errorBuilder: imageError,
                        loadingBuilder: (context, child, progress) =>
                            progress == null
                            ? child
                            : const Center(child: CircularProgressIndicator()),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _docPicker(DocumentView doc) {
    final label = doc.label;
    final file = doc.file;
    final existingUrl = doc.url;
    return RentalSurface(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      borderColor: doc.borderColor,
      onTap: !doc.enabled
          ? null
          : () async {
              try {
                final f = await _pickFile();
                if (f != null && mounted) _notifier.selectDocument(doc.type, f);
              } catch (_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      "Couldn't open your photos. Please try again.",
                    ),
                  ),
                );
              }
            },
      child: Row(
        children: [
          Icon(doc.icon, color: RentalDesign.green, size: 27),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: RentalDesign.ink,
                  ),
                ),
                Text(
                  doc.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: RentalDesign.muted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Preview $label',
            onPressed: doc.canPreview
                ? () => _previewDocument(label, file, existingUrl)
                : null,
            icon: const Icon(Icons.visibility_outlined, size: 20),
          ),
          if (file != null)
            IconButton(
              tooltip: 'Remove selection',
              onPressed: doc.enabled
                  ? () => _notifier.selectDocument(doc.type, null)
                  : null,
              icon: const Icon(Icons.close, size: 20),
            ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) => confirmLogout(
    context,
    logout: () => ref
        .read(sessionActionsProvider)
        .logout(username: widget.client.username),
  );

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _referrerNameCtrl.dispose();
    _referrerPhoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(infoFormViewProvider(widget.client));
    return Scaffold(
      appBar: RentalHeader(
        title: 'Your Information',
        action: RentalIconAction(
          icon: Icons.logout,
          tooltip: 'Logout',
          onPressed: _saving ? null : () => _logout(context),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              if (view.heading != null) ...[
                Text(
                  view.heading!,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: view.headingColor,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Text(
                view.description,
                style: TextStyle(fontSize: 13, color: view.descriptionColor),
              ),
              const SizedBox(height: 12),
              RentalSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Personal information',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    RentalFormField(
                      label: 'Full Name',
                      hint: 'Enter full name',
                      controller: _fullNameCtrl,
                      enabled: !_saving,
                      validator: requiredText,
                    ),
                    const SizedBox(height: 6),
                    RentalFormField(
                      label: 'Phone Number',
                      hint: 'Enter phone number',
                      controller: _phoneCtrl,
                      enabled: !_saving,
                      keyboardType: TextInputType.phone,
                      inputFormatters: const [PhoneNumberFormatter()],
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) => phoneNumberError(
                        value,
                        isRequired: true,
                        unchangedLegacyValue: widget.client.awaitingApproval
                            ? widget.client.phone
                            : null,
                      ),
                    ),
                    const SizedBox(height: 6),
                    RentalFormField(
                      label: 'Current Address',
                      hint: 'Enter your address',
                      controller: _addressCtrl,
                      enabled: !_saving,
                      maxLines: 2,
                      validator: requiredText,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              RentalSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Referrer (optional)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    RentalFormField(
                      label: 'Referrer name',
                      hint: 'Enter name',
                      controller: _referrerNameCtrl,
                      enabled: !_saving,
                    ),
                    const SizedBox(height: 6),
                    RentalFormField(
                      label: 'Referrer phone number',
                      hint: 'Enter phone number',
                      controller: _referrerPhoneCtrl,
                      enabled: !_saving,
                      keyboardType: TextInputType.phone,
                      inputFormatters: const [PhoneNumberFormatter()],
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) => phoneNumberError(
                        value,
                        unchangedLegacyValue: widget.client.awaitingApproval
                            ? widget.client.referrerPhone
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Documents',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const Text(
                'Upload clear, well-lit photos of the full documents.',
                style: TextStyle(fontSize: 12, color: RentalDesign.muted),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < view.documents.length; i++) ...[
                if (i > 0) const SizedBox(height: 6),
                _docPicker(view.documents[i]),
              ],
              const SizedBox(height: 16),
              RentalPrimaryButton(
                label: view.submitLabel,
                loading: _saving,
                loadingLabel: view.savingMessage,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
