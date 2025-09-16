import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/news_controller.dart';
import '../controllers/theme_controller.dart';
import '../widgets/news_card.dart';
import '../widgets/category_chips.dart';
import 'search_page.dart';
import 'favorites_page.dart';

class HomePage extends StatelessWidget {
  final NewsController newsController = Get.put(NewsController());
  final ThemeController themeController = Get.find<ThemeController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      // ===== APP BAR =====
      appBar: AppBar(
        title: const Text(
          "Berita Terkini",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: "Cari Berita",
            onPressed: () => Get.to(() => SearchPage()),
          ),
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.redAccent),
            tooltip: "Favorit",
            onPressed: () => Get.to(() => FavoritesPage()),
          ),
          IconButton(
            icon: Obx(() => Icon(
                  themeController.isDarkMode.value
                      ? Icons.light_mode
                      : Icons.dark_mode,
                )),
            tooltip: "Ganti Tema",
            onPressed: () => themeController.toggleTheme(),
          ),
        ],
      ),

      // ===== BODY =====
      body: Column(
        children: [
          // Category Chips
          SizedBox(height: 50, child: CategoryChips()),

          // News List
          Expanded(
            child: Obx(() {
              if (newsController.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (newsController.errorMessage.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 70, color: Colors.redAccent),
                      const SizedBox(height: 10),
                      Text(newsController.errorMessage.value),
                      TextButton.icon(
                        onPressed: () => newsController.refreshNews(),
                        icon: const Icon(Icons.refresh),
                        label: const Text("Coba Lagi"),
                      ),
                    ],
                  ),
                );
              }

              if (newsController.articles.isEmpty) {
                return const Center(
                  child: Text("Belum ada berita tersedia"),
                );
              }

              return RefreshIndicator(
                onRefresh: () async => newsController.refreshNews(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: newsController.articles.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: NewsCard(article: newsController.articles[index]),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),

      // ===== SIMPLE BOTTOM NAV =====
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 1) Get.to(() => SearchPage());
          if (index == 2) Get.to(() => FavoritesPage());
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded), label: "Beranda"),
          BottomNavigationBarItem(
              icon: Icon(Icons.search_rounded), label: "Cari"),
          BottomNavigationBarItem(
              icon: Icon(Icons.favorite_rounded), label: "Favorit"),
        ],
      ),
    );
  }
}
