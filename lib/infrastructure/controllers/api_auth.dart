import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'package:server_test_blogpost/application/service/user_service.dart';
import 'package:server_test_blogpost/entities/profile.dart';
import 'package:server_test_blogpost/infrastructure/builder/buider.dart';

class AuthController {
  IUserService service = Builder().buildServiceUser();

  Router get router {
    final router = Router();

    // регистрация
    // ?
    router.post('/register', (Request request) async {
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
        final user = User.fromJson(jsonData);
        print('user = ${user.email}');

        if (user.getEmail == null &&
            user.getEmail == '' &&
            user.getPassword == '' &&
            user.getPassword == null) {
          print('Email и пароль не должны быть пустыми');

          return Response.badRequest(
            body: jsonEncode({
              'success': false,
              'message': 'Email и пароль не должны быть пустыми',
            }),
            headers: {'Content-Type': 'application/json'},
          );
        }

        final res = await service.registrationUser(user);
        print('результат : ${res.id}');

        return Response.ok(
          jsonEncode({
            'id': res.id ?? 0,
            'message': res.message ?? '',
            'success': res.success,
          }),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        print('Ошибка в данных: ${e.toString()}');
        return Response.badRequest(
          body: jsonEncode({
            'success': false,
            'message': 'Ошибка в данных: ${e.toString()}',
          }),
          headers: {'Content-Type': 'application/json'},
        );
      }
    });

    // логин
    // ?
    router.post('/login', (Request request) async {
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
        final user = User.fromJson(jsonData);
        print('user = ${user.email}');

        if (user.getEmail == null &&
            user.getEmail == '' &&
            user.getPassword == '' &&
            user.getPassword == null) {
          print('Email и пароль не должны быть пустыми');

          return Response.badRequest(
            body: jsonEncode({
              'success': false,
              'message': 'Email и пароль не должны быть пустыми',
            }),
            headers: {'Content-Type': 'application/json'},
          );
        }

        final res = await service.loginToSystem(user);
        print('результат : ${res.message}');

        return Response.ok(
          jsonEncode({
            'id': res.id ?? 0,
            'message': res.message ?? '',
            'success': res.success,
          }),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        print('Ошибка в данных: ${e.toString()}');
        return Response.badRequest(
          body: jsonEncode({
            'success': false,
            'message': 'Ошибка в данных: ${e.toString()}',
          }),
          headers: {'Content-Type': 'application/json'},
        );
      }
    });

    return router;
  }
}
