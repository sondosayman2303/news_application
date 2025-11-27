import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:news_project/core/resources/color_manager.dart';
import 'package:news_project/model/source_response/source.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../articles_response/article.dart';
import '../../core/remote/api_manager.dart';
import 'article_item.dart';





class ArticlesWidget extends StatefulWidget {
  final Source source;
  final bool isSearching;
  final String query;

  ArticlesWidget({
    required this.source,
    this.isSearching = false,
    this.query = "",
  });

  @override
  State<ArticlesWidget> createState() => _ArticlesWidgetState();
}

class _ArticlesWidgetState extends State<ArticlesWidget> {
  int? selectedIndex;

  Future<void> _openArticleLink(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            "Could not open article",
            style: TextStyle(color: Colors.black, fontSize: 16),
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: "Close",
            textColor: Colors.white,
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: widget.isSearching && widget.query.isNotEmpty
          ? ApiManager.searchArticles(widget.query)
          : ApiManager.getArticles(widget.source.id!),

      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text(snapshot.error.toString()));
        }
        var articlesResponse = snapshot.data;
        if (articlesResponse?.status == "error") {
          return Center(child: Text(articlesResponse?.message ?? ""));
        }
        var articles = articlesResponse?.articles ?? [];

        return ListView.separated(
          itemCount: articles.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final isSelected = selectedIndex == index;
            return InkWell(
              onTap: () {
                setState(() {
                  selectedIndex = index;
                });
              },
              child: Card(
                color: isSelected
                    ? ColorManager.lightPrimaryColor
                    : ColorManager.lightSecondaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ArticleItem(articles[index] as Article),
                      if (selectedIndex == index) ...[
                        const SizedBox(height: 12),
                        Text(
                          articles[index].title ?? "",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              final url = articles[index].url ?? "";
                              if (url.isNotEmpty) {
                                _openArticleLink(url);
                              }
                              print("done");
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                              ColorManager.lightSecondaryColor,
                              foregroundColor: ColorManager.lightPrimaryColor,
                              padding:
                              const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              "View Full Article",
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}