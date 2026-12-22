class PushMessage {
  final Map<String, dynamic> data;
  final String title;
  final String body;
  const PushMessage(this.data, {this.title = 'New message', this.body = ''});
}
