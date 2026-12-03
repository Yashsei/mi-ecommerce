const express = require("express");
const asyncHandler = require("express-async-handler");
const bcrypt = require("bcryptjs");
const router = express.Router();
const User = require("../model/user");
const crypto = require("crypto");
const fetch = require('node-fetch');

// Get all users
router.get(
  "/",
  asyncHandler(async (req, res) => {
    try {
      const users = await User.find();
      res.json({
        success: true,
        message: "Users retrieved successfully.",
        data: users,
      });
    } catch (error) {
      res.status(500).json({ success: false, message: error.message });
    }
  })
);

// Login
router.post("/login", async (req, res) => {
  const { name, password } = req.body;

  try {
    // Check if the user exists
    const user = await User.findOne({ name });

    if (!user || !user.validPassword(password)) {
      return res
        .status(401)
        .json({ success: false, message: "Invalid name or password." });
    }

    // Authentication successful
    res
      .status(200)
      .json({ success: true, message: "Login successful.", data: user });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
// Login with Google (Supabase)
router.post(
  "/google",
  asyncHandler(async (req, res) => {
    const { accessToken } = req.body;
    if (!accessToken) {
      return res
        .status(400)
        .json({ success: false, message: "accessToken is required." });
    }

    try {
      // Pregunta a Supabase quién es el dueño de ese token
      const response = await fetch(
        `${process.env.SUPABASE_URL}/auth/v1/user`,
        {
          headers: {
            Authorization: `Bearer ${accessToken}`,
            apikey: process.env.SUPABASE_ANON_KEY,
          },
        }
      );

      if (!response.ok) {
        return res.status(401).json({
          success: false,
          message: "Invalid or expired Google session.",
        });
      }

      const supaUser = await response.json();
      const email = supaUser.email?.trim().toLowerCase();

      if (!email || !supaUser.email_confirmed_at) {
        return res
          .status(401)
          .json({ success: false, message: "Google email not verified." });
      }

      // Busca al usuario por correo o lo crea
      let user = await User.findOne({ name: email });
      if (!user) {
        user = await new User({
          name: email,
          password: crypto.randomBytes(32).toString("hex"),
        }).save();
      }

      const data = user.toObject();
      delete data.password;

      res
        .status(200)
        .json({ success: true, message: "Login successful.", data });
    } catch (error) {
      res.status(500).json({ success: false, message: error.message });
    }
  })
);

// Get a user by ID
router.get(
  "/:id",
  asyncHandler(async (req, res) => {
    try {
      const userID = req.params.id;
      const user = await User.findById(userID);
      if (!user) {
        return res
          .status(404)
          .json({ success: false, message: "User not found." });
      }
      res.json({
        success: true,
        message: "User retrieved successfully.",
        data: user,
      });
    } catch (error) {
      res.status(500).json({ success: false, message: error.message });
    }
  })
);

// Create a new user
router.post(
  "/register",
  asyncHandler(async (req, res) => {
    const { name, password } = req.body;
    if (!name || !password) {
      return res
        .status(400)
        .json({ success: false, message: "Name and password are required." });
    }

    try {
      // Check if the user already exists
      const existingUser = await User.findOne({ name });
      if (existingUser) {
        return res
          .status(400)
          .json({ success: false, message: "Account already exists." });
      }

      const user = new User({ name, password });
      const newUser = await user.save();
      res.json({
        success: true,
        message: "Account created successfully.",
        data: null,
      });
    } catch (error) {
      res.status(500).json({ success: false, message: error.message });
    }
  })
);

// Update a user
router.put(
  "/:id",
  asyncHandler(async (req, res) => {
    try {
      const userID = req.params.id;
      const { name, password } = req.body;
      if (!name || !password) {
        return res
          .status(400)
          .json({
            success: false,
            message: "Name and password are required.",
          });
      }

      const hashedPassword = bcrypt.hashSync(password, bcrypt.genSaltSync(8), null);

      const updatedUser = await User.findByIdAndUpdate(
        userID,
        { name, password: hashedPassword },
        { new: true }
      );

      if (!updatedUser) {
        return res
          .status(404)
          .json({ success: false, message: "User not found." });
      }

      res.json({
        success: true,
        message: "User updated successfully.",
        data: updatedUser,
      });
    } catch (error) {
      res.status(500).json({ success: false, message: error.message });
    }
  })
);

// Delete a user
router.delete(
  "/:id",
  asyncHandler(async (req, res) => {
    try {
      const userID = req.params.id;
      const deletedUser = await User.findByIdAndDelete(userID);
      if (!deletedUser) {
        return res
          .status(404)
          .json({ success: false, message: "User not found." });
      }
      res.json({ success: true, message: "User deleted successfully." });
    } catch (error) {
      res.status(500).json({ success: false, message: error.message });
    }
  })
);

module.exports = router;
