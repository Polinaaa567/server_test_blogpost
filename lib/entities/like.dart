import 'package:server_test_blogpost/entities/post.dart';

class LikePost {
  int? id;
  String? date;
  Post? post;
  String? message;
  int? status;

  int? get getId => this.id;
  void setId(int? id) => this.id = id;

  String? get getDate => this.date;
  void setDate(date) => this.date = date;

  Post? get getPost => this.post;
  void setPost(post) => this.post = post;

  String? get getMessage => this.message;
  void setMeessage(message) => this.message = message;

  int? get getStatus => this.status;
  void setStatus(status) => this.status = status;

  LikePost({this.id, this.date, this.post, this.message, this.status});

  factory LikePost.fromJson(Map<String, dynamic> json) {
    return LikePost(
      id: json['id'],
      date: json['date'],
      post: json['post'],
      message: json['message'],
      status: json['status'],
    );
  }
}
