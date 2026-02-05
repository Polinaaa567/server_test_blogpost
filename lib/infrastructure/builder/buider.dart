import 'package:server_test_blogpost/application/service/post_service.dart';
import 'package:server_test_blogpost/application/service/user_service.dart';
import 'package:server_test_blogpost/application/storage_interface/hash_using.dart';
import 'package:server_test_blogpost/application/storage_interface/idatabase.dart';
import 'package:server_test_blogpost/application/storage_interface/storage_using.dart';
import 'package:server_test_blogpost/infrastructure/crypto/hash.dart';
import 'package:server_test_blogpost/infrastructure/repository/storage.dart';

class Builder {
  IDatabase storage = FactoryDatabase.createDatabase();
  IPostService servicePost = FactoryPostService.createPostService();
  IUserService serviceUser = FactoryUserService.createUserService();
  IHash hash = FactoryHash.createHash();

  IPostService buildServicePost() {
    storage.connect();
    (servicePost as IStorageUsing).useStorage(storage);
    return servicePost;
  }

  IUserService buildServiceUser() {
    storage.connect();
    (serviceUser as IStorageUsing).useStorage(storage);
    (serviceUser as IHashUsing).useHash(hash);
    return serviceUser;
  }
}
