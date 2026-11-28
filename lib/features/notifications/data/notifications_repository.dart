import 'package:pirry_ledger_core/core/http/api_client.dart';

class InboxNotification {
  const InboxNotification({
    required this.id,
    required this.subject,
    required this.body,
    required this.createdAtUtc,
    this.readAtUtc,
  });
  factory InboxNotification.fromJson(Map<String, dynamic> json) =>
      InboxNotification(
        id: json['id'] as String,
        subject: json['subject'] as String,
        body: json['body'] as String,
        createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
        readAtUtc: json['readAtUtc'] == null
            ? null
            : DateTime.parse(json['readAtUtc'] as String),
      );
  final String id;
  final String subject;
  final String body;
  final DateTime createdAtUtc;
  final DateTime? readAtUtc;
  bool get isRead => readAtUtc != null;
}

class NotificationsRepository {
  NotificationsRepository(this._client);
  final ApiClient _client;

  Future<List<InboxNotification>> inbox() async {
    final data = await _client.get('/api/notifications');
    return (data as List<dynamic>)
        .map((item) => InboxNotification.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> markRead(String id) async {
    await _client.post('/api/notifications/$id/read');
  }

  Future<int> markAllRead() async {
    final data = await _client.post('/api/notifications/read-all');
    return data['marked'] as int;
  }
}
