require("dotenv").config();
const express = require("express");
const cors = require("cors");
require("./config/database"); // This will connect to MongoDB

const app = express();
const PORT = process.env.PORT || 3000;

// Comprehensive CORS configuration for development
const corsOptions = {
  origin: function (origin, callback) {
    // Allow requests with no origin (like mobile apps or curl requests)
    if (!origin) return callback(null, true);

    // Allow any localhost origin with any port
    if (
      origin.startsWith("http://localhost:") ||
      origin.startsWith("http://127.0.0.1:")
    ) {
      return callback(null, true);
    }

    // Allow requests from any local network IP (192.168.x.x, 10.0.x.x, etc.)
    if (origin.match(/^http:\/\/(192\.168\.|10\.0\.|172\.16\.)/)) {
      return callback(null, true);
    }

    // Allow specific origins
    const allowedOrigins = [
      "http://localhost:3000",
      "http://10.0.2.2:3000",
      // Add your computer's IP here
      "http://192.168.1.105:3000", // Replace with your actual IP
    ];

    if (allowedOrigins.includes(origin)) {
      return callback(null, true);
    }

    console.log("Blocked by CORS:", origin);
    callback(new Error("Not allowed by CORS"));
  },
  credentials: true,
  methods: ["GET", "POST", "PUT", "DELETE", "OPTIONS"],
  allowedHeaders: [
    "Origin",
    "X-Requested-With",
    "Content-Type",
    "Accept",
    "Authorization",
  ],
  preflightContinue: false,
  optionsSuccessStatus: 200,
};

// Apply CORS middleware
app.use(cors(corsOptions));

// Additional middleware for preflight requests
app.use((req, res, next) => {
  const origin = req.headers.origin;

  // Set headers for all requests
  if (
    origin &&
    (origin.startsWith("http://localhost:") ||
      origin.startsWith("http://127.0.0.1:"))
  ) {
    res.header("Access-Control-Allow-Origin", origin);
  }
  res.header("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS");
  res.header(
    "Access-Control-Allow-Headers",
    "Origin, X-Requested-With, Content-Type, Accept, Authorization"
  );
  res.header("Access-Control-Allow-Credentials", "true");

  // Handle preflight
  if (req.method === "OPTIONS") {
    console.log(`Handling preflight request from ${origin} for ${req.url}`);
    return res.sendStatus(200);
  }

  next();
});

app.use(express.json({ limit: "50mb" }));
app.use(express.urlencoded({ extended: true }));

// Request logging middleware for debugging
app.use((req, res, next) => {
  console.log(
    `${new Date().toISOString()} - ${req.method} ${req.url} from ${
      req.headers.origin || "unknown origin"
    }`
  );
  next();
});

// Test route
app.get("/", (req, res) => {
  res.json({
    message: "Article Hub API Server is running!",
    status: "active",
    timestamp: new Date().toISOString(),
    cors: "enabled for all localhost origins",
  });
});

// Routes
app.use("/api/users", require("./routes/userRoutes"));
app.use("/api/articles", require("./routes/articleRoutes"));

// Error handling middleware
app.use((err, req, res, next) => {
  console.error("Error:", err.stack);
  res.status(500).json({ error: "Something went wrong!" });
});

// 404 handler
app.use((req, res) => {
  console.log("404 - Route not found:", req.url);
  res.status(404).json({ error: "Route not found" });
});

app.listen(PORT, "0.0.0.0", () => {
  console.log(`Server is running on port ${PORT}`);
  console.log(`Local: http://localhost:${PORT}`);
  console.log(`Network: http://0.0.0.0:${PORT}`);
  console.log(`Android Emulator: http://10.0.2.2:${PORT}`);
  console.log(`Environment: ${process.env.NODE_ENV || "development"}`);
  console.log("CORS enabled for all localhost origins with any port");
});
