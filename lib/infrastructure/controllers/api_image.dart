import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

class ImageController {
  Router get router {
    final router = Router();

    //получить фото
    // -
    router.get('/<fileName>', (Request request, String? fileName) async {});
   
    return router;
  }
}
