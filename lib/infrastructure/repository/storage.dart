import 'package:postgres/postgres.dart';

import 'package:server_test_blogpost/application/storage_interface/idatabase.dart';
import 'package:server_test_blogpost/entities/message.dart';
import 'package:server_test_blogpost/entities/pagination.dart';
import 'package:server_test_blogpost/entities/post.dart';
import 'package:server_test_blogpost/entities/profile.dart';
import 'package:server_test_blogpost/infrastructure/repository/config.dart';

class FactoryDatabase {
  static IDatabase createDatabase() {
    return Database();
  }
}

class Database implements IDatabase {
  Connection? _conn;

  @override
  Future<void> connect() async {
    _conn = await Connection.open(
      Endpoint(
        host: LocalDataAboutDB.host,
        database: LocalDataAboutDB.database,
        port: LocalDataAboutDB.port,
        username: LocalDataAboutDB.username,
        password: LocalDataAboutDB.password,
      ),
      settings: ConnectionSettings(sslMode: SslMode.disable),
    );

    print(_conn!.isOpen);
    print(LocalDataAboutDB.database);
  }

  @override
  Future<Pagination> getAllPosts(int page) async {
    dynamic resTotal = await _conn!.execute(
      Sql.named('''
        Select count(*)
        from post p
        where p.is_published = true
      '''),
    );

    Pagination paginationPosts = Pagination();
    paginationPosts.setTotal(resTotal[0][0]);

    List<dynamic> res = await _conn!.execute(
      Sql.named('''
        Select p.id, p.headline, p.date_published, u.last_name, u.name, u.avatar, array_agg(ph.photo) as photo,
          (SELECT COUNT(*) FROM likes pl WHERE pl.id_post = p.id) AS count_like,
          (SELECT COUNT(*) FROM comment c WHERE c.id_post = p.id) AS count_comments
        from post p
          left join users u on p.id_user = u.id
          left join photo ph on p.id = ph.id_post
        where p.is_published = true
        group by p.id, p.headline, p.date_published, u.last_name, u.name, u.avatar
        order by p.date_published desc
        limit 5 offset @offset
      '''),
      parameters: {'offset': (page - 1) * 5},
    );

    List<Post> allPosts = [];
    for (dynamic result in res) {
      Post post = Post();
      post.setId(result[0]);
      post.setHeadline(result[1]);
      post.setDatePublished(result[2].toString());

      User user = User();
      user.setLastName(result[3]);
      user.setName(result[4]);
      user.setAvatar(result[5]);

      post.setUser(user);
      post.setPhoto(result[6] ?? []);
      post.setCountLike(result[7]);
      post.setCountComments(result[8]);

      allPosts.add(post);
    }

    paginationPosts.setPost(allPosts);

    return paginationPosts;
  }

  @override
  Future<Post> getInfoAboutPost(int id) async {
    List<dynamic> res = await _conn!.execute(
      Sql.named('''
        Select p.id, p.headline, p.date_published, p.body, array_agg(ph.photo) as photo,
          (SELECT COUNT(*) FROM likes pl WHERE pl.id_post = p.id) AS count_like,
          (SELECT COUNT(*) FROM comment c WHERE c.id_post = p.id) AS count_comments
        from post p
          left join photo ph on p.id = ph.id_post
        where p.id = @id
        group by p.id, p.headline, p.date_published, p.body
      '''),
      parameters: {'id': id},
    );

    Post post = Post();
    post.setId(res.first[0]);
    post.setHeadline(res.first[1]);
    post.setDatePublished(res.first[2].toString());
    post.setText(res.first[3]);
    post.setPhoto(res.first[4]);
    post.setCountLike(res.first[5]);
    post.setCountComments(res.first[6]);

    return post;
  }

  // без фото
  @override
  Future<MessageStatus> addNewPublishedPost(Post post) async {
    try {
      dynamic postExists;
      print('userId in addNewPublishedPost : ${post.user?.id}');
      if (post.getId != null || post.getId != 0) {
        postExists = await _conn!.execute(
          Sql.named('Select 1 from post p where p.id = @id'),
          parameters: {'id': post.getId},
        );
      }

      if (postExists.isNotEmpty && postExists != null) {
        await _conn!.execute(
          Sql.named('''
            update post
            SET headline = @headline, 
              body = @body, 
              is_published = @isPublished, 
              date_published = @date
            where id = @id
          '''),
          parameters: {
            'headline': post.getHeadline,
            'body': post.getText,
            'date': DateTime.now(),
            'isPublished': true,
            'id': post.getId,
          },
        );
      } else {
        if (post.getUser?.getId == null) {
          return MessageStatus(
            message: 'Пользователь не найден',
            status: false,
          );
        }
        await _conn!.execute(
          Sql.named('''
            insert into post
            (headline, body, id_user, is_published, date_published) 
            values (@headline, @body, @idUser, true, @date)
          '''),
          parameters: {
            'headline': post.getHeadline,
            'body': post.getText,
            'date': DateTime.now(),
            'idUser': post.getUser!.getId,
          },
        );
      }

      // if (post.getPhoto?.isNotEmpty ?? false) {
      //   await _conn!.execute(
      //     'delete from photo where id_post = @id',
      //     parameters: {'id': post.getId},
      //   );

      //   for (String? photo in post.getPhoto!) {
      //     await _conn!.execute(
      //       '''
      //         insert into photo(photo, id_post)
      //         VALUES (@photo, @id)
      //       ''',
      //       parameters: {'photo': photo, 'id': post.getId},
      //     );
      //   }
      // }

      return MessageStatus(
        message: postExists.isNotEmpty ? 'Пост обновлен' : 'Пост опубликован',
        status: true,
      );
    } catch (e) {
      print('add Published = $e');
      return MessageStatus(message: 'Произошла ошибка: $e', status: false);
    }
  }

  // без фото
  @override
  Future<MessageStatus> addNewDraft(Post post) async {
    try {
      dynamic postExists;
      print('userId in addNewDraft : ${post.user?.id}');
      if (post.getId != null || post.getId != 0) {
        postExists = await _conn!.execute(
          Sql.named('Select 1 from post p where p.id = @id'),
          parameters: {'id': post.getId},
        );
      }

      if (postExists.isNotEmpty && postExists != null) {
        await _conn!.execute(
          Sql.named('''
            update post
            SET headline = @headline, 
              body = @body, 
              is_published = @isPublished, 
              date_published = @date
            where id = @id
          '''),
          parameters: {
            'headline': post.getHeadline,
            'body': post.getText,
            'date': DateTime.now(),
            'isPublished': false,
            'id': post.getId,
          },
        );
      } else {
        if (post.getUser?.getId == null) {
          return MessageStatus(
            message: 'Пользователь не найден',
            status: false,
          );
        }
        await _conn!.execute(
          Sql.named('''
            insert into post
            (headline, body, id_user, is_published, date_published) 
            values (@headline, @body, @idUser, false, @date)
          '''),
          parameters: {
            'headline': post.getHeadline,
            'body': post.getText,
            'date': DateTime.now(),
            'idUser': post.getUser!.getId,
          },
        );
      }

      // if (post.getPhoto?.isNotEmpty ?? false) {
      //   await _conn!.execute(
      //     'delete from photo where id_post = @id',
      //     parameters: {'id': post.getId},
      //   );

      //   for (String? photo in post.getPhoto!) {
      //     await _conn!.execute(
      //       '''
      //         insert into photo(photo, id_post)
      //         VALUES (@photo, @id)
      //       ''',
      //       parameters: {'photo': photo, 'id': post.getId},
      //     );
      //   }
      // }

      return MessageStatus(
        message: postExists.isNotEmpty ? 'Пост обновлен' : 'Пост опубликован',
        status: true,
      );
    } catch (e) {
      print('add Draft = $e');
      return MessageStatus(message: 'Произошла ошибка: $e', status: false);
    }
  }

  // да
  @override
  Future<MessageStatus> deleteDraft(String? id) async {
    try {
      await _conn!.execute(
        Sql.named('delete from post where id = @id'),
        parameters: {'id': id},
      );
      return MessageStatus(message: 'Черновик успешно удалён', status: true);
    } catch (e) {
      print('delete Draft = $e');
      return MessageStatus(
        message: 'Произошла ошибка при удалении: $e',
        status: false,
      );
    }
  }

  // да
  @override
  Future<Pagination> getPostsUser(int idUser, int page) async {
    dynamic resTotal = await _conn!.execute(
      Sql.named('''
        Select count(*)
        from post p
        where p.id_user = @id
      '''),
      parameters: {'id': idUser},
    );

    Pagination paginationUserPosts = Pagination();
    paginationUserPosts.setTotal(resTotal[0][0]);

    List<dynamic> res = await _conn!.execute(
      Sql.named('''
        Select p.id, p.headline, p.date_published, u.last_name, u.name, 
          u.avatar, array_agg(ph.photo) as photo, p.is_published, 
          (SELECT COUNT(*) FROM likes pl WHERE pl.id_post = p.id) AS count_like,
          (SELECT COUNT(*) FROM comment c WHERE c.id_post = p.id) AS count_comments
        from post p
          left join users u on p.id_user = u.id
          left join photo ph on p.id = ph.id_post
        where p.id_user = @id
        group by p.id, p.headline, p.date_published, u.last_name, u.name, u.avatar
        order by p.date_published desc
        limit 5 offset @offset
      '''),
      parameters: {'offset': (page - 1) * 5, 'id': idUser},
    );

    List<Post> allPosts = [];
    for (dynamic result in res) {
      Post post = Post();
      post.setId(result[0]);
      post.setHeadline(result[1]);
      post.setDatePublished(result[2].toString());

      User user = User();
      user.setLastName(result[3]);
      user.setName(result[4]);
      user.setAvatar(result[5]);

      post.setUser(user);
      post.setPhoto(result[6] ?? []);
      post.setIsPublished(result[7]);
      post.setCountLike(result[8]);
      post.setCountComments(result[9]);

      allPosts.add(post);
    }

    paginationUserPosts.setPost(allPosts);
    paginationUserPosts.setHasMore((page * allPosts.length) < resTotal[0][0]);
    return paginationUserPosts;
  }

  // нет
  @override
  Future<MessageStatus> putLikeDislike(int postID, int userID) async {
    return MessageStatus();
  }

  // нет
  @override
  Future<Pagination> findPosts(String text, int page) async {
    return Pagination();
  }

  @override
  Future<User> loginToSystem(User user) async {
    try {
      final userResult = await _conn!.execute(
        Sql.named('''
          Select u.id, u.password 
          from users u 
          where u.email = @email
        '''),
        parameters: {'email': user.email?.toLowerCase().trim()},
      );

      if (userResult.isEmpty) {
        print('user.isEmpty');
        return User(
          code: 200,
          success: false,
          message: 'Неверный email или пароль',
        );
      } else {
        final userRow = userResult[0];
        final userId = userRow[0] as int;
        final userPassword = userRow[1] as String;

        print('userID = $userId');
        print('userPasswd = $userPassword');

        if (userPassword.contains(user.getPassword ?? '')) {
          print('Контеинс');
          return User(
            code: 200,
            success: true,
            message: 'Успешный вход',
            id: userId,
          );
        } else {
          print('не Контеинс');

          return User(
            code: 200,
            success: false,
            message: 'Неверный email или пароль',
          );
        }
      }
    } catch (e) {
      print('Произошла ошибка $e');
      return User(code: 200, success: false, message: 'Произошла ошибка $e');
    }
  }

  @override
  Future<User> registrationUser(User user) async {
    try {
      final userExists = await _conn!.execute(
        Sql.named(' Select u.id from users u where u.email = @email'),
        parameters: {'email': user.email?.toLowerCase().trim()},
      );

      if (userExists.isEmpty) {
        final result = await _conn!.execute(
          Sql.named('''
            insert into users 
            (email, password, created_at, date_last_entered)
            values (@email, @password, @created_at, @date_last_entered) 
            returning id
          '''),
          parameters: {
            'email': user.email?.toLowerCase().trim(),
            'password': user.password?.trim(),
            'created_at': DateTime.now(),
            'date_last_entered': DateTime.now(),
          },
        );

        print('result = ${result}');
        print('id = ${result[0][0]}');

        if (result.isNotEmpty) {
          final id = result[0][0] as int;
          print('Успееееех в сторайдж');

          return User(
            id: id,
            message: 'Успешная регистрация',
            code: 200,
            success: true,
          );
        } else {
          return User(
            code: 200,
            message: 'Возникла ошибка при регистрации. Попробуйте позже',
            success: false,
          );
        }
      } else {
        print(
          'Возникла проблема при обработке запроса. Проверьте данные и попробуйте снова.',
        );

        return User(
          code: 200,
          message:
              'Возникла проблема при обработке запроса. \nПроверьте данные и попробуйте снова.',
          success: false,
        );
      }
    } catch (e) {
      print('error: $e');
      return User(message: 'Ошибка регистрации: $e', code: 200, success: false);
    }
  }
}
