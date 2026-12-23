import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/dependencies.dart';
import '../../domain/entities/rental_message.dart';

class MessageHistoryState {
  final List<RentalMessage> items;
  final AsyncValue<void> request;
  bool get loading => request.isLoading;
  String? get error =>
      request.hasError ? 'Unable to load messages. Please try again.' : null;
  final bool hasMore;

  final bool retryRefresh;
  const MessageHistoryState({
    this.items = const [],
    this.request = const AsyncData(null),
    this.hasMore = true,
    this.retryRefresh = false,
  });
}

final messageHistoryProvider = NotifierProvider.autoDispose
    .family<MessageHistoryNotifier, MessageHistoryState, String>(
      MessageHistoryNotifier.new,
    );

class MessageHistoryNotifier extends Notifier<MessageHistoryState> {
  final String clientId;
  MessageHistoryNotifier(this.clientId);
  MessageCursor? _cursor;

  @override
  MessageHistoryState build() {
    Future.microtask(() async {
      if (ref.mounted) await _fetch(refresh: true, initial: true);
    });
    return const MessageHistoryState(
      request: AsyncLoading(),
      retryRefresh: true,
    );
  }

  Future<void> load({bool refresh = false}) => _fetch(refresh: refresh);
  Future<void> retry() => load(refresh: state.retryRefresh);

  Future<void> _fetch({required bool refresh, bool initial = false}) async {
    if (!ref.mounted || (state.loading && !initial)) return;
    final previous = state;
    state = MessageHistoryState(
      items: previous.items,
      request: const AsyncLoading(),
      hasMore: previous.hasMore,
      retryRefresh: refresh,
    );
    try {
      final page = await ref
          .read(messageUseCasesProvider)
          .load(clientId, after: refresh ? null : _cursor);
      if (!ref.mounted) return;
      final items = refresh ? <RentalMessage>[] : [...previous.items];
      final ids = items.map((item) => item.id).toSet();
      items.addAll(page.items.where((item) => ids.add(item.id)));
      _cursor = page.cursor;
      state = MessageHistoryState(
        items: List.unmodifiable(items),
        hasMore: page.hasMore,
        retryRefresh: refresh,
      );
    } catch (_) {
      if (ref.mounted) {
        state = MessageHistoryState(
          items: previous.items,
          hasMore: previous.hasMore,
          retryRefresh: refresh,
          request: AsyncError(
            'Unable to load messages. Please try again.',
            StackTrace.current,
          ),
        );
      }
    }
  }
}
