import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

class ProfileController {
  Router get router {
    final router = Router();

    // Профиль пользователя
    // -
    router.get('/<id>', (Request request, int id) async {});
    
    // Сохранить данные о пользователе
    // -
    router.put('/<id>', (Request request, int id) async {});
    
    // удалить аккаунт пользователя
    // -
    router.delete('/<id>', (Request request, int id) async {});

    return router;
  }
}
