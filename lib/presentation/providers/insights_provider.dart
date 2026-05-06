import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class InsightsState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;

  const InsightsState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
  });

  InsightsState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? error,
  }) {
    return InsightsState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

final insightsProvider =
    StateNotifierProvider<InsightsNotifier, InsightsState>((ref) {
  return InsightsNotifier(apiClient: ref.watch(apiClientProvider));
});

class InsightsNotifier extends StateNotifier<InsightsState> {
  final ApiClient apiClient;

  InsightsNotifier({required this.apiClient}) : super(const InsightsState());

  Future<void> sendMessage(String text) async {
    final userMessage = ChatMessage(text: text, isUser: true);
    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
      error: null,
    );

    try {
      final response = await apiClient.post(
        ApiEndpoints.insightsChat,
        data: {'message': text},
      );
      final reply = response.data['response'] as String;
      final aiMessage = ChatMessage(text: reply, isUser: false);
      state = state.copyWith(
        messages: [...state.messages, aiMessage],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error al obtener respuesta',
      );
    }
  }

  void clearChat() {
    state = const InsightsState();
  }
}
