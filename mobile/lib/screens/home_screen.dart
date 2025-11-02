import '/providers/theme_provider.dart';
import '/providers/article_provider.dart';
import '/models/article.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'article_screen.dart';
import 'detail_screen.dart';
import 'settings_screen.dart';
import 'profile_screen.dart';

import '../widgets/add_article_dialog.dart';
import '../widgets/custom_text.dart';

class HomeScreen extends StatefulWidget {
  final String username;
  const HomeScreen({super.key, this.username = ''});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String searchQuery = '';
  String? selectedCategory;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadInitialData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ArticleProvider>().loadArticles(refresh: true);
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreArticles();
    }
  }

  void _loadMoreArticles() {
    context.read<ArticleProvider>().loadArticles(
      search: searchQuery.isEmpty ? null : searchQuery,
      category: selectedCategory,
    );
  }

  void _onSearchChanged(String value) {
    setState(() {
      searchQuery = value;
    });
    _debounceSearch();
  }

  Timer? _debounceTimer;
  void _debounceSearch() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      context.read<ArticleProvider>().loadArticles(
        refresh: true,
        search: searchQuery.isEmpty ? null : searchQuery,
        category: selectedCategory,
      );
    });
  }

  void _addArticle(Map<String, dynamic> articleData) async {
    final articleProvider = context.read<ArticleProvider>();

    final article = await articleProvider.createArticle(
      title: articleData['title'],
      content: articleData['content'],
      category: articleData['category'] ?? 'Other',
      isPublished: articleData['status'] == 'active',
    );

    if (article != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Article created successfully!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to create article: ${articleProvider.error}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _updateArticle(Map<String, dynamic> updatedArticle) async {
    final articleProvider = context.read<ArticleProvider>();

    final article = await articleProvider.updateArticle(
      id: updatedArticle['id'],
      title: updatedArticle['title'],
      content: updatedArticle['content'],
      category: updatedArticle['category'] ?? 'Other',
      isPublished: updatedArticle['status'] == 'active',
    );

    if (article != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Article updated successfully!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update article: ${articleProvider.error}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeModel = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        elevation: 2,
        title: CustomText(
          text: _getAppBarTitle(),
          fontSize: 20.sp,
          fontWeight: FontWeight.w600,
        ),
        actions: [
          if (_selectedIndex ==
              0) // Only show refresh and settings on Articles tab
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                context.read<ArticleProvider>().loadArticles(refresh: true);
              },
            ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        children: [
          // Home/Articles Tab - Your existing article list with search and filters
          Consumer<ArticleProvider>(
            builder: (context, articleProvider, child) {
              return RefreshIndicator(
                onRefresh: () => articleProvider.loadArticles(refresh: true),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Search Bar
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search articles...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    _onSearchChanged('');
                                  },
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          filled: true,
                          fillColor: Theme.of(
                            context,
                          ).cardColor.withOpacity(0.1),
                        ),
                        onChanged: _onSearchChanged,
                      ),
                      const SizedBox(height: 16),

                      // Category Filter
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            FilterChip(
                              label: const Text('All'),
                              selected: selectedCategory == null,
                              onSelected: (selected) {
                                setState(() {
                                  selectedCategory = null;
                                });
                                context.read<ArticleProvider>().loadArticles(
                                  refresh: true,
                                  search: searchQuery.isEmpty
                                      ? null
                                      : searchQuery,
                                );
                              },
                            ),
                            const SizedBox(width: 8),
                            ...[
                                  'Technology',
                                  'Health',
                                  'Business',
                                  'Sports',
                                  'Entertainment',
                                  'Other',
                                ]
                                .map(
                                  (category) => Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: FilterChip(
                                      label: Text(category),
                                      selected: selectedCategory == category,
                                      onSelected: (selected) {
                                        setState(() {
                                          selectedCategory = selected
                                              ? category
                                              : null;
                                        });
                                        context
                                            .read<ArticleProvider>()
                                            .loadArticles(
                                              refresh: true,
                                              search: searchQuery.isEmpty
                                                  ? null
                                                  : searchQuery,
                                              category: selectedCategory,
                                            );
                                      },
                                    ),
                                  ),
                                )
                                .toList(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Error Display
                      if (articleProvider.error != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error, color: Colors.red),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  articleProvider.error!,
                                  style: const TextStyle(color: Colors.red),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.red,
                                ),
                                onPressed: () => articleProvider.clearError(),
                              ),
                            ],
                          ),
                        ),

                      // Article List
                      Expanded(
                        child: ArticleList(
                          articles: articleProvider.articles,
                          isLoading: articleProvider.isLoading,
                          hasMoreData: articleProvider.hasMoreData,
                          scrollController: _scrollController,
                          onUpdate: _updateArticle,
                          onDelete: (articleId) async {
                            final success = await articleProvider.deleteArticle(
                              articleId,
                            );
                            if (success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Article deleted successfully!',
                                  ),
                                ),
                              );
                            }
                          },
                          onLike: (articleId) =>
                              articleProvider.toggleLike(articleId),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Notifications Tab - Use ArticleScreen here
          const ArticleScreen(),

          // Profile Tab - Use ProfileScreen
          const ProfileScreen(), // Changed from placeholder
        ],
      ),
      floatingActionButton: _selectedIndex == 0
          ? Consumer<ArticleProvider>(
              builder: (context, articleProvider, child) {
                return FloatingActionButton.extended(
                  onPressed: articleProvider.isLoading
                      ? null
                      : () {
                          showDialog(
                            context: context,
                            builder: (_) =>
                                AddArticleDialog(onAdd: _addArticle),
                          );
                        },
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                );
              },
            )
          : null, // Only show FAB on Articles tab
      bottomNavigationBar: BottomNavigationBar(
        showSelectedLabels: false,
        showUnselectedLabels: false,
        onTap: _onTappedBar,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.article), label: 'Articles'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        currentIndex: _selectedIndex,
      ),
    );
  }

  String _getAppBarTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'Home';
      case 1:
        return 'Articles';
      case 2:
        return 'Profile';
      default:
        return 'Home';
    }
  }

  void _onTappedBar(int value) {
    setState(() {
      _selectedIndex = value;
    });
    _pageController.animateToPage(
      value,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }
}

class ArticleList extends StatelessWidget {
  final List<Article> articles;
  final bool isLoading;
  final bool hasMoreData;
  final ScrollController scrollController;
  final Function(Map<String, dynamic>)? onUpdate;
  final Function(String)? onDelete;
  final Function(String)? onLike;

  const ArticleList({
    super.key,
    required this.articles,
    required this.isLoading,
    required this.hasMoreData,
    required this.scrollController,
    this.onUpdate,
    this.onDelete,
    this.onLike,
  });

  @override
  Widget build(BuildContext context) {
    if (articles.isEmpty && isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (articles.isEmpty && !isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.article_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No articles found',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: scrollController,
      itemCount: articles.length + (hasMoreData ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == articles.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final article = articles[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailScreen(
                  article: {
                    'id': article.id,
                    'title': article.title,
                    'author': article.author,
                    'content': article.content,
                    'date': article.formattedDate,
                    'status': article.status,
                    'category': article.category,
                  },
                  onUpdate: onUpdate,
                ),
              ),
            );
          },
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 4,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          article.title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Theme.of(
                              context,
                            ).textTheme.titleLarge?.color,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: article.isPublished
                              ? Colors.green.withOpacity(0.1)
                              : Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: article.isPublished
                                ? Colors.green
                                : Colors.orange,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          article.status.toUpperCase(),
                          style: TextStyle(
                            color: article.isPublished
                                ? Colors.green
                                : Colors.orange,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'By ${article.author}',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.color?.withOpacity(0.7),
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Text(
                        article.category,
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    article.content,
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        article.formattedDate,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodySmall?.color,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.favorite_border, size: 18),
                            onPressed: () => onLike?.call(article.id),
                          ),
                          Text('${article.likes}'),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.visibility,
                            size: 18,
                            color: Theme.of(context).textTheme.bodySmall?.color,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${article.views}',
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).textTheme.bodySmall?.color,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
