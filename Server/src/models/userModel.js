// server/models/userModel.js
const pool = require('../config/database');
const bcrypt = require('bcrypt');

class User {
  static async create({ 
    email, 
    password, 
    name, 
    role = 'user',
    firstName = null,
    lastName = null,
    location = null,
    city = null,
    title = null,
    company = null,
    industry = null
  }) {
    try {
      const saltRounds = 10;
      const passwordHash = await bcrypt.hash(password, saltRounds);
      
      const query = `
        INSERT INTO users (
          email, password_hash, name, role,
          first_name, last_name, location, city,
          title, company, industry
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)
        RETURNING id, email, name, role, created_at, first_name, last_name, location, city, title, company, industry
      `;
      
      const values = [
        email, 
        passwordHash, 
        name, 
        role,
        firstName,
        lastName,
        location,
        city,
        title,
        company,
        industry
      ];
      
      const result = await pool.query(query, values);
      return result.rows[0];
    } catch (error) {
      if (error.code === '23505') {
        throw new Error('Email already exists');
      }
      throw error;
    }
  }

  static async findByEmail(email) {
    const query = 'SELECT * FROM users WHERE email = $1';
    const result = await pool.query(query, [email]);
    return result.rows[0];
  }

  static async findById(id) {
    const query = `
      SELECT id, email, name, role, created_at, updated_at,
             first_name, last_name, location, city, title, company, industry
      FROM users
      WHERE id = $1
    `;
    const result = await pool.query(query, [id]);
    return result.rows[0];
  }

  static async verifyPassword(plainPassword, hashedPassword) {
    return await bcrypt.compare(plainPassword, hashedPassword);
  }

  // Optional: Update user profile after registration
  static async updateProfile(id, { firstName, lastName, location, city, title, company, industry }) {
    const query = `
      UPDATE users 
      SET 
        first_name = COALESCE($1, first_name),
        last_name = COALESCE($2, last_name),
        location = COALESCE($3, location),
        city = COALESCE($4, city),
        title = COALESCE($5, title),
        company = COALESCE($6, company),
        industry = COALESCE($7, industry),
        updated_at = CURRENT_TIMESTAMP
      WHERE id = $8
      RETURNING id, email, name, role, created_at, updated_at,
                first_name, last_name, location, city, title, company, industry
    `;
    
    const values = [firstName, lastName, location, city, title, company, industry, id];
    const result = await pool.query(query, values);
    return result.rows[0];
  }
}

module.exports = User;