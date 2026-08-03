// server/routes/authRoutes.js
const express = require('express');
const AuthService = require('../services/authService');
const User = require('../models/userModel');
const { authenticate } = require('../middleware/auth');

const router = express.Router();

// Register - Updated to accept ALL fields
router.post('/register', async (req, res) => {
  try {
    const { 
      email, password, name, role = 'user',
      firstName, lastName, location, city,
      title, company, industry,
      nickname, pronouns, headline, githubUrl,
      companyTag, publicProfileUrl, profileImageUrl,
      connections, experience, education, skills,
      totalEducationCount, totalSkillCount, verified
    } = req.body;
    
    // Validate required fields
    if (!email || !password || !name) {
      return res.status(400).json({ 
        error: 'Email, password, and name are required' 
      });
    }

    const result = await AuthService.register({ 
      email, password, name, role,
      firstName, lastName, location, city,
      title, company, industry,
      nickname, pronouns, headline, githubUrl,
      companyTag, publicProfileUrl, profileImageUrl,
      connections, experience, education, skills,
      totalEducationCount, totalSkillCount, verified
    });
    
    res.status(201).json({
      success: true,
      message: 'User registered successfully',
      data: result
    });
  } catch (error) {
    if (error.message === 'Email already exists') {
      return res.status(409).json({ error: error.message });
    }
    console.error('Registration error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Login
router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    
    if (!email || !password) {
      return res.status(400).json({ 
        error: 'Email and password are required' 
      });
    }

    const result = await AuthService.login(email, password);
    
    res.json({
      success: true,
      message: 'Login successful',
      data: result
    });
  } catch (error) {
    if (error.message === 'Invalid email or password') {
      return res.status(401).json({ error: error.message });
    }
    console.error('Login error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get current user profile
router.get('/profile', authenticate, async (req, res) => {
  try {
    const user = await User.findById(req.user.id);
    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }
    res.json({
      success: true,
      data: { user }
    });
  } catch (error) {
    console.error('Profile error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Update complete profile
router.put('/profile/complete', authenticate, async (req, res) => {
  try {
    const {
      firstName, lastName, nickname, pronouns,
      headline, company, companyTag, location,
      city, title, industry, githubUrl,
      publicProfileUrl, profileImageUrl,
      experience, education, skills,
      totalEducationCount, totalSkillCount
    } = req.body;
    
    const updatedUser = await User.updateCompleteProfile(req.user.id, {
      firstName, lastName, nickname, pronouns,
      headline, company, companyTag, location,
      city, title, industry, githubUrl,
      publicProfileUrl, profileImageUrl,
      experience, education, skills,
      totalEducationCount, totalSkillCount
    });
    
    if (!updatedUser) {
      return res.status(404).json({ error: 'User not found' });
    }
    
    res.json({
      success: true,
      message: 'Profile updated successfully',
      data: { user: updatedUser }
    });
  } catch (error) {
    console.error('Profile update error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Update profile image
router.put('/profile/image', authenticate, async (req, res) => {
  try {
    const { imageUrl } = req.body;
    
    if (!imageUrl) {
      return res.status(400).json({ error: 'Image URL is required' });
    }
    
    const updatedUser = await User.updateProfileImage(req.user.id, imageUrl);
    
    if (!updatedUser) {
      return res.status(404).json({ error: 'User not found' });
    }
    
    res.json({
      success: true,
      message: 'Profile image updated successfully',
      data: { user: updatedUser }
    });
  } catch (error) {
    console.error('Profile image update error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Add experience
router.post('/profile/experience', authenticate, async (req, res) => {
  try {
    const experienceData = req.body;
    const updatedUser = await User.addExperience(req.user.id, experienceData);
    
    res.json({
      success: true,
      message: 'Experience added successfully',
      data: { user: updatedUser }
    });
  } catch (error) {
    console.error('Add experience error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Add education
router.post('/profile/education', authenticate, async (req, res) => {
  try {
    const educationData = req.body;
    const updatedUser = await User.addEducation(req.user.id, educationData);
    
    res.json({
      success: true,
      message: 'Education added successfully',
      data: { user: updatedUser }
    });
  } catch (error) {
    console.error('Add education error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Add skill
router.post('/profile/skill', authenticate, async (req, res) => {
  try {
    const skillData = req.body;
    const updatedUser = await User.addSkill(req.user.id, skillData);
    
    res.json({
      success: true,
      message: 'Skill added successfully',
      data: { user: updatedUser }
    });
  } catch (error) {
    console.error('Add skill error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;