import 'dart:convert';

import 'package:dart_frog/dart_frog.dart';
import 'package:dart_frog_web_socket/dart_frog_web_socket.dart';

Future<Response> onRequest(RequestContext context) async {
  final handler = webSocketHandler((channel, protocol) {
    channel.stream.listen(_listener(channel));
    channels.add(channel);
  });
  
  return handler(context);
}

List<WebSocketChannel> channels = [];

void Function(dynamic message) _listener(WebSocketChannel channel) =>
    (dynamic message) {
      for (final channel in channels) {
        if (message is String) {
          try {
            final json = jsonDecode(message) as Map<String, dynamic>;
            final type = json['type'];
            final data = json['data'];
            if (type == 'send') {
              channel.sink.add(
                jsonEncode({
                  'type': 'receive',
                  'data': {
                    'id': DateTime.now().millisecondsSinceEpoch.toString(),
                    'content': data['content'] as String,
                  },
                }),
              );
            } else if (type == 'delete') {
              channel.sink.add(
                jsonEncode({
                  'type': 'receive_delete',
                  'data': {'message_id': data['message_id']},
                }),
              );
            }
          } catch (e) {
            print('Error decoding message: $e');
          }
        }
        channel.sink.add(message);
      }
    };
