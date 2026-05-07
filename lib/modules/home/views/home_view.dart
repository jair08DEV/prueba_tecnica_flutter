import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/services/connectivity_service.dart';

class HomeView extends StatelessWidget {
  final HomeController controller = Get.put(HomeController());
  final AuthController authController = Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.catching_pokemon, color: Colors.white, size: 22),
            SizedBox(width: 8),
            Text('PokéDex'),
          ],
        ),
        actions: [
          Obx(() {
            if (authController.isSyncing.value) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                ),
              );
            }
            return IconButton(
              onPressed: () => authController.syncToFirebase(),
              icon: Icon(
                authController.isSynced.value
                    ? Icons.cloud_done
                    : Icons.cloud_upload_outlined,
              ),
              tooltip: authController.isSynced.value
                  ? 'Sincronizado con Firebase'
                  : 'Sincronizar con Firebase',
            );
          }),
          IconButton(
            onPressed: () => authController.logout(),
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Cargando Pokémons...',
                    style: TextStyle(color: AppTheme.textMuted)),
              ],
            ),
          );
        }

        return Column(
          children: [
            _buildOfflineBanner(),
            _buildHeader(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => controller.fetchPokemons(),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  itemCount: controller.pokemonList.length,
                  itemBuilder: (_, index) {
                    final pokemon = controller.pokemonList[index];
                    return _buildPokemonCard(pokemon.name, index);
                  },
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildOfflineBanner() {
    return Obx(() {
      final isOnline = Get.find<ConnectivityService>().isOnline.value;
      if (isOnline) return const SizedBox.shrink();
      return Container(
        width: double.infinity,
        color: Colors.orange.shade100,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: const Row(
          children: [
            Icon(Icons.wifi_off, size: 16, color: Colors.orange),
            SizedBox(width: 8),
            Text(
              'Sin conexión — mostrando datos guardados',
              style: TextStyle(color: Colors.orange, fontSize: 13),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lista de Pokémons',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Obx(() => Text(
                '${controller.pokemonList.length} pokémons encontrados',
                style: const TextStyle(
                    color: AppTheme.textMuted, fontSize: 13),
              )),
        ],
      ),
    );
  }

  Widget _buildPokemonCard(String name, int index) {
    final colors = [
      const Color(0xFFe3f2fd),
      const Color(0xFFfce4ec),
      const Color(0xFFe8f5e9),
      const Color(0xFFfff3e0),
      const Color(0xFFf3e5f5),
    ];
    final iconColors = [
      const Color(0xFF1976d2),
      const Color(0xFFc62828),
      const Color(0xFF2e7d32),
      const Color(0xFFe65100),
      const Color(0xFF6a1b9a),
    ];
    final color = colors[index % colors.length];
    final iconColor = iconColors[index % iconColors.length];

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () {
          Get.toNamed(
              '/detail', arguments: controller.pokemonList[index]);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    controller.pokemonList[index].imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.catching_pokemon,
                      color: iconColor,
                      size: 26,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name[0].toUpperCase() + name.substring(1),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: AppTheme.textDark,
                      ),
                    ),
                    Text(
                      '#${(index + 1).toString().padLeft(3, '0')}',
                      style: const TextStyle(
                          color: AppTheme.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppTheme.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
