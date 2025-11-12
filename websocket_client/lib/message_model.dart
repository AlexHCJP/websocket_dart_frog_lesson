class MessageModel {
  final String content;
  final String id;

  MessageModel(this.content, this.id);

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      json['content'] as String,
      json['id'] as String,
    );
  }
}
