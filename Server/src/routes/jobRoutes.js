// server/routes/jobRoutes.js
const express = require('express');
const Job = require('../models/jobModel');
const { authenticate, authorizeRoles } = require('../middleware/auth');

const router = express.Router();

const RECRUITING_ROLES = ['recruiter', 'hiring_manager', 'admin', 'management'];

const REQUIRED_FIELDS = [
  'title',
  'company',
  'workplaceType',
  'location',
  'employmentType',
  'description',
  'skills',
  'openings',
];

function validateJobPayload(body) {
  const missing = REQUIRED_FIELDS.filter((field) => {
    const value = body[field];
    if (Array.isArray(value)) return value.length === 0;
    return value === undefined || value === null || value === '';
  });

  if (missing.length) {
    return `Missing required field(s): ${missing.join(', ')}`;
  }
  if (!Array.isArray(body.skills) || body.skills.length === 0) {
    return 'At least one skill is required';
  }
  if (typeof body.openings !== 'number' || body.openings < 1) {
    return 'openings must be a number >= 1';
  }
  const validWorkplaceTypes = ['On-site', 'Remote', 'Hybrid'];
  if (!validWorkplaceTypes.includes(body.workplaceType)) {
    return `workplaceType must be one of: ${validWorkplaceTypes.join(', ')}`;
  }
  return null;
}

// Create a job posting (protected, role-gated)
router.post('/', authenticate, authorizeRoles(RECRUITING_ROLES), async (req, res) => {
  try {
    const validationError = validateJobPayload(req.body);
    if (validationError) {
      return res.status(400).json({ error: validationError });
    }

    const job = await Job.create({
      ...req.body,
      postedBy: req.user.id,
      postedByRole: req.user.role,
    });

    res.status(201).json({
      success: true,
      message: 'Job posted successfully',
      data: { job },
    });
  } catch (error) {
    console.error('Create job error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// List open jobs (public)
router.get('/', async (req, res) => {
  try {
    const jobs = await Job.findAll();
    res.json({ success: true, data: { jobs } });
  } catch (error) {
    console.error('List jobs error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get jobs posted by the current user (protected)
router.get('/myjobs', authenticate, async (req, res) => {
  try {
    const jobs = await Job.findByPoster(req.user.id);
    res.json({ 
      success: true, 
      data: { jobs } 
    });
  } catch (error) {
    console.error('Get my jobs error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get a single job (public)
router.get('/:id', async (req, res) => {
  try {
    const job = await Job.findById(req.params.id);
    if (!job) {
      return res.status(404).json({ error: 'Job not found' });
    }
    res.json({ success: true, data: { job } });
  } catch (error) {
    console.error('Get job error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;