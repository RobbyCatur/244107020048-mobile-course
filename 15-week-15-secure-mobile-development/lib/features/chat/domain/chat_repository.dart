abstract interface class ChatRepository {
  Stream<String> ask(String question);
  Future<void> saveApiKey(String value);
  Future<void> clearApiKey();
}

class ChatException implements Exception {
  const ChatException(this.message);
  final String message;
  @override
  String toString() => message;
}
