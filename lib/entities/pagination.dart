import 'package:server_test_blogpost/entities/comment.dart';
import 'package:server_test_blogpost/entities/post.dart';

class Pagination {
  int? _total;
  bool? _hasMore;
  List<Post>? _post;
  List<Comment>? _comments;

  int? get total => _total;
  void setTotal(int? value) => _total = value;

  bool? get hasMore => _hasMore;
  void setHasMore(value) => _hasMore = value;

  List<Post>? get post => _post;
  void setPost(value) => _post = value;

  List<Comment>? get comments => _comments;
  void setComments(value) => _comments = value;
}
