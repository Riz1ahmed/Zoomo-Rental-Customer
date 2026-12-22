import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/dependencies.dart';
import '../../domain/entities/client_model.dart';

/// The same client stream is shared by every route displaying their account.
final clientProvider = StreamProvider.autoDispose.family<ClientModel?, String>(
  (ref, id) => ref.watch(watchClientUseCaseProvider)(id),
  retry: (_, __) => null,
);
