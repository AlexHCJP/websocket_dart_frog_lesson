import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:websocket_client/chat_bloc.dart';
import 'package:websocket_client/chat_repository.dart';
import 'package:websocket_client/message_model.dart';

void main() {
  runApp(
    BlocProvider(
      child: const MainApp(),
      create: (context) => ChatBloc(ChatRepository()..connectWebsocket()),
    ),
  );
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    context.read<ChatBloc>().add(ChatSendMessageEvent(_controller.text));
    _controller.clear();
  }

  VoidCallback _deleteMessage(MessageModel message) => () {
    context.read<ChatBloc>().add(ChatDeleteMessageEvent(message.id));
  };

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<ChatBloc, ChatState>(
                builder: (context, state) {
                  return ListView.builder(
                    itemCount: state.messages.length,
                    itemBuilder: (context, index) {
                      final message = state.messages[index];
                      return ListTile(
                        title: Text(message.content),
                        trailing: IconButton(
                          icon: Icon(Icons.delete),
                          onPressed: _deleteMessage(message),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16.0),
              child: SafeArea(
                top: true,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: 'Enter something',
                        ),
                      ),
                    ),
                    IconButton(icon: Icon(Icons.send), onPressed: _send),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
