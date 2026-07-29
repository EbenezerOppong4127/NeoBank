import 'package:get/get.dart';

import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/change_password.dart';
import '../../domain/usecases/login_user.dart';
import '../../domain/usecases/logout_user.dart';
import '../../domain/usecases/register_user.dart';

class AuthController extends GetxController {
  AuthController({
    RegisterUser? registerUser,
    LoginUser? loginUser,
    LogoutUser? logoutUser,
    ChangePassword? changePassword,
  })  : _registerUser = registerUser ?? RegisterUser(AuthRepositoryImpl()),
        _loginUser = loginUser ?? LoginUser(AuthRepositoryImpl()),
        _logoutUser = logoutUser ?? LogoutUser(AuthRepositoryImpl()),
        _changePassword = changePassword ?? ChangePassword(AuthRepositoryImpl());

  final RegisterUser _registerUser;
  final LoginUser _loginUser;
  final LogoutUser _logoutUser;
  final ChangePassword _changePassword;

  final Rxn<User> currentUser = Rxn<User>();
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final user = await _registerUser(name: name, email: email, password: password);
      currentUser.value = user;
      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final user = await _loginUser(email: email, password: password);
      currentUser.value = user;
      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _logoutUser();
    currentUser.value = null;
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final userId = currentUser.value?.id;
    if (userId == null) return false;

    isLoading.value = true;
    errorMessage.value = null;
    try {
      await _changePassword(
        userId: userId,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
