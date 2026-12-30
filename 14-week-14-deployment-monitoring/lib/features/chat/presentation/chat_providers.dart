import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/gemini_chat_repository.dart';
import '../domain/ask_ai.dart';
import '../domain/chat_repository.dart';

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => GeminiChatRepository.secure(),
);
final askAiProvider = Provider(
  (ref) => AskAi(ref.watch(chatRepositoryProvider)),
);

class ChatState {
  const ChatState({this.answer = '', this.error, this.loading = false});
  final String answer;
  final String? error;
  final bool loading;
}

class ChatNotifier extends Notifier<ChatState> {
  bool _disposed = false;

  @override
  ChatState build() {
    ref.onDispose(() => _disposed = true);
    return const ChatState();
  }

  Future<void> send(String question) async {
    if (state.loading) return;
    state = const ChatState(loading: true);
    var answer = '';
    try {
      await for (final chunk in ref.read(askAiProvider).call(question)) {
        if (_disposed) return;
        answer += chunk;
        state = ChatState(answer: answer, loading: true);
      }
      if (!_disposed) state = ChatState(answer: answer);
    } catch (error) {
      if (_disposed) return;
      state = ChatState(
        answer: answer,
        error: error is ChatException
            ? error.message
            : 'AI belum dapat digunakan.',
      );
    }
  }
}

final chatProvider = NotifierProvider<ChatNotifier, ChatState>(
  ChatNotifier.new,
);
