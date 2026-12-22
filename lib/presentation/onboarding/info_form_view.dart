import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/client_model.dart';
import '../common/theme.dart';
import 'info_form_notifier.dart';

class DocumentView {
  final String type, label, url;
  final File? file;
  final bool enabled;
  DocumentView(this.type, this.label, this.url, this.file, this.enabled);
  bool get hasDocument => file != null || url.isNotEmpty;
  bool get canPreview => enabled && hasDocument;
  String get subtitle => file != null
      ? file!.path.split('/').last
      : url.isNotEmpty
          ? 'Uploaded · Tap to replace'
          : 'Select an image';
  Color get borderColor => hasDocument ? AppColors.primary : AppColors.border;
  IconData get icon => hasDocument ? Icons.check_circle : Icons.upload_file;
  Color get iconColor =>
      hasDocument ? AppColors.primary : AppColors.textSecondary;
}

class InfoFormView {
  final bool saving, awaitingApproval;
  final String savingMessage;
  final String? submissionId;
  final List<DocumentView> documents;
  InfoFormView._(this.saving, this.awaitingApproval, this.savingMessage,
      this.submissionId, this.documents);
  factory InfoFormView.from(ClientModel client, InfoFormState state) {
    final confirmed = state.confirmedFor(client.infoSubmissionId);
    return InfoFormView._(
        state.saving,
        client.awaitingApproval || confirmed != null,
        state.savingMessage,
        confirmed?.submissionId ?? client.infoSubmissionId, [
      DocumentView(
          'passport',
          'Passport Copy',
          confirmed?.documentUrls['passportUrl'] ?? client.passportUrl,
          state.selected['passport'],
          !state.saving),
      DocumentView(
          'recepisse',
          'Récépissé / Séjour Copy',
          confirmed?.documentUrls['recepisseUrl'] ?? client.recepisseUrl,
          state.selected['recepisse'],
          !state.saving),
      DocumentView(
          'domicile',
          'Domicile / Proof of Address',
          confirmed?.documentUrls['domicileUrl'] ?? client.domicileUrl,
          state.selected['domicile'],
          !state.saving),
    ]);
  }
  String get description => awaitingApproval
      ? 'Your information is awaiting admin approval. You can update your information and documents until it is approved.'
      : 'Please provide the following information before starting your rental. After you submit, the admin will confirm and your dashboard will be activated.';
  Color get descriptionColor =>
      awaitingApproval ? AppColors.warning : AppColors.textSecondary;
  String get submitLabel => awaitingApproval ? 'Update' : 'Submit';
  String get successMessage => awaitingApproval
      ? 'Information updated.'
      : 'Information submitted. Awaiting admin approval.';
  bool get allDocumentsPresent => documents.every((doc) => doc.hasDocument);
}

final infoFormViewProvider = Provider.autoDispose
    .family<InfoFormView, ClientModel>((ref, client) =>
        InfoFormView.from(client, ref.watch(infoFormProvider(client.id))));
