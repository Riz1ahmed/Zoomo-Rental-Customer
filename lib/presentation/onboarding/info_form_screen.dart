import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_customer/presentation/auth/session_actions.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:ebike_customer/domain/entities/client_model.dart';
import 'info_form_view.dart';
import '../../core/utils/validation_utils.dart';
import 'info_form_notifier.dart';
import 'package:ebike_customer/presentation/common/theme.dart';
import 'package:ebike_customer/presentation/auth/login_screen.dart';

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

  late final _fullNameCtrl =
      TextEditingController(text: widget.client.fullName);
  late final _phoneCtrl = TextEditingController(text: widget.client.phone);
  late final _addressCtrl = TextEditingController(text: widget.client.address);
  late final _referrerNameCtrl =
      TextEditingController(text: widget.client.referrerName);
  late final _referrerPhoneCtrl =
      TextEditingController(text: widget.client.referrerPhone);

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
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void _previewDocument(String label, File? file, String existingUrl) {
    Widget imageError(
        BuildContext context, Object error, StackTrace? stackTrace) {
      return const Center(child: Text('Unable to preview this document.'));
    }

    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (context) => Scaffold(
        appBar: AppBar(title: Text(label)),
        body: SizedBox.expand(
          child: InteractiveViewer(
            minScale: 1,
            maxScale: 6,
            child: file != null
                ? Image.file(file,
                    fit: BoxFit.contain,
                    cacheWidth: 2400,
                    errorBuilder: imageError)
                : Image.network(existingUrl,
                    fit: BoxFit.contain,
                    errorBuilder: imageError,
                    loadingBuilder: (context, child, progress) =>
                        progress == null
                            ? child
                            : const Center(child: CircularProgressIndicator())),
          ),
        ),
      ),
    ));
  }

  Widget _docPicker(DocumentView doc) {
    final label = doc.label;
    final file = doc.file;
    final existingUrl = doc.url;
    return InkWell(
      onTap: !doc.enabled
          ? null
          : () async {
              final f = await _pickFile();
              if (f != null && mounted) _notifier.selectDocument(doc.type, f);
            },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: doc.borderColor),
        ),
        child: Row(
          children: [
            Icon(doc.icon, color: doc.iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                    doc.subtitle,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Preview $label',
              onPressed: doc.canPreview
                  ? () => _previewDocument(label, file, existingUrl)
                  : null,
              icon: const Icon(Icons.visibility_outlined),
            ),
            if (file != null)
              IconButton(
                tooltip: 'Remove selection',
                onPressed: doc.enabled
                    ? () => _notifier.selectDocument(doc.type, null)
                    : null,
                icon: const Icon(Icons.close),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    await ref
        .read(sessionActionsProvider)
        .logout(username: widget.client.username);
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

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
      appBar: AppBar(
        title: const Text('Your Information'),
        actions: [
          IconButton(
              onPressed: _saving ? null : () => _logout(context),
              icon: const Icon(Icons.logout))
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              view.description,
              style: TextStyle(color: view.descriptionColor),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _fullNameCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Full Name'),
              validator: requiredText,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Phone Number'),
              keyboardType: TextInputType.phone,
              validator: requiredText,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Current Address'),
              maxLines: 2,
              validator: requiredText,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _referrerNameCtrl,
              enabled: !_saving,
              decoration:
                  const InputDecoration(labelText: 'Referer Name (Optional)'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _referrerPhoneCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(
                  labelText: 'Referer Phone Number (Optional)'),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 24),
            Text('Documents', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            const Text(
                'Choose clear and well-lit photos of the full documents.',
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            for (var i = 0; i < view.documents.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _docPicker(view.documents[i]),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 10),
                        Flexible(child: Text(view.savingMessage)),
                      ],
                    )
                  : Text(view.submitLabel),
            ),
          ],
        ),
      ),
    );
  }
}
