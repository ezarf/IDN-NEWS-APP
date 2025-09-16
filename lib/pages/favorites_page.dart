import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/news_controller.dart';
import '../widgets/news_card.dart';

class FavoritesPage extends StatelessWidget {
  final NewsController controller = Get.find<NewsController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(), // tombol back
        ),
        title: Text(
          'Favorit Saya',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        actions: [
          Obx(() => controller.favoriteArticles.isNotEmpty
              ? PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: Colors.black87),
                  onSelected: (value) {
                    if (value == 'clear') _showClearAllDialog();
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'clear',
                      child: Row(
                        children: [
                          Icon(Icons.delete_forever, color: Colors.red),
                          SizedBox(width: 8),
                          Text("Hapus Semua"),
                        ],
                      ),
                    ),
                  ],
                )
              : SizedBox.shrink()),
        ],
      ),
      body: Obx(() {
        return AnimatedSwitcher(
          duration: Duration(milliseconds: 400),
          child: controller.favoriteArticles.isEmpty
              ? _buildEmptyState()
              : ListView.separated(
                  key: ValueKey("list"),
                  padding: EdgeInsets.all(12),
                  itemCount: controller.favoriteArticles.length,
                  separatorBuilder: (_, __) => SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    return NewsCard(
                      article: controller.favoriteArticles[index],
                      showFavoriteButton: true,
                    );
                  },
                ),
        );
      }),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      key: ValueKey("empty"),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border, size: 100, color: Colors.grey[400]),
          SizedBox(height: 20),
          Text(
            "Belum ada berita favorit",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Tambahkan berita ke favorit dengan menekan ikon hati",
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showClearAllDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Hapus Semua Favorit'),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus semua berita favorit?',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Batal'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              controller.favoriteArticles.clear();
              Get.back();
              Get.snackbar(
                'Favorit',
                'Semua berita favorit berhasil dihapus',
                backgroundColor: Colors.red[400],
                colorText: Colors.white,
                snackPosition: SnackPosition.BOTTOM,
                margin: EdgeInsets.all(12),
                borderRadius: 12,
              );
            },
            icon: Icon(Icons.delete, color: Colors.white),
            label: Text('Hapus Semua'),
          ),
        ],
      ),
    );
  }
}
