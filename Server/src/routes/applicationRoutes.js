// server/routes/applicationRoutes.js
const express = require('express');
const Application = require('../models/applicationModel');
const { authenticate } = require('../middleware/auth');
const multer = require('multer');
const path = require('path');
const fs = require('fs');

const router = express.Router();

// Configure multer for resume uploads
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    const uploadDir = path.join(__dirname, '../uploads/resumes');
    if (!fs.existsSync(uploadDir)) {
      fs.mkdirSync(uploadDir, { recursive: true });
    }
    cb(null, uploadDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    const ext = path.extname(file.originalname);
    cb(null, `resume-${req.user.id}-${uniqueSuffix}${ext}`);
  }
});

const fileFilter = (req, file, cb) => {
  const allowedTypes = ['application/pdf', 'application/msword', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'];
  if (allowedTypes.includes(file.mimetype)) {
    cb(null, true);
  } else {
    cb(new Error('Only PDF, DOC, and DOCX files are allowed'), false);
  }
};

const upload = multer({
  storage: storage,
  limits: { fileSize: 5 * 1024 * 1024 }, // 5MB limit
  fileFilter: fileFilter
});

// Submit application
router.post('/apply', authenticate, upload.single('resume'), async (req, res) => {
  try {
    const { jobId, name, email, phone, location, coverLetter, screeningAnswers } = req.body;
    
    console.log('📝 Application submission data:', req.body);
    
    // Validate required fields
    if (!jobId || !name || !email || !phone || !location || !coverLetter) {
      return res.status(400).json({ 
        error: 'Missing required fields: jobId, name, email, phone, location, coverLetter' 
      });
    }

    // Check if user already applied
    const existing = await Application.checkExistingApplication(jobId, req.user.id);
    if (existing) {
      return res.status(409).json({ 
        error: 'You have already applied for this position' 
      });
    }

    // Get resume URL (if uploaded)
    let resumeUrl = null;
    if (req.file) {
      resumeUrl = `/uploads/resumes/${req.file.filename}`;
    }

    // Parse screening answers
    let parsedAnswers = [];
    try {
      parsedAnswers = screeningAnswers ? JSON.parse(screeningAnswers) : [];
    } catch (e) {
      parsedAnswers = [];
    }

    // Create application
    const application = await Application.create({
      jobId: parseInt(jobId),
      userId: req.user.id,
      name,
      email,
      phone,
      location,
      resumeUrl,
      coverLetter,
      screeningAnswers: parsedAnswers
    });

    res.status(201).json({
      success: true,
      message: 'Application submitted successfully',
      data: { application }
    });
  } catch (error) {
    console.error('Application submission error:', error);
    if (error.code === '23503') {
      return res.status(400).json({ error: 'Invalid job ID' });
    }
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get user's applications
router.get('/my-applications', authenticate, async (req, res) => {
  try {
    const applications = await Application.findByUser(req.user.id);
    res.json({
      success: true,
      data: { applications }
    });
  } catch (error) {
    console.error('Get applications error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get applications for a specific job (recruiter only)
router.get('/job/:jobId', authenticate, async (req, res) => {
  try {
    // TODO: Check if user is authorized to view applications for this job
    const applications = await Application.findByJob(req.params.jobId);
    res.json({
      success: true,
      data: { applications }
    });
  } catch (error) {
    console.error('Get job applications error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Update application status (recruiter only)
router.patch('/:id/status', authenticate, async (req, res) => {
  try {
    // Log the request body for debugging
    console.log('📝 Update status request body:', req.body);
    console.log('📝 Request headers:', req.headers);
    
    const { status } = req.body;
    
    // Check if status is provided
    if (!status) {
      return res.status(400).json({ 
        error: 'Status is required. Valid statuses: pending, reviewed, shortlisted, rejected, hired' 
      });
    }
    
    const validStatuses = ['pending', 'reviewed', 'shortlisted', 'rejected', 'hired'];
    
    if (!validStatuses.includes(status)) {
      return res.status(400).json({ 
        error: `Status must be one of: ${validStatuses.join(', ')}` 
      });
    }

    const application = await Application.updateStatus(req.params.id, status);
    if (!application) {
      return res.status(404).json({ error: 'Application not found' });
    }

    res.json({
      success: true,
      message: 'Application status updated',
      data: { application }
    });
  } catch (error) {
    console.error('Update application status error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;