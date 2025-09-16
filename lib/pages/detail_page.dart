import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/article.dart';
import '../controllers/news_controller.dart';

class DetailPage extends StatelessWidget {
  final Article article;
  final NewsController controller = Get.find<NewsController>();

  DetailPage({required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Hero Image dengan gradient + blur
          Hero(
            tag: article.url,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.55,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(article.urlToImage),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.7),
                      Colors.black.withOpacity(0.1),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Draggable Sheet (Konten)
          DraggableScrollableSheet(
            initialChildSize: 0.55,
            minChildSize: 0.55,
            maxChildSize: 0.95,
            builder: (context, scrollController) {
              return Container(
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(32),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      offset: Offset(0, -6),
                    )
                  ],
                ),
                child: SingleChildScrollView(
                  controller: scrollController,
                  physics: BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        article.title,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),
                      SizedBox(height: 16),

                      // Source + Date
                      Row(
                        children: [
                          Icon(Icons.public, size: 18, color: Colors.grey),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              article.source,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                          Text(
                            _formatDate(article.publishedAt),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),

                      if (article.author.isNotEmpty &&
                          article.author != 'Unknown Author')
                        Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Row(
                            children: [
                              Icon(Icons.person, size: 18, color: Colors.grey),
                              SizedBox(width: 6),
                              Text(
                                'Oleh: ${article.author}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),

                      SizedBox(height: 20),
                      Divider(thickness: 1.2),
                      SizedBox(height: 20),

                      // Description
                      Text(
                        article.description,
                        style: TextStyle(
                          fontSize: 17,
                          height: 1.7,
                        ),
                      ),
                      SizedBox(height: 16),

                      // Content
                      if (article.content.isNotEmpty &&
                          article.content != article.description)
                        Text(
                          article.content,
                          style: TextStyle(fontSize: 16, height: 1.7),
                        ),
                      SizedBox(height: 80), // biar ga ketutup tombol
                    ],
                  ),
                ),
              );
            },
          ),

          // Tombol Back + Favorite + Share
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _circleButton(
                    context,
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: () => Get.back(),
                  ),
                  Row(
                    children: [
                      Obx(
                        () => _circleButton(
                          context,
                          icon: controller.isFavorite(article)
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: controller.isFavorite(article)
                              ? Colors.redAccent
                              : Colors.white,
                          onTap: () => controller.toggleFavorite(article),
                        ),
                      ),
                      SizedBox(width: 10),
                      _circleButton(
                        context,
                        icon: Icons.share_rounded,
                        onTap: () => _shareArticle(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Floating Action Button "Baca Selengkapnya"
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: ElevatedButton(
              onPressed: () => _launchURL(article.url),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                backgroundColor: Colors.blueAccent,
                shadowColor: Colors.black45,
                elevation: 8,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.open_in_browser, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    "Baca Selengkapnya",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleButton(BuildContext context,
      {required IconData icon,
      required VoidCallback onTap,
      Color color = Colors.white}) {
    return InkWell(
      borderRadius: BorderRadius.circular(50),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black54,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 6,
              offset: Offset(0, 3),
            )
          ],
        ),
        padding: EdgeInsets.all(10),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      DateTime date = DateTime.parse(dateString);
      List<String> months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  void _launchURL(String url) async {
    if (url.isNotEmpty) {
      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        Get.snackbar('Error', 'Tidak dapat membuka link',
            snackPosition: SnackPosition.BOTTOM);
      }
    }
  }

  void _shareArticle() {
    Get.snackbar('Berbagi', 'Fitur berbagi akan segera tersedia',
        snackPosition: SnackPosition.BOTTOM);
  }
}
