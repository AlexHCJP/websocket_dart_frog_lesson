import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:websocket_client/chat_repository.dart';
import 'package:websocket_client/message_model.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc(this._chatRepository) : super(ChatState([])) {
    on<ChatEvent>(
      (event, emit) => switch (event) {
        ChatSendMessageEvent() => _onSendMessage(event, emit),
        ChatReceiveMessageEvent() => _onReceiveMessage(event, emit),
        ChatDeleteMessageEvent() => _onDeleteMessage(event, emit),
        ChatDeleteReceiveMessageEvent() => _onDeleteReceiveMessage(event, emit),
      },
    );
    _subscription = _chatRepository.stream.listen(_listen);
  }

  final ChatRepository _chatRepository;
  StreamSubscription<ChatRepositoryEvent>? _subscription;

  void _listen(ChatRepositoryEvent event) {
    return switch (event) {
      ChatRepositoryReceiveMessageEvent() => add(
        ChatReceiveMessageEvent(event.message),
      ),
      ChatRepositoryReceiveDeleteMessageEvent() => add(
        ChatDeleteReceiveMessageEvent(event.messageId),
      ),
      ChatRepositoryUnknownEvent() => null,
    };
  }

  void _onSendMessage(ChatSendMessageEvent event, Emitter<ChatState> emit) {
    _chatRepository.send(event.message);
  }

  void _onReceiveMessage(
    ChatReceiveMessageEvent event,
    Emitter<ChatState> emit,
  ) {
    final updatedMessages = List<MessageModel>.from(state.messages)
      ..add(event.message);
    emit(ChatState(updatedMessages));
  }

  void _onDeleteMessage(ChatDeleteMessageEvent event, Emitter<ChatState> emit) {
    _chatRepository.delete(event.messageId);
  }

  void _onDeleteReceiveMessage(
    ChatDeleteReceiveMessageEvent event,
    Emitter<ChatState> emit,
  ) {
    final updatedMessages = state.messages
        .where((message) => message.id != event.messageId.toString())
        .toList();
    emit(ChatState(updatedMessages));
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}

sealed class ChatEvent {}

class ChatSendMessageEvent extends ChatEvent {
  final String message;
  ChatSendMessageEvent(this.message);
}

class ChatReceiveMessageEvent extends ChatEvent {
  final MessageModel message;
  ChatReceiveMessageEvent(this.message);
}

class ChatDeleteMessageEvent extends ChatEvent {
  final String messageId;

  ChatDeleteMessageEvent(this.messageId);
}

class ChatDeleteReceiveMessageEvent extends ChatEvent {
  final String messageId;

  ChatDeleteReceiveMessageEvent(this.messageId);
}

class ChatState {
  final List<MessageModel> messages;

  ChatState(this.messages);
}
