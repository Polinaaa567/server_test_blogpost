import 'package:server_test_blogpost/entities/message.dart';
import 'package:server_test_blogpost/entities/pagination.dart';
import 'package:server_test_blogpost/entities/post.dart';
import 'package:server_test_blogpost/entities/profile.dart';

abstract class IDatabase {
  Future<void> connect();
  Future<Pagination> getAllPosts(int page);
  Future<Post> getInfoAboutPost(int id);
  Future<MessageStatus> addNewPublishedPost(Post post);
  Future<MessageStatus> addNewDraft(Post post);
  Future<MessageStatus> deleteDraft(String? id);
  Future<Pagination> getPostsUser(int id, int page);
  Future<MessageStatus> putLikeDislike(int postID, int userID);
  Future<Pagination> findPosts(String text, int page);
  Future<User> registrationUser(User user);
  Future<User> loginToSystem(User user);
}
