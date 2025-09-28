import 'package:get_storage/get_storage.dart';
import '../models/user.dart';

class GetStorageUtil {
  late final GetStorage box;

  GetStorageUtil() {
    box = GetStorage();
  }

  void setIsLogin(bool isLogin) {
    box.write("isLogin", isLogin);
  }

  bool isLogin() {
    return box.hasData("isLogin") ? box.read("isLogin") : false;
  }

  void setIsFirstTimeOpenApp(bool value) {
    box.write('first_time_open', value);
  }

  bool getIsFirstTimeOpenApp() {
    return box.read("first_time_open") ?? true;
  }

  void setUser(User user) {
    setIsLogin(true);
    box.write('user', userToJson(user));
  }

  User getUser() {
    return userFromJson(box.read('user'));
  }

  void logout() {
    setIsLogin(false);
    box.remove(
      'user',
    );
  }

  void setFcmToken(String val) {
    box.write("fcm_token", val);
  }

  String getFcmToken() {
    return box.read("fcm_token") ?? '';
  }
}
