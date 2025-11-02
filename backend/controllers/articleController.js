const Article = require("../models/Article");

const articleController = {
  // Get all articles with pagination
  getAllArticles: async (req, res) => {
    try {
      const page = parseInt(req.query.page) || 1;
      const limit = parseInt(req.query.limit) || 10;
      const category = req.query.category;
      const search = req.query.search;

      let query = { isPublished: true };

      if (category) {
        query.category = category;
      }

      if (search) {
        query.$text = { $search: search };
      }

      const articles = await Article.find(query)
        .populate("author", "username firstName lastName profileImage")
        .sort({ createdAt: -1 })
        .limit(limit * 1)
        .skip((page - 1) * limit);

      const total = await Article.countDocuments(query);

      res.json({
        articles,
        totalPages: Math.ceil(total / limit),
        currentPage: page,
        total,
      });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  },

  // Get article by ID
  getArticleById: async (req, res) => {
    try {
      const article = await Article.findByIdAndUpdate(
        req.params.id,
        { $inc: { views: 1 } },
        { new: true }
      ).populate("author", "username firstName lastName profileImage");

      if (!article) {
        return res.status(404).json({ error: "Article not found" });
      }
      res.json(article);
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  },

  // Create new article
  createArticle: async (req, res) => {
    try {
      const article = new Article({
        ...req.body,
        author: req.user.id,
      });

      await article.save();
      await article.populate(
        "author",
        "username firstName lastName profileImage"
      );

      res.status(201).json(article);
    } catch (error) {
      res.status(400).json({ error: error.message });
    }
  },

  // Update article
  updateArticle: async (req, res) => {
    try {
      const article = await Article.findOneAndUpdate(
        { _id: req.params.id, author: req.user.id },
        req.body,
        { new: true, runValidators: true }
      ).populate("author", "username firstName lastName profileImage");

      if (!article) {
        return res
          .status(404)
          .json({ error: "Article not found or unauthorized" });
      }

      res.json(article);
    } catch (error) {
      res.status(400).json({ error: error.message });
    }
  },

  // Delete article
  deleteArticle: async (req, res) => {
    try {
      const article = await Article.findOneAndDelete({
        _id: req.params.id,
        author: req.user.id,
      });

      if (!article) {
        return res
          .status(404)
          .json({ error: "Article not found or unauthorized" });
      }

      res.json({ message: "Article deleted successfully" });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  },

  // Get user's articles
  getUserArticles: async (req, res) => {
    try {
      const articles = await Article.find({ author: req.user.id })
        .populate("author", "username firstName lastName profileImage")
        .sort({ createdAt: -1 });

      res.json(articles);
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  },

  // Toggle like
  toggleLike: async (req, res) => {
    try {
      const article = await Article.findById(req.params.id);
      if (!article) {
        return res.status(404).json({ error: "Article not found" });
      }

      article.likes = article.likes + 1;
      await article.save();

      res.json({ likes: article.likes });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  },
};

module.exports = articleController;
