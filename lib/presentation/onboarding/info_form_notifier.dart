import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/dependencies.dart';
import '../../core/utils/image_util.dart';
import '../../core/utils/phone_number_utils.dart';
import '../../domain/entities/info_submission.dart';
import '../../domain/entities/client_model.dart';
import 'info_form_view.dart';
import 'info_form_feedback.dart';

class InfoFormState {
  final AsyncValue<void> submission;
  bool get saving => submission.isLoading;
  final String savingMessage;
  final Map<String, File> selected;
  final InfoSubmissionResult? confirmed;
  final String? confirmedBaseId;

  const InfoFormState({
    this.submission = const AsyncData(null),
    this.savingMessage = '',
    this.selected = const {},
    this.confirmed,
    this.confirmedBaseId,
  });

  InfoSubmissionResult? confirmedFor(String? remoteSubmissionId) =>
      confirmed != null &&
          confirmedBaseId == remoteSubmissionId &&
          confirmed!.submissionId != remoteSubmissionId
      ? confirmed
      : null;

  InfoFormState progress(bool saving, String message) => InfoFormState(
    submission: saving ? const AsyncLoading() : const AsyncData(null),
    savingMessage: message,
    selected: selected,
    confirmed: confirmed,
    confirmedBaseId: confirmedBaseId,
  );
}

final infoFormProvider = NotifierProvider.autoDispose
    .family<InfoFormNotifier, InfoFormState, String>(InfoFormNotifier.new);

class InfoFormNotifier extends Notifier<InfoFormState> {
  final String clientId;
  InfoFormNotifier(this.clientId);

  @override
  InfoFormState build() => const InfoFormState();

  void selectDocument(String type, File? file) {
    if (state.saving) return;
    final selected = {...state.selected};
    if (file == null) {
      selected.remove(type);
    } else {
      selected[type] = file;
    }
    state = InfoFormState(
      selected: Map.unmodifiable(selected),
      confirmed: state.confirmed,
      confirmedBaseId: state.confirmedBaseId,
    );
  }

  Future<String> submitForm({
    required ClientModel client,
    required Map<String, String> fields,
  }) async {
    final view = InfoFormView.from(client, state);
    if (!view.allDocumentsPresent) return 'All three documents are required.';
    final patch = fields.map(
      (key, value) => MapEntry(
        key,
        key == 'phone' || key == 'referrerPhone' ? value : value.trim(),
      ),
    );
    if (client.awaitingApproval) {
      if (isUnchangedInvalidPhone(
        patch['phone'],
        client.phone,
        isRequired: true,
      )) {
        patch.remove('phone');
      }
      if (isUnchangedInvalidPhone(
        patch['referrerPhone'],
        client.referrerPhone,
      )) {
        patch.remove('referrerPhone');
      }
    }
    try {
      await submit(
        fields: patch,
        expectedSubmissionId: view.submissionId,
        remoteSubmissionId: client.infoSubmissionId,
      );
    } catch (error) {
      return informationFailureMessage(error);
    }
    return view.successMessage;
  }

  Future<InfoSubmissionResult> submit({
    required Map<String, dynamic> fields,
    required String? expectedSubmissionId,
    required String? remoteSubmissionId,
  }) async {
    if (state.saving) throw StateError('A submission is already in progress.');
    final selected = state.selected;
    state = state.progress(true, 'Preparing information...');
    try {
      final result = await ref.read(submitInformationProvider)(
        clientId: clientId,
        fields: fields,
        expectedSubmissionId: expectedSubmissionId,
        replacements: <String, Future<Uint8List> Function()>{
          for (final entry in selected.entries)
            entry.key: () => ImageUtil.prepareDocumentForUpload(entry.value),
        },
        isOpen: () => ref.mounted,
        onProgress: (message) {
          if (ref.mounted) state = state.progress(true, message);
        },
      );
      if (ref.mounted) {
        state = InfoFormState(
          confirmed: result,
          confirmedBaseId: remoteSubmissionId,
        );
      }
      return result;
    } finally {
      if (ref.mounted && state.saving) state = state.progress(false, '');
    }
  }
}
