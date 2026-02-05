import 'package:server_test_blogpost/application/storage_interface/hash_using.dart';
import 'package:server_test_blogpost/application/storage_interface/idatabase.dart';
import 'package:server_test_blogpost/application/storage_interface/storage_using.dart';
import 'package:server_test_blogpost/entities/profile.dart';
import 'package:server_test_blogpost/infrastructure/crypto/hash.dart';

class FactoryUserService {
  static IUserService createUserService() {
    return UserService();
  }
}

abstract class IUserService {
  Future<User> registrationUser(User user);
  Future<User> loginToSystem(User user);
}

class UserService implements IUserService, IStorageUsing, IHashUsing {
  IDatabase? storage;
  IHash? hash;

  @override
  Future<User> registrationUser(User user) async {
    if (user.getPassword != null && user.getPassword != '') {
      final passwd = await hash!.hashPassword(user.getPassword ?? '');
      user.setPasswd(passwd);
    }

    return await storage!.registrationUser(user);
  }

  @override
  Future<User> loginToSystem(User user) async {
    if (user.getPassword != null && user.getPassword != '') {
      final passwd = await hash!.hashPassword(user.getPassword ?? '');
      user.setPasswd(passwd);
    }

    print('passwd hash = ${user.getPassword}');

    return await storage!.loginToSystem(user);
  }

  @override
  useStorage(storage) {
    this.storage = storage;
  }

  @override
  useHash(hash) {
    this.hash = hash;
  }
}
