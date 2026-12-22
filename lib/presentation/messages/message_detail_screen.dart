import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'message_providers.dart';
import '../common/widgets/rental_header.dart';
import '../common/widgets/rental_surface.dart';

class MessageDetailScreen extends ConsumerWidget {
  final String clientId;
  final String messageId;
  const MessageDetailScreen({
    super.key,
    required this.clientId,
    required this.messageId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (clientId: clientId, messageId: messageId);
    return Scaffold(
      appBar: const RentalHeader(title: 'Message', showBack: true),
      body: SafeArea(
        top: false,
        child: ref
            .watch(messageDetailProvider(key))
            .when(
              skipLoadingOnRefresh: false,
              error: (_, __) => Center(
                child: TextButton(
                  onPressed: () => ref.invalidate(messageDetailProvider(key)),
                  child: const Text('Unable to load message. Retry'),
                ),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              data: (message) {
                if (message == null) {
                  return const Center(
                    child: Text(
                      'This message is unavailable for this account.',
                    ),
                  );
                }
                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    RentalSurface(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            message.title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 16),
                          SelectableText(message.message),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
      ),
    );
  }
}
