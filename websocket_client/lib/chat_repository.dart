import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:websocket_client/message_model.dart';

class ChatRepository {
  ChatRepository() : _controller = StreamController<ChatRepositoryEvent>();

  late final WebSocketChannel _channel;
  final StreamController<ChatRepositoryEvent> _controller;

  Stream<ChatRepositoryEvent> get stream => _controller.stream;

  void connectWebsocket() {
    final uri = Uri.parse('ws://localhost:8080/ws');
    _channel = WebSocketChannel.connect(uri)..stream.listen(_listen);
  }

  void _listen(message) {
    _controller.add(ChatRepositoryEvent.fromMessage(message));
  }

  void delete(String messageId) {
    _channel.sink.add(
      jsonEncode({
        'type': 'delete',
        'data': {'message_id': messageId},
      }),
    );
  }

  void send(String message) {
    _channel.sink.add(
      jsonEncode({
        'type': 'send',
        'data': {"content": message},
      }),
    );
  }
}

sealed class ChatRepositoryEvent {
  factory ChatRepositoryEvent.fromMessage(dynamic message) {
    if (message is String) {
      try {
        final json = jsonDecode(message);
        if (json['type'] == 'receive') {
          return ChatRepositoryReceiveMessageEvent(
            MessageModel.fromJson(json['data'] as Map<String, dynamic>),
          );
        } else if (json['type'] == 'receive_delete') {
          return ChatRepositoryReceiveDeleteMessageEvent(json['data']['message_id']);
        }
      } catch (err, stackTrace) {
        print(stackTrace);
        return ChatRepositoryUnknownEvent(message);
      }
    }
    return ChatRepositoryUnknownEvent(message);
  }
}

class ChatRepositoryReceiveMessageEvent implements ChatRepositoryEvent {
  final MessageModel message;
  ChatRepositoryReceiveMessageEvent(this.message);
}

class ChatRepositoryReceiveDeleteMessageEvent implements ChatRepositoryEvent {
  final String messageId;

  ChatRepositoryReceiveDeleteMessageEvent(this.messageId);
}

class ChatRepositoryUnknownEvent implements ChatRepositoryEvent {
  final String message;

  ChatRepositoryUnknownEvent(this.message);
}
