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
  InfoFormView._(
    this.saving,
    this.awaitingApproval,
    this.savingMessage,
    this.submissionId,
    this.documents,
  );
  factory InfoFormView.from(ClientModel client, InfoFormState state) {
    final confirmed = state.confirmedFor(client.infoSubmissionId);
    return InfoFormView._(
      state.saving,
      client.awaitingApproval || confirmed != null,
      state.savingMessage,
      confirmed?.submissionId ?? client.infoSubmissionId,
      [
        DocumentView(
          'passport',
          'Passport Copy',
          confirmed?.documentUrls['passportUrl'] ?? client.passportUrl,
          state.selected['passport'],
          !state.saving,
        ),
        DocumentView(
          'recepisse',
          'Récépissé / Séjour Copy',
          confirmed?.documentUrls['recepisseUrl'] ?? client.recepisseUrl,
          state.selected['recepisse'],
          !state.saving,
        ),
        DocumentView(
          'domicile',
          'Domicile / Proof of Address',
          confirmed?.documentUrls['domicileUrl'] ?? client.domicileUrl,
          state.selected['domicile'],
          !state.saving,
        ),
      ],
    );
  }
  String? get heading => awaitingApproval ? 'Waiting for approval' : null;
  String get description => awaitingApproval
      ? 'You can update your information and documents until they are approved.'
      : 'Complete your details to start your rental. Your dashboard activates after admin approval.';
  Color get headingColor => AppColors.warning;
  Color get descriptionColor => AppColors.textSecondary;
  String get submitLabel => awaitingApproval ? 'Update' : 'Submit';
  String get successMessage => awaitingApproval
      ? 'Information updated.'
      : 'Information submitted. Awaiting admin approval.';
  bool get allDocumentsPresent => documents.every((doc) => doc.hasDocument);
}

final infoFormViewProvider = Provider.autoDispose
    .family<InfoFormView, ClientModel>(
      (ref, client) =>
          InfoFormView.from(client, ref.watch(infoFormProvider(client.id))),
    );
