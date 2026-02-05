import 'package:server_test_blogpost/entities/profile.dart';

class Comment {
  int? id;
  String? text;
  User? user;
  String? dateCreator;
  String? message;
  int? status;

  int? get getId => this.id;
  void setId(id) => this.id = id;

  String? get getText => this.text;
  void setText(text) => this.text = text;

  User? get getUser => this.user;
  void setUser(user) => this.user = user;

  String? get getDateCreator => this.dateCreator;
  void setDateCreator(dateCreator) => this.dateCreator = dateCreator;

  String? get getMessage => this.message;
  void setMeessage(message) => this.message = message;

  int? get getStatus => this.status;
  void setStatus(status) => this.status = status;

  Comment({
    this.id,
    this.text,
    this.user,
    this.dateCreator,
    this.message,
    this.status,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'],
      text: json['text'],
      user: json['user'],
      dateCreator: json['date'],
      message: json['message'],
      status: json['status'],
    );
  }
}
