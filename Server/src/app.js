// server/app.js
const express = require('express');
const cors = require('cors');
const path = require('path');
require('dotenv').config();

const authRoutes = require('./routes/authRoutes');
const jobRoutes = require('./routes/jobRoutes');
const applicationRoutes = require('./routes/applicationRoutes');

const app = express();

// ============================================================
// MIDDLEWARE - ORDER MATTERS!
// ============================================================

// 1. CORS - First
app.use(cors());

// 2. JSON Parser - BEFORE routes
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// 3. Static files for uploads
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// 4. Request Logger
app.use((req, res, next) => {
    const start = Date.now();
    
    console.log(`📥 ${req.method} ${req.url}`);
    console.log('📦 Headers:', req.headers);
    
    // Log body for non-GET requests
    if (req.method !== 'GET' && req.body) {
        console.log('📦 Body:', req.body);
    }
    
    const originalSend = res.send;
    res.send = function(data) {
        const duration = Date.now() - start;
        console.log(`📤 ${req.method} ${req.url} → ${res.statusCode} (${duration}ms)`);
        originalSend.call(this, data);
    };
    
    next();
});

// 5. Routes
app.use('/api/auth', authRoutes);
app.use('/api/jobs', jobRoutes);
app.use('/api/applications', applicationRoutes);

// 6. 404 Handler
app.use((req, res) => {
    res.status(404).json({ 
        error: 'Route not found',
        path: req.url 
    });
});

// 7. Error handling middleware
app.use((err, req, res, next) => {
    console.error('❌ Error:', err.stack);
    res.status(500).json({ 
        error: 'Something went wrong!',
        message: process.env.NODE_ENV === 'development' ? err.message : undefined
    });
});

module.exports = app;