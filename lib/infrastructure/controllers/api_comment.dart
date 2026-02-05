import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

class CommentController {
  Router get router {
    final router = Router();

    // Все комментарии 
    // -
    router.get(
      '/<id>/page/<page>',
      (Request request, int id, int page) async {},
    );

    // новый комментарий 
    // -
    router.post('/', (Request request) async {});

    return router;
  }
}
