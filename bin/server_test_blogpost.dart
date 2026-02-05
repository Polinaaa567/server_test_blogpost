import 'package:shelf/shelf_io.dart' as shelf_io;

import 'package:server_test_blogpost/infrastructure/controllers/main_api.dart';

void main() async {
  try {
    final MainController mainApi = MainController();

    final server = await shelf_io.serve(mainApi.handler, 'localhost', 8080);

    server.autoCompress = true;

    print('Serving at http://${server.address.host}:${server.port}');
  } catch (e) {
    print('Ошибка подключения к базе данных: $e');
  }
}
