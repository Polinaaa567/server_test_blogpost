import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'package:server_test_blogpost/application/service/post_service.dart';
import 'package:server_test_blogpost/entities/pagination.dart';
import 'package:server_test_blogpost/entities/post.dart';
import 'package:server_test_blogpost/entities/profile.dart';
import 'package:server_test_blogpost/infrastructure/builder/buider.dart';

class PostController {
  IPostService service = Builder().buildServicePost();

  Router get router {
    final router = Router();

    //добавление новой публикации
    // +
    router.post('/', (Request request) async {
      final bodyString = await request.readAsString();
      print('bodyString = $bodyString');

      if (bodyString.isEmpty) {
        print('тело пустое');
        return Response.badRequest(
          body: jsonEncode({
            'success': false,
            'message': 'Тело запроса пустое',
          }),
          headers: {'Content-Type': 'application/json'},
        );
      }

      Map<String, dynamic> jsonData;
      try {
        jsonData = json.decode(bodyString) as Map<String, dynamic>;
        print('jsonData = $jsonData');
      } on FormatException catch (e) {
        print('ошибка в json $e');

        return Response.badRequest(
          body: jsonEncode({
            'success': false,
            'message': 'Ошибка в Json: $e',
            'error': e.message,
          }),
          headers: {'Content-Type': 'application/json'},
        );
      }

      try {
        final newPost = Post.fromJson(jsonData);

        if (newPost.user?.getId == null) {
          return Response.ok(
            jsonEncode({'success': false, 'message': 'Пользователь не найден'}),
          );
        }

        final messageErrors = await service.addNewPublishedPost(newPost);
        print('new published draft message: ${messageErrors.message}');

        return Response.ok(
          jsonEncode({
            'success': messageErrors.status,
            'message': messageErrors.message,
          }),
        );
      } catch (e) {
        print('ошибка в api posts/draft $e');
        return Response.ok(
          jsonEncode({'success': false, 'message': 'Произошла ошибка $e'}),
        );
      }
    });

    //сохранить черновик
    // +
    router.post('/draft', (Request request) async {
      final bodyString = await request.readAsString();
      print('bodyString = $bodyString');

      if (bodyString.isEmpty) {
        print('тело пустое');
        return Response.badRequest(
          body: jsonEncode({
            'success': false,
            'message': 'Тело запроса пустое',
          }),
          headers: {'Content-Type': 'application/json'},
        );
      }

      Map<String, dynamic> jsonData;
      try {
        jsonData = json.decode(bodyString) as Map<String, dynamic>;
        print('jsonData = $jsonData');
      } on FormatException catch (e) {
        print('ошибка в json $e');

        return Response.badRequest(
          body: jsonEncode({
            'success': false,
            'message': 'Ошибка в Json: $e',
            'error': e.message,
          }),
          headers: {'Content-Type': 'application/json'},
        );
      }

      try {
        final newDraft = Post.fromJson(jsonData);

        if (newDraft.getHeadline == null &&
            newDraft.getHeadline == '' &&
            newDraft.getText == null &&
            newDraft.getText == '' &&
            newDraft.user?.getId == null) {
          return Response.ok(
            jsonEncode({
              'success': false,
              'message': 'Заголовок и основной текст не должны быть пустыми',
            }),
          );
        }

        final messageErrors = await service.addNewDraft(newDraft);
        print('new published post message: ${messageErrors.message}');

        return Response.ok(
          jsonEncode({
            'success': messageErrors.status,
            'message': messageErrors.message,
          }),
        );
      } catch (e) {
        print('ошибка в api posts/ $e');
        return Response.ok(
          jsonEncode({'success': false, 'message': 'Произошла ошибка $e'}),
        );
      }
    });

    //удалить черновик
    // ?
    router.delete('/draft/<id>', (Request request, String? id) async {
      try {
        if (id == null) {
          return Response.ok(
            jsonEncode({'success': false, 'message': 'Нет id поста'}),
          );
        }

        final messageDelete = await service.deleteDraft(id);

        return Response.ok(
          jsonEncode({
            'success': messageDelete.status,
            'message': messageDelete.message,
          }),
        );
      } catch (e) {
        print('ошибка в api posts/draft/delete $e');
        return Response.ok(
          jsonEncode({
            'success': false,
            'message': 'Произошла ошибка при удалении $e',
          }),
        );
      }
    });

    //получить все посты
    // +
    router.get('/', (Request request) async {
      final page = request.url.queryParameters['page'] ?? '1';

      print('page = $page');

      Pagination allPosts = await service.getAllPosts(int.parse(page));

      List<Map<String, dynamic>> postsJson =
          allPosts.post?.map((post) {
            User? user = post.getUser;
            return {
              'id': post.getId,
              'headline': post.getHeadline ?? '',
              'date_published': post.getDatePublished ?? '',
              'user': {
                'avatar': user?.getAvatar ?? '',
                'last_name': user?.getLastName ?? '',
                'name': user?.getName ?? '',
              },
              'photo': post.getPhoto ?? [],
              'count_like': post.getCountLike,
              'count_comments': post.getCountComments,
            };
          }).toList() ??
          [];

      print(postsJson);

      return Response.ok(
        jsonEncode({
          'total': allPosts.total ?? 0,
          'has_more': allPosts.hasMore ?? false,
          'posts': postsJson,
        }),
        headers: {'content-type': 'application/json'},
      );
    });

    //получить посты пользователя
    // +
    router.get('/user/<id>', (Request request, String id) async {
      final page = request.url.queryParameters['page'];

      Pagination allUserPosts = await service.getPostsUser(
        int.parse(id),
        int.parse(page ?? '1'),
      );

      List<Map<String, dynamic>> postsJson =
          allUserPosts.post?.map((post) {
            User? user = post.getUser;
            return {
              'id': post.getId,
              'headline': post.getHeadline ?? '',
              'date_published': post.getDatePublished ?? '',
              'is_published': post.isPublished,
              'user': {
                'avatar': user?.getAvatar ?? '',
                'last_name': user?.getLastName ?? '',
                'name': user?.getName ?? '',
              },
              'photo': post.getPhoto ?? [],
              'count_like': post.getCountLike,
              'count_comments': post.getCountComments,
            };
          }).toList() ??
          [];

      print(postsJson);

      return Response.ok(
        jsonEncode({
          'total': allUserPosts.total ?? 0,
          'has_more': allUserPosts.hasMore ?? false,
          'posts': postsJson,
        }),
        headers: {'content-type': 'application/json'},
      );
    });

    //получить полную инфу поста
    // +
    router.get('/<id>/info', (Request request, String id) async {
      Post post = await service.getInfoAboutPost(int.parse(id));

      Map<String, dynamic> postJson = {
        'id': post.getId,
        'headline': post.getHeadline ?? '',
        'date_published': post.getDatePublished ?? '',
        'text': post.getText ?? '',
        'user': {
          'avatar': post.getUser?.getAvatar ?? '',
          'last_name': post.getUser?.getLastName ?? '',
          'name': post.getUser?.getName ?? '',
        },
        'photo': post.getPhoto ?? [],
        'count_like': post.getCountLike,
        'count_comments': post.getCountComments,
      };
      return Response.ok(
        jsonEncode(postJson),
        headers: {'content-type': 'application/json'},
      );
    });

    //лайкнуть пост
    // -
    router.post('/<postID>/like/user/<userID>', (
      Request request,
      String postID,
      String userID,
    ) async {
      try {
        final messageStatus = await service.putLikeDislike(
          int.parse(postID),
          int.parse(userID),
        );
        return Response.ok(
          jsonEncode({
            'success': messageStatus.status,
            'message': messageStatus.message,
          }),
        );
      } catch (e) {
        return Response.ok(
          jsonEncode({
            'success': false,
            'message': 'Произошла ошибка во время лайка: $e',
          }),
        );
      }
    });

    //найти посты по тексту
    // -
    router.post('/find/<find>', (Request request, String find) async {
      try {
        
      } catch (e) {}
    });

    return router;
  }
}
