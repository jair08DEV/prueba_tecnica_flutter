import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../../../app/services/connectivity_service.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  var isLoading = false.obs;
  var isSyncing = false.obs;
  var isSynced = false.obs;

  @override
  void onInit() {
    super.onInit();
    _seedDefaultUser();
    _checkSyncStatus();
    ever(Get.find<ConnectivityService>().isOnline, (bool online) {
      if (online) autoSyncToFirebase();
    });
  }

  Future<void> _seedDefaultUser() async {
    final box = await Hive.openBox('local_users');
    if (!box.containsKey('jairdev@dev.com')) {
      await box.put('jairdev@dev.com', '123456789');
    }
  }

  Future<void> _checkSyncStatus() async {
    isSynced.value = _auth.currentUser != null;
  }

  bool _esErrorFirebaseNoConfigurado(FirebaseAuthException e) {
    const codigos = ['configuration-not-found', 'operation-not-allowed'];
    const mensajes = ['CONFIGURATION_NOT_FOUND', 'OPERATION_NOT_ALLOWED'];
    return codigos.contains(e.code) ||
        mensajes.any((m) => (e.message ?? '').contains(m));
  }

  /// Sincroniza automáticamente cuando vuelve la conexión, si hay sync pendiente.
  Future<void> autoSyncToFirebase() async {
    if (isSynced.value || isSyncing.value) return;
    final session = await Hive.openBox('session');
    final pending =
        session.get('pendingFirebaseSync', defaultValue: false) as bool;
    if (!pending) return;
    await syncToFirebase();
    if (isSynced.value) {
      await session.put('pendingFirebaseSync', false);
    }
  }

  Future<void> syncToFirebase() async {
    if (isSynced.value) {
      Get.snackbar('Sincronizado', 'Tu cuenta ya está en Firebase',
          duration: const Duration(seconds: 2));
      return;
    }
    try {
      isSyncing.value = true;
      final session = await Hive.openBox('session');
      final email = session.get('email') as String?;
      if (email == null) {
        Get.snackbar('Error', 'No se encontró el usuario actual');
        return;
      }
      final localUsers = await Hive.openBox('local_users');
      final password = localUsers.get(email) as String?;
      if (password == null) {
        Get.snackbar('Error', 'No se encontró la contraseña local');
        return;
      }
      try {
        await _auth.createUserWithEmailAndPassword(
            email: email, password: password);
        isSynced.value = true;
        await session.put('pendingFirebaseSync', false);
        Get.snackbar('Éxito', 'Cuenta sincronizada con Firebase',
            duration: const Duration(seconds: 3));
      } on FirebaseAuthException catch (e) {
        if (e.code == 'email-already-in-use') {
          isSynced.value = true;
          await session.put('pendingFirebaseSync', false);
          Get.snackbar('Sincronizado', 'La cuenta ya existe en Firebase');
        } else if (_esErrorFirebaseNoConfigurado(e)) {
          Get.snackbar(
            'Firebase no configurado',
            'Habilita Email/Password en Firebase Console → Authentication → Sign-in method',
            duration: const Duration(seconds: 5),
          );
        } else {
          Get.snackbar('Error al sincronizar', _mensajeError(e),
              duration: const Duration(seconds: 4));
        }
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isSyncing.value = false;
    }
  }

  String _mensajeError(dynamic e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'Este correo ya está registrado';
        case 'invalid-email':
          return 'El correo no es válido';
        case 'weak-password':
          return 'La contraseña es muy débil';
        case 'user-not-found':
          return 'No existe una cuenta con ese correo';
        case 'wrong-password':
          return 'Contraseña incorrecta';
        case 'user-disabled':
          return 'Esta cuenta fue deshabilitada';
        case 'too-many-requests':
          return 'Demasiados intentos. Intenta más tarde';
        case 'network-request-failed':
          return 'Sin conexión a internet';
        case 'operation-not-allowed':
        case 'configuration-not-found':
          return 'Email/Password no habilitado en Firebase Console';
        default:
          return 'Error (${e.code}): ${e.message}';
      }
    }
    return e.toString();
  }

  Future<void> register(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar('Error', 'Completa todos los campos');
      return;
    }
    if (!GetUtils.isEmail(email)) {
      Get.snackbar('Error', 'Correo inválido');
      return;
    }
    if (password.length < 6) {
      Get.snackbar('Error', 'La contraseña debe tener mínimo 6 caracteres');
      return;
    }
    try {
      isLoading.value = true;
      final localUsers = await Hive.openBox('local_users');
      if (localUsers.containsKey(email)) {
        Get.snackbar('Error', 'Este correo ya está registrado');
        return;
      }
      bool firebaseOk = false;
      try {
        await _auth.createUserWithEmailAndPassword(
            email: email, password: password);
        firebaseOk = true;
      } on FirebaseAuthException catch (e) {
        // Sin internet o Firebase no configurado → guardar solo local
        if (!_esErrorFirebaseNoConfigurado(e) &&
            e.code != 'network-request-failed') {
          rethrow;
        }
      }
      await localUsers.put(email, password);
      final session = await Hive.openBox('session');
      await session.put('logged', true);
      await session.put('email', email);
      await session.put('pendingFirebaseSync', !firebaseOk);
      isSynced.value = firebaseOk;
      Get.snackbar('Éxito', 'Cuenta creada correctamente');
      Get.offAllNamed('/home');
    } catch (e) {
      Get.snackbar('Error', _mensajeError(e),
          duration: const Duration(seconds: 4));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar('Error', 'Completa todos los campos');
      return;
    }
    if (!GetUtils.isEmail(email)) {
      Get.snackbar('Error', 'Correo inválido');
      return;
    }
    if (password.length < 6) {
      Get.snackbar('Error', 'La contraseña debe tener mínimo 6 caracteres');
      return;
    }
    try {
      isLoading.value = true;
      final localUsers = await Hive.openBox('local_users');
      final localPassword = localUsers.get(email);
      final session = await Hive.openBox('session');

      if (localPassword != null && localPassword == password) {
        await session.put('logged', true);
        await session.put('email', email);
        final pending =
            session.get('pendingFirebaseSync', defaultValue: false) as bool;
        isSynced.value = _auth.currentUser != null && !pending;
        Get.offAllNamed('/home');
        return;
      }

      await _auth.signInWithEmailAndPassword(email: email, password: password);
      await session.put('logged', true);
      await session.put('email', email);
      await session.put('pendingFirebaseSync', false);
      isSynced.value = true;
      Get.offAllNamed('/home');
    } catch (e) {
      Get.snackbar('Error', _mensajeError(e),
          duration: const Duration(seconds: 4));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    final box = await Hive.openBox('session');
    await box.put('logged', false);
    await box.delete('email');
    isSynced.value = false;
    Get.offAllNamed('/');
  }
}
