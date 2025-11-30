// Import Libraries
const express = require("express");
const router = express.Router();

// Import Controllers
const noteController = require("../controllers/noteController");
const messageController = require("../controllers/messageController");
const healthController = require("../controllers/healthController");
const authController = require("../controllers/authController");

// Import Middleware
const authenticateToken = require("../middleware/auth");

// Health Check Route
router.get("/health", healthController.healthCheck);

// Authentication Routes (Public)
router.post("/register", authController.register);
router.post("/login", authController.login);
router.get("/me", authenticateToken, authController.getCurrentUser);

// Feedback Route
router.post("/submitFeedback", messageController.submit_feedback);

// Note Routes (Protected - require authentication)
router.get("/allNotes", authenticateToken, noteController.get_all_notes);
router.post("/addNote", authenticateToken, noteController.add_note);
router.get("/noteDetails/:id", authenticateToken, noteController.get_one_note);
router.patch("/updateNote/:id", authenticateToken, noteController.update_note);
router.delete("/deleteNote/:id", authenticateToken, noteController.delete_note);

// Exports
module.exports = router;
