import 'package:server_test_blogpost/entities/profile.dart';

class Post {
  User? user;
  int? id;
  String? headline;
  List<String?>? photo;
  String? text;
  String? datePublished;
  int? countLike;
  int? countComments;
  bool? stateLike;
  String? message;
  int? status;
  bool success;
  bool isPublished;

  User? get getUser => this.user;
  void setUser(user) => this.user = user;

  int? get getId => this.id;
  void setId(id) => this.id = id;

  String? get getHeadline => this.headline;
  void setHeadline(headline) => this.headline = headline;

  List<String?>? get getPhoto => this.photo;
  void setPhoto(photo) => this.photo = photo;

  String? get getText => this.text;
  void setText(text) => this.text = text;

  String? get getDatePublished => this.datePublished;
  void setDatePublished(datePublished) => this.datePublished = datePublished;

  int? get getCountLike => this.countLike;
  void setCountLike(countLike) => this.countLike = countLike;

  int? get getCountComments => this.countComments;
  void setCountComments(countComments) => this.countComments = countComments;

  bool? get getStateLike => this.stateLike;
  void setStateLike(stateLike) => this.stateLike = stateLike;

  String? get getMessage => this.message;
  void setMeessage(message) => this.message = message;

  int? get getStatus => this.status;
  void setStatus(status) => this.status = status;

  bool get getIsPublished => this.isPublished; 
  void setIsPublished(isPublished) => this.isPublished = isPublished;

  Post({
    this.user,
    this.id,
    this.headline,
    this.photo,
    this.text,
    this.datePublished,
    this.countLike,
    this.countComments,
    this.stateLike = false,
    this.message,
    this.status,
    this.success = false,
    this.isPublished = false,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      user: json['user'] != null
          ? User.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      id: json['id'],
      headline: json['headline'],
      photo: json['photos'],
      text: json['text'],
      datePublished: json['date_published'],
      countLike: json['count_like'],
      countComments: json['count_comments'],
      stateLike: (json['state_like'] == 0 || json['state_like'] == null)
          ? false
          : true,
      message: json['message'],
      status: json['status'],
    );
  }
}
