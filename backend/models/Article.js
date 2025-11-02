const mongoose = require("mongoose");

const articleSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: [true, "Title is required"],
      trim: true,
      maxlength: [200, "Title cannot exceed 200 characters"],
    },
    content: {
      type: String,
      required: [true, "Content is required"],
    },
    author: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },
    category: {
      type: String,
      required: [true, "Category is required"],
      enum: [
        "Technology",
        "Health",
        "Business",
        "Sports",
        "Entertainment",
        "Other",
      ],
    },
    tags: [
      {
        type: String,
        trim: true,
      },
    ],
    imageUrl: {
      type: String,
      default: null,
    },
    isPublished: {
      type: Boolean,
      default: false,
    },
    likes: {
      type: Number,
      default: 0,
    },
    views: {
      type: Number,
      default: 0,
    },
    // Additional fields that might be used in frontend
    status: {
      type: String,
      enum: ["active", "draft", "inactive"],
      default: function () {
        return this.isPublished ? "active" : "draft";
      },
    },
    publishedAt: {
      type: Date,
      default: null,
    },
    lastModified: {
      type: Date,
      default: Date.now,
    },
    featured: {
      type: Boolean,
      default: false,
    },
    readTime: {
      type: Number, // in minutes
      default: 0,
    },
    excerpt: {
      type: String,
      maxlength: [500, "Excerpt cannot exceed 500 characters"],
    },
  },
  {
    timestamps: true,
  }
);

// Add indexes for better performance
articleSchema.index({ author: 1, createdAt: -1 });
articleSchema.index({ category: 1, isPublished: 1 });
articleSchema.index({ title: "text", content: "text" });
articleSchema.index({ status: 1 });
articleSchema.index({ featured: 1, isPublished: 1 });

// Virtual for formatted status
articleSchema.virtual("formattedStatus").get(function () {
  return this.isPublished ? "active" : "draft";
});

// Pre-save middleware to update status based on isPublished
articleSchema.pre("save", function (next) {
  if (this.isModified("isPublished")) {
    this.status = this.isPublished ? "active" : "draft";
    if (this.isPublished && !this.publishedAt) {
      this.publishedAt = new Date();
    }
  }

  // Calculate read time based on content (roughly 200 words per minute)
  if (this.isModified("content")) {
    const wordCount = this.content.split(/\s+/).length;
    this.readTime = Math.ceil(wordCount / 200);
  }

  // Auto-generate excerpt if not provided
  if (this.isModified("content") && !this.excerpt) {
    this.excerpt =
      this.content.substring(0, 150) + (this.content.length > 150 ? "..." : "");
  }

  this.lastModified = new Date();
  next();
});

// Database methods
articleSchema.methods.incrementViews = function () {
  this.views += 1;
  return this.save();
};

articleSchema.methods.incrementLikes = function () {
  this.likes += 1;
  return this.save();
};

articleSchema.methods.decrementLikes = function () {
  if (this.likes > 0) {
    this.likes -= 1;
  }
  return this.save();
};

articleSchema.methods.togglePublished = function () {
  this.isPublished = !this.isPublished;
  this.status = this.isPublished ? "active" : "draft";
  if (this.isPublished && !this.publishedAt) {
    this.publishedAt = new Date();
  }
  return this.save();
};

// Ensure virtual fields are serialized
articleSchema.set("toJSON", {
  virtuals: true,
  transform: function (doc, ret) {
    // Make authorId available in JSON response by mapping it to author
    ret.authorId = ret.author;
    return ret;
  },
});

module.exports = mongoose.model("Article", articleSchema);
