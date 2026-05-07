import 'package:get/get.dart';
import '../../modules/auth/views/login_view.dart';
import '../../modules/auth/views/register_view.dart';
import '../../modules/home/views/home_view.dart';
import '../../modules/detail/views/detail_view.dart';
import '../../modules/splash/views/splash_view.dart';

class AppRoutes {
  static final routes = [
    GetPage(
      name: '/splash',
      page: () => SplashView(),
    ),
    GetPage(
      name: '/',
      page: () => LoginView(),
    ),
    GetPage(
      name: '/register',
      page: () => RegisterView(),
    ),
    GetPage(
      name: '/home',
      page: () => HomeView(),
    ),
    GetPage(
      name: '/detail',
      page: () => DetailView(),
    ),
  ];
}
