import 'package:server_test_blogpost/application/storage_interface/idatabase.dart';
import 'package:server_test_blogpost/application/storage_interface/storage_using.dart';
import 'package:server_test_blogpost/entities/message.dart';
import 'package:server_test_blogpost/entities/pagination.dart';
import 'package:server_test_blogpost/entities/post.dart';

class FactoryPostService {
  static IPostService createPostService() {
    return PostService();
  }
}

abstract class IPostService {
  Future<Pagination> getAllPosts(int page);
  Future<Post> getInfoAboutPost(int id);
  Future<MessageStatus> addNewPublishedPost(Post post);
  Future<MessageStatus> addNewDraft(Post post);
  Future<MessageStatus> deleteDraft(String? id);
  Future<Pagination> getPostsUser(int id, int page);
  Future<MessageStatus> putLikeDislike(int postID, int userID);
  Future<Pagination> findPosts(String text, int page);
}

class PostService implements IPostService, IStorageUsing {
  IDatabase? storage;

  @override
  Future<Pagination> getAllPosts(int page) async {
    return await storage!.getAllPosts(page);
  }

  @override
  Future<Post> getInfoAboutPost(int id) async {
    return await storage!.getInfoAboutPost(id);
  }

  @override
  Future<MessageStatus> addNewPublishedPost(Post post) async {
    return await storage!.addNewPublishedPost(post);
  }

  @override
  Future<MessageStatus> addNewDraft(Post post) async {
    return await storage!.addNewDraft(post);
  }

  @override
  Future<MessageStatus> deleteDraft(String? id) async {
    return await storage!.deleteDraft(id);
  }

  @override
  Future<Pagination> getPostsUser(int id, int page) async {
    return await storage!.getPostsUser(id, page);
  }

  @override
  Future<MessageStatus> putLikeDislike(int postID, int userID) async {
    return await storage!.putLikeDislike(postID, userID);
  }

  @override
  Future<Pagination> findPosts(String text, int page) async {
    return await storage!.findPosts(text, page);
  }

  @override
  void useStorage(dynamic storage) {
    this.storage = storage;
  }
}
