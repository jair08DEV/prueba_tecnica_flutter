import 'dart:async';
import 'dart:io';
import 'package:get/get.dart';

class ConnectivityService extends GetxService {
  var isOnline = false.obs;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    _check();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _check());
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  Future<void> _check() async {
    bool newValue;
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      newValue = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      newValue = false;
    }
    if (newValue != isOnline.value) {
      isOnline.value = newValue;
    }
  }
}
