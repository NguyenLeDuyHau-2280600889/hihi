class ChatGroup {
  final String id;
  final String tourId;
  final String name;
  final List<String> memberIds;
  final DateTime createdAt;

  ChatGroup({
    required this.id,
    required this.tourId,
    required this.name,
    required this.memberIds,
    required this.createdAt,
  });
}

class ChatMessage {
  final String id;
  final String groupId;
  final String userId;
  final String message;
  final DateTime sentAt;

  ChatMessage({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.message,
    required this.sentAt,
  });
}
