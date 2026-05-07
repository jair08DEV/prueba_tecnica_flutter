import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../../../app/services/api_service.dart';
import '../../../app/services/connectivity_service.dart';
import '../models/pokemon_model.dart';

class HomeController extends GetxController {
  final ApiService _apiService = ApiService();
  late final ConnectivityService _connectivity;

  var isLoading = false.obs;
  var pokemonList = <PokemonModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _connectivity = Get.find<ConnectivityService>();
    fetchPokemons();
    ever(_connectivity.isOnline, (bool online) {
      if (online) _onReconnect();
    });
  }

  Future<void> fetchPokemons() async {
    try {
      isLoading.value = true;

      if (_connectivity.isOnline.value) {
        try {
          final data = await _apiService.getPokemons();
          pokemonList.value = data;
          await _saveToCache(data);
          return;
        } catch (_) {
          // API falló, usar caché
        }
      }

      final box = await Hive.openBox('pokemonBox');
      if (box.isNotEmpty) {
        final localData = box.values.toList();
        pokemonList.value = localData
            .map((e) => PokemonModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } else {
        Get.snackbar(
          'Sin conexión',
          'No hay datos guardados. Conéctate a internet para cargar los Pokémon.',
          duration: const Duration(seconds: 4),
        );
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _onReconnect() async {
    if (pokemonList.isEmpty) {
      fetchPokemons();
    } else {
      _refreshFromApiSilently();
    }
  }

  Future<void> _refreshFromApiSilently() async {
    try {
      final data = await _apiService.getPokemons();
      pokemonList.value = data;
      await _saveToCache(data);
    } catch (_) {
      // Sin internet o error: conservar datos en pantalla
    }
  }

  Future<void> _saveToCache(List<PokemonModel> data) async {
    final box = await Hive.openBox('pokemonBox');
    await box.clear();
    for (final pokemon in data) {
      await box.put(pokemon.name, pokemon.toJson());
    }
  }
}
