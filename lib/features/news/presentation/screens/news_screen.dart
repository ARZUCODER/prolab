import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:prolab/data/models/news_model.dart';
import 'package:prolab/data/repositories/news_repository.dart';
import 'package:prolab/features/news/presentation/widgets/news_card.dart';
import 'package:prolab/presentation/widgets/loading_indicator.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text('bottom_nav_news'.tr(), style: TextStyle(color: theme.colorScheme.onSurface)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: StreamBuilder<List<NewsModel>>(
        stream: NewsRepository().getNews(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator();
          }
          if (snapshot.hasError) {
            return Center(child: Text('error_generic'.tr(), style: TextStyle(color: theme.colorScheme.onSurface)));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('news_no_news_available'.tr(), style: TextStyle(color: theme.colorScheme.onSurface)));
          }

          final newsList = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: newsList.length,
            itemBuilder: (context, index) {
              return NewsCard(news: newsList[index]);
            },
          );
        },
      ),
    );
  }
}