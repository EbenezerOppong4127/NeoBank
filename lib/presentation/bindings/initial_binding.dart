import 'package:get/get.dart';
import '../controllers/account_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/ledger_controller.dart';
import '../controllers/nav_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AuthController(), fenix: true);
    Get.lazyPut(() => AccountController(), fenix: true);
    Get.lazyPut(() => LedgerController(), fenix: true);
    Get.lazyPut(() => NavController(), fenix: true);
  }
}
