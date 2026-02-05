class MessageStatus {
  String? message;
  bool? status;

  String? get getMessage => this.message;
  void setMeessage(message) => this.message = message;

  bool? get getStatus => this.status;
  void setStatus(status) => this.status = status;

  MessageStatus({this.message, this.status});

  factory MessageStatus.fromJson(Map<String, dynamic> json) {
    return MessageStatus(message: json['message'], status: json['status']);
  }
}
