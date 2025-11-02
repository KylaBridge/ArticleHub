const express = require("express");
const Article = require("../models/Article");
const User = require("../models/User");
const jwt = require("jsonwebtoken");
const router = express.Router();

// Middleware to verify JWT token
const auth = (req, res, next) => {
  const token = req.header("Authorization")?.replace("Bearer ", "");

  if (!token) {
    return res
      .status(401)
      .json({ error: "Access denied. No valid token provided." });
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = decoded;
    next();
  } catch (error) {
    res.status(401).json({ error: "Invalid token." });
  }
};

// Get all articles (public route with pagination)
router.get("/", async (req, res) => {
  try {
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 10;
    const search = req.query.search;
    const category = req.query.category;

    // Build query
    let query = {};

    if (search) {
      query.$or = [
        { title: { $regex: search, $options: "i" } },
        { content: { $regex: search, $options: "i" } },
      ];
    }

    if (category) {
      query.category = category;
    }

    // Only show published articles for public access
    query.isPublished = true;

    const skip = (page - 1) * limit;

    const articles = await Article.find(query)
      .populate("author", "firstName lastName username")
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(limit);

    const total = await Article.countDocuments(query);
    const totalPages = Math.ceil(total / limit);

    res.json({
      articles,
      currentPage: page,
      totalPages,
      total,
      hasNextPage: page < totalPages,
      hasPrevPage: page > 1,
    });
  } catch (error) {
    console.error("Get articles error:", error);
    res.status(500).json({ error: "Server error fetching articles" });
  }
});

// Get single article by ID
router.get("/:id", async (req, res) => {
  try {
    const article = await Article.findById(req.params.id).populate(
      "author",
      "firstName lastName username"
    );

    if (!article) {
      return res.status(404).json({ error: "Article not found" });
    }

    // Increment views
    article.views += 1;
    await article.save();

    res.json(article);
  } catch (error) {
    console.error("Get article error:", error);
    res.status(500).json({ error: "Server error fetching article" });
  }
});

// Create new article (protected route)
router.post("/", auth, async (req, res) => {
  try {
    const { title, content, category, tags, imageUrl, isPublished } = req.body;

    if (!title || !content) {
      return res.status(400).json({
        error: "Title and content are required",
      });
    }

    const article = new Article({
      title,
      content,
      author: req.user.userId,
      category: category || "Other",
      tags: tags || [],
      imageUrl,
      isPublished: isPublished || false,
    });

    await article.save();

    const populatedArticle = await Article.findById(article._id).populate(
      "author",
      "firstName lastName username"
    );

    res.status(201).json(populatedArticle);
  } catch (error) {
    console.error("Create article error:", error);
    res.status(500).json({ error: "Server error creating article" });
  }
});

// Update article (protected route)
router.put("/:id", auth, async (req, res) => {
  try {
    const article = await Article.findById(req.params.id);

    if (!article) {
      return res.status(404).json({ error: "Article not found" });
    }

    // Check if user owns the article or is admin
    if (
      article.author.toString() !== req.user.userId &&
      req.user.type !== "admin"
    ) {
      return res.status(403).json({
        error: "Access denied. You can only edit your own articles.",
      });
    }

    const updates = req.body;
    Object.assign(article, updates);

    await article.save();

    const populatedArticle = await Article.findById(article._id).populate(
      "author",
      "firstName lastName username"
    );

    res.json(populatedArticle);
  } catch (error) {
    console.error("Update article error:", error);
    res.status(500).json({ error: "Server error updating article" });
  }
});

// Delete article (protected route)
router.delete("/:id", auth, async (req, res) => {
  try {
    const article = await Article.findById(req.params.id);

    if (!article) {
      return res.status(404).json({ error: "Article not found" });
    }

    // Check if user owns the article or is admin
    if (
      article.author.toString() !== req.user.userId &&
      req.user.type !== "admin"
    ) {
      return res.status(403).json({
        error: "Access denied. You can only delete your own articles.",
      });
    }

    await Article.findByIdAndDelete(req.params.id);
    res.json({ message: "Article deleted successfully" });
  } catch (error) {
    console.error("Delete article error:", error);
    res.status(500).json({ error: "Server error deleting article" });
  }
});

// Toggle like on article (protected route)
router.post("/:id/like", auth, async (req, res) => {
  try {
    const article = await Article.findById(req.params.id);

    if (!article) {
      return res.status(404).json({ error: "Article not found" });
    }

    // For simplicity, just increment likes
    // In a real app, you'd track which users liked which articles
    article.likes += 1;
    await article.save();

    res.json({ likes: article.likes, message: "Article liked" });
  } catch (error) {
    console.error("Like article error:", error);
    res.status(500).json({ error: "Server error liking article" });
  }
});

module.exports = router;
