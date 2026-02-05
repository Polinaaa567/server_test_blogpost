import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'package:server_test_blogpost/infrastructure/controllers/api_auth.dart';
import 'package:server_test_blogpost/infrastructure/controllers/api_comment.dart';
import 'package:server_test_blogpost/infrastructure/controllers/api_image.dart';
import 'package:server_test_blogpost/infrastructure/controllers/api_posts.dart';
import 'package:server_test_blogpost/infrastructure/controllers/api_profile.dart';

class MainController {
  final AuthController authController = AuthController();
  final CommentController commentController = CommentController();
  final ImageController imageController = ImageController();
  final PostController postController = PostController();
  final ProfileController profileController = ProfileController();

  Handler get handler {
    final Router router = Router();
    router.mount('/blog_post/auth/', authController.router.call);
    router.mount('/blog_post/comments/', commentController.router.call);
    router.mount('/blog_post/image/', imageController.router.call);
    router.mount('/blog_post/posts/', postController.router.call);
    router.mount('/blog_post/profile/', profileController.router.call);

    router.all('/blog_post/<ignored|.*>', (Request request) {
      return Response.ok(
        null,
        headers: {
          'Access-Control-Allow-Origin': '*',
          'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
          'Access-Control-Allow-Headers': 'Origin, Content-Type, Accept, Authorization',
          'Access-Control-Allow-Credentials': 'true',
        },
      );
    });
    return router.call;
  }
}
