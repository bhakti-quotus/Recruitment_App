// server/app.js
const express = require('express');
const cors = require('cors');
require('dotenv').config();

const authRoutes = require('./routes/authRoutes');
const jobRoutes = require('./routes/jobRoutes');

const app = express();

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// 📝 REQUEST LOGGER - Add this middleware
app.use((req, res, next) => {
    const start = Date.now();
    
    // Log when request starts
    console.log(`📥 ${req.method} ${req.url}`);
    
    // Capture response status
    const originalSend = res.send;
    res.send = function(data) {
        const duration = Date.now() - start;
        console.log(`📤 ${req.method} ${req.url} → ${res.statusCode} (${duration}ms)`);
        originalSend.call(this, data);
    };
    
    next();
});

// Routes
app.use('/api/auth', authRoutes);
app.use('/api/jobs', jobRoutes);

// Error handling middleware
app.use((err, req, res, next) => {
    console.error('❌ Error:', err.stack);
    res.status(500).json({ 
        error: 'Something went wrong!',
        message: process.env.NODE_ENV === 'development' ? err.message : undefined
    });
});

module.exports = app;