const express = require("express");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const User = require("../models/User");
const router = express.Router();

// Test route to verify routes are working
router.get("/test", (req, res) => {
  res.json({ message: "User routes are working!" });
});

// Middleware to verify JWT token
const auth = (req, res, next) => {
  const token = req.header("Authorization")?.replace("Bearer ", "");

  if (!token) {
    return res
      .status(401)
      .json({ error: "Access denied. No valid token provided." });
  }

  try {
    const decoded = jwt.verify(
      token,
      process.env.JWT_SECRET || "fallback_secret_key_for_development"
    );
    req.user = decoded;
    next();
  } catch (error) {
    res.status(401).json({ error: "Invalid token." });
  }
};

// Register User
router.post("/register", async (req, res) => {
  console.log("Registration request received:", req.body);

  try {
    const {
      firstName,
      lastName,
      email,
      username,
      password,
      age,
      gender,
      contactNumber,
      address,
    } = req.body;

    // Validation
    if (!firstName || !lastName || !email || !username || !password) {
      console.log("Validation failed: Missing required fields");
      return res.status(400).json({
        error:
          "Please provide all required fields: firstName, lastName, email, username, password",
      });
    }

    if (password.length < 6) {
      console.log("Validation failed: Password too short");
      return res.status(400).json({
        error: "Password must be at least 6 characters long",
      });
    }

    // Check if user already exists
    const existingUser = await User.findOne({
      $or: [{ email }, { username }],
    });

    if (existingUser) {
      console.log("User already exists:", existingUser.email);
      return res.status(400).json({
        error: "User with this email or username already exists",
      });
    }

    // Create new user
    const user = new User({
      firstName,
      lastName,
      email,
      username,
      password,
      age: age || "18",
      gender: gender || "Other",
      contactNumber: contactNumber || "",
      address: address || "",
    });

    await user.save();
    console.log("User created successfully:", user.email);

    // Generate JWT token
    const token = jwt.sign(
      {
        userId: user._id,
        email: user.email,
        type: user.type,
      },
      process.env.JWT_SECRET || "fallback_secret_key_for_development",
      { expiresIn: "24h" }
    );

    // Return user data (excluding password)
    const userResponse = user.toJSON();
    delete userResponse.password;

    res.status(201).json({
      message: "User registered successfully",
      token,
      user: userResponse,
      userID: user._id,
      type: user.type,
    });
  } catch (error) {
    console.error("Registration error:", error);
    res.status(500).json({
      error: "Server error during registration. Please try again.",
    });
  }
});

// Login User
router.post("/login", async (req, res) => {
  console.log("Login request received:", { email: req.body.email });

  try {
    const { email, password } = req.body;

    // Validation
    if (!email || !password) {
      console.log("Login validation failed: Missing email or password");
      return res.status(400).json({
        error: "Please provide both email and password",
      });
    }

    // Find user by email
    const user = await User.findOne({ email });
    if (!user) {
      console.log("Login failed: User not found");
      return res.status(401).json({
        error: "Invalid email or password",
      });
    }

    // Check if user is active
    if (!user.isActive) {
      console.log("Login failed: User inactive");
      return res.status(401).json({
        error: "Account is deactivated. Please contact support.",
      });
    }

    // Check password
    const isValidPassword = await user.comparePassword(password);
    if (!isValidPassword) {
      console.log("Login failed: Invalid password");
      return res.status(401).json({
        error: "Invalid email or password",
      });
    }

    console.log("Login successful for:", user.email);

    // Generate JWT token
    const token = jwt.sign(
      {
        userId: user._id,
        email: user.email,
        type: user.type,
      },
      process.env.JWT_SECRET || "fallback_secret_key_for_development",
      { expiresIn: "24h" }
    );

    // Return user data (excluding password)
    const userResponse = user.toJSON();
    delete userResponse.password;

    res.json({
      message: "Login successful",
      token,
      user: userResponse,
      userID: user._id,
      type: user.type,
    });
  } catch (error) {
    console.error("Login error:", error);
    res.status(500).json({
      error: "Server error during login. Please try again.",
    });
  }
});

// Get User Profile (Protected Route)
router.get("/profile", auth, async (req, res) => {
  try {
    const user = await User.findById(req.user.userId).select("-password");

    if (!user) {
      return res.status(404).json({ error: "User not found" });
    }

    res.json(user);
  } catch (error) {
    console.error("Profile fetch error:", error);
    res.status(500).json({ error: "Server error fetching profile" });
  }
});

// Update User Profile (Protected Route)
router.put("/profile", auth, async (req, res) => {
  try {
    const updates = req.body;
    delete updates.password; // Don't allow password updates here
    delete updates.email; // Don't allow email updates here

    const user = await User.findByIdAndUpdate(
      req.user.userId,
      { ...updates, lastModified: new Date() },
      { new: true, runValidators: true }
    ).select("-password");

    if (!user) {
      return res.status(404).json({ error: "User not found" });
    }

    res.json(user);
  } catch (error) {
    console.error("Profile update error:", error);
    res.status(500).json({ error: "Server error updating profile" });
  }
});

// Change Password (Protected Route)
router.put("/change-password", auth, async (req, res) => {
  try {
    const { currentPassword, newPassword } = req.body;

    if (!currentPassword || !newPassword) {
      return res.status(400).json({
        error: "Please provide both current and new password",
      });
    }

    if (newPassword.length < 6) {
      return res.status(400).json({
        error: "New password must be at least 6 characters long",
      });
    }

    const user = await User.findById(req.user.userId);
    if (!user) {
      return res.status(404).json({ error: "User not found" });
    }

    // Verify current password
    const isValidPassword = await user.comparePassword(currentPassword);
    if (!isValidPassword) {
      return res.status(400).json({ error: "Current password is incorrect" });
    }

    // Update password
    user.password = newPassword;
    await user.save();

    res.json({ message: "Password updated successfully" });
  } catch (error) {
    console.error("Password change error:", error);
    res.status(500).json({ error: "Server error changing password" });
  }
});

module.exports = router;
