import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../models/client_model.dart';
import '../services/firestore_service.dart';
import '../services/session.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import 'image_util.dart';
import 'login_screen.dart';

class InfoFormScreen extends StatefulWidget {
  final ClientModel client;

  const InfoFormScreen({super.key, required this.client});

  @override
  State<InfoFormScreen> createState() => _InfoFormScreenState();
}

class _InfoFormScreenState extends State<InfoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _firestore = FirestoreService();
  late final _storage = StorageService();
  bool _saving = false;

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

  File? _passportFile;
  File? _recepisseFile;
  File? _domicileFile;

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
    final client = widget.client;
    if ((_passportFile == null && client.passportUrl.isEmpty) ||
        (_recepisseFile == null && client.recepisseUrl.isEmpty) ||
        (_domicileFile == null && client.domicileUrl.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All three documents are required.')),
      );
      return;
    }

    final clientId = client.id;
    final replacements = {
      'passport': _passportFile,
      'recepisse': _recepisseFile,
      'domicile': _domicileFile,
    };
    final fields = <String, dynamic>{
      'fullName': _fullNameCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim(),
      'address': _addressCtrl.text.trim(),
      'referrerName': _referrerNameCtrl.text.trim(),
      'referrerPhone': _referrerPhoneCtrl.text.trim(),
    };
    final uploadedUrls = <String, String>{};
    bool writeAttempted = false;
    setState(() => _saving = true);
    try {
      for (final entry in replacements.entries) {
        final file = entry.value;
        if (file == null) continue;
        final bytes = await ImageUtil.prepareDocumentForUpload(file);
        if (!mounted) throw InfoSubmissionClosedException();
        uploadedUrls['${entry.key}Url'] = await _storage.uploadDocument(
          clientId: clientId,
          docType: entry.key,
          bytes: bytes,
        );
      }

      if (!mounted) throw InfoSubmissionClosedException();
      writeAttempted = true;
      final replacedUrls = await _firestore.submitInfo(clientId, {
        ...fields,
        ...uploadedUrls,
      });

      // Old files remain available until the new URLs have been committed.
      for (final url in replacedUrls) {
        await _storage.deleteDocument(clientId, url);
      }
      if (!mounted) return;
      setState(() {
        _passportFile = null;
        _recepisseFile = null;
        _domicileFile = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(client.status == ClientStatus.pendingConfirmation
            ? 'Information updated.'
            : 'Information submitted. Awaiting admin approval.'),
      ));
    } catch (e) {
      await _cleanupFailedUploads(
        clientId,
        uploadedUrls.values,
        writeAttempted && e is! InfoSubmissionClosedException,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _cleanupFailedUploads(
    String clientId,
    Iterable<String> urls,
    bool checkReferences,
  ) async {
    if (urls.isEmpty) return;
    var referenced = <String>{};
    if (checkReferences) {
      try {
        referenced = await _firestore.getDocumentUrls(clientId);
      } catch (_) {
        // If the commit outcome cannot be checked, keep the files so a
        // committed document never points to a deleted image.
        return;
      }
    }
    for (final url in urls) {
      if (!referenced.contains(url)) await _storage.deleteDocument(clientId, url);
    }
  }

  Widget _docPicker({
    required String label,
    required File? file,
    required String existingUrl,
    required VoidCallback onPick,
    required VoidCallback onClear,
  }) {
    final hasDocument = file != null || existingUrl.isNotEmpty;
    return InkWell(
      onTap: _saving ? null : onPick,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: hasDocument ? AppColors.primary : AppColors.border),
        ),
        child: Row(
          children: [
            Icon(hasDocument ? Icons.check_circle : Icons.upload_file,
                color:
                    hasDocument ? AppColors.primary : AppColors.textSecondary),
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
                    file != null
                        ? file.path.split('/').last
                        : existingUrl.isNotEmpty
                            ? 'Uploaded · Tap to replace'
                            : 'Select an image',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (file != null)
              IconButton(
                tooltip: 'Remove selection',
                onPressed: _saving ? null : onClear,
                icon: const Icon(Icons.close),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    await Session.instance.logout();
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
    final awaitingApproval = widget.client.status == ClientStatus.pendingConfirmation;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Information'),
        actions: [
          IconButton(
              onPressed: _saving ? null : () => _logout(context), icon: const Icon(Icons.logout))
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              awaitingApproval
                  ? 'Your information is awaiting admin approval. You can update your information and documents until it is approved.'
                  : 'Please provide the following information before starting your rental. '
                      'After you submit, the admin will confirm and your dashboard will be activated.',
              style: TextStyle(color: awaitingApproval ? AppColors.warning : AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _fullNameCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Full Name'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Phone Number'),
              keyboardType: TextInputType.phone,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressCtrl,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Current Address'),
              maxLines: 2,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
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
            const Text('Choose clear and well-lit photos of the full documents.',
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            _docPicker(
              label: 'Passport Copy',
              file: _passportFile,
              existingUrl: widget.client.passportUrl,
              onClear: () => setState(() => _passportFile = null),
              onPick: () async {
                final f = await _pickFile();
                if (f != null && mounted && !_saving) setState(() => _passportFile = f);
              },
            ),
            const SizedBox(height: 10),
            _docPicker(
              label: 'Récépissé / Séjour Copy',
              file: _recepisseFile,
              existingUrl: widget.client.recepisseUrl,
              onClear: () => setState(() => _recepisseFile = null),
              onPick: () async {
                final f = await _pickFile();
                if (f != null && mounted && !_saving) setState(() => _recepisseFile = f);
              },
            ),
            const SizedBox(height: 10),
            _docPicker(
              label: 'Domicile / Proof of Address',
              file: _domicileFile,
              existingUrl: widget.client.domicileUrl,
              onClear: () => setState(() => _domicileFile = null),
              onPick: () async {
                final f = await _pickFile();
                if (f != null && mounted && !_saving) setState(() => _domicileFile = f);
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.black))
                  : Text(awaitingApproval ? 'Update' : 'Submit'),
            ),
          ],
        ),
      ),
    );
  }
}
