import 'package:flutter/material.dart';
import '../widgets/add_article_dialog.dart';

class DetailScreen extends StatefulWidget {
  final Map<String, String> article;
  final Function(Map<String, dynamic>)? onUpdate; // Callback for updating article
  const DetailScreen({
    super.key, 
    required this.article,
    this.onUpdate,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool loading = false;

  Future<void> _updateArticle() async {
    setState(() => loading = true);
    await Future.delayed(const Duration(seconds: 2)); // Simulate API call
    setState(() {
      loading = false;
    });
  }

  void _showEditDialog() {
    showDialog(
      context: context,
      builder: (_) => AddArticleDialog(
        existingArticle: widget.article,
        onAdd: (updatedArticle) async {
          setState(() => loading = true);
          await Future.delayed(const Duration(seconds: 1)); // Simulate API call
          if (widget.onUpdate != null) {
            widget.onUpdate!(updatedArticle);
          }
          setState(() => loading = false);
          if (mounted) Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Article Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _showEditDialog,
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    widget.article['title'] ?? '',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 26,
                      height: 1.2,
                      color: Theme.of(context).textTheme.headlineMedium?.color,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Author and Status Row
                  Row(
                    children: [
                      Text(
                        'Author: ${widget.article['author'] ?? widget.article['publisher'] ?? 'Unknown'}',
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.8),
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: (widget.article['status'] == 'active') 
                              ? Colors.green.withOpacity(0.1)
                              : Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: (widget.article['status'] == 'active') 
                                ? Colors.green
                                : Colors.red,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          widget.article['status']?.toUpperCase() ?? 'UNKNOWN',
                          style: TextStyle(
                            color: (widget.article['status'] == 'active') 
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Article Content
                  Text(
                    widget.article['content'] ?? '',
                    style: TextStyle(
                      fontSize: 17, 
                      height: 1.5,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Edit Button
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: _showEditDialog,
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Article'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (loading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: Card(
                  margin: EdgeInsets.symmetric(horizontal: 40),
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(width: 16),
                        Text(
                          'Updating article...',
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
