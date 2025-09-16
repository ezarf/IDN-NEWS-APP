import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/news_controller.dart';
import '../widgets/news_card.dart';

class SearchPage extends StatelessWidget {
  final NewsController controller = Get.find<NewsController>();
  final TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton( // 🔙 Tombol Back
          icon: Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
        title: Container(
          padding: EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(30),
          ),
          child: TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: "Cari berita...",
              border: InputBorder.none,
              icon: Icon(Icons.search, color: Colors.grey),
            ),
            onSubmitted: (value) {
              if (value.isNotEmpty) {
                controller.searchNews(value);
              }
            },
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.clear, color: Colors.grey[700]),
            onPressed: () {
              searchController.clear();
              controller.clearSearch();
            },
          ),
        ],
      ),
      body: Obx(() {
        return AnimatedSwitcher(
          duration: Duration(milliseconds: 400),
          child: _buildBody(context),
        );
      }),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (controller.isLoading.value) {
      return Center(
        key: ValueKey("loading"),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text("Mencari berita...", style: TextStyle(fontSize: 16)),
          ],
        ),
      );
    }

    if (controller.searchQuery.value.isEmpty) {
      return _emptyState(
        icon: Icons.search,
        text: "Masukkan kata kunci untuk mencari berita",
      );
    }

    if (controller.errorMessage.isNotEmpty) {
      return _emptyState(
        icon: Icons.error_outline,
        text: controller.errorMessage.value,
        isError: true,
        action: () =>
            controller.searchNews(controller.searchQuery.value),
      );
    }

    if (controller.articles.isEmpty) {
      return _emptyState(
        icon: Icons.search_off,
        text: 'Tidak ada hasil untuk "${controller.searchQuery.value}"',
      );
    }

    return Column(
      key: ValueKey("results"),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Hasil pencarian untuk: "${controller.searchQuery.value}"',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: EdgeInsets.all(8),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // Grid 2 kolom
              childAspectRatio: 0.8,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: controller.articles.length,
            itemBuilder: (context, index) {
              return NewsCard(article: controller.articles[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String text,
    bool isError = false,
    VoidCallback? action,
  }) {
    return Center(
      key: ValueKey(text),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: isError ? Colors.red : Colors.grey),
          SizedBox(height: 16),
          Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
          if (action != null) ...[
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: action,
              child: Text("Coba Lagi"),
            ),
          ]
        ],
      ),
    );
  }
}
