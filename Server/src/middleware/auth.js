// server/middleware/auth.js
const AuthService = require('../services/authService');

const authenticate = (req, res, next) => {
  try {
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({ error: 'Authorization token required' });
    }

    const token = authHeader.split(' ')[1];
    const decoded = AuthService.verifyToken(token);
    req.user = decoded;
    next();
  } catch (error) {
    return res.status(401).json({ error: error.message || 'Invalid or expired token' });
  }
};

// Restricts a route to specific roles. Must run after `authenticate`
// (needs req.user.role from the decoded JWT). Usage:
//   router.post('/', authenticate, authorizeRoles(['recruiter', 'admin']), handler)
const authorizeRoles = (allowedRoles) => (req, res, next) => {
  const role = (req.user?.role || '').toLowerCase();
  const allowed = allowedRoles.map((r) => r.toLowerCase());

  if (!role || !allowed.includes(role)) {
    return res.status(403).json({ error: 'You do not have permission to perform this action' });
  }
  next();
};

module.exports = { authenticate, authorizeRoles };