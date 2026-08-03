// server/models/applicationModel.js
const pool = require('../config/database');

class Application {
  static async create({
    jobId,
    userId,
    name,
    email,
    phone,
    location,
    resumeUrl,
    coverLetter,
    screeningAnswers = [],
    status = 'pending'
  }) {
    const query = `
      INSERT INTO applications (
        job_id, user_id, name, email, phone, location,
        resume_url, cover_letter, screening_answers, status
      )
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
      RETURNING *
    `;

    const values = [
      jobId,
      userId,
      name,
      email,
      phone,
      location,
      resumeUrl,
      coverLetter,
      JSON.stringify(screeningAnswers),
      status
    ];

    const result = await pool.query(query, values);
    return result.rows[0];
  }

  static async findByUser(userId) {
    const query = `
      SELECT a.*, j.title as job_title, j.company as job_company
      FROM applications a
      LEFT JOIN jobs j ON a.job_id = j.id
      WHERE a.user_id = $1
      ORDER BY a.created_at DESC
    `;
    const result = await pool.query(query, [userId]);
    return result.rows;
  }

  static async findByJob(jobId) {
    const query = `
      SELECT a.*, u.name as applicant_name, u.email as applicant_email
      FROM applications a
      LEFT JOIN users u ON a.user_id = u.id
      WHERE a.job_id = $1
      ORDER BY a.created_at DESC
    `;
    const result = await pool.query(query, [jobId]);
    return result.rows;
  }

  static async findById(id) {
    const query = 'SELECT * FROM applications WHERE id = $1';
    const result = await pool.query(query, [id]);
    return result.rows[0];
  }

  static async updateStatus(id, status) {
    const query = `
      UPDATE applications 
      SET status = $1, updated_at = CURRENT_TIMESTAMP
      WHERE id = $2
      RETURNING *
    `;
    const result = await pool.query(query, [status, id]);
    return result.rows[0];
  }

  static async checkExistingApplication(jobId, userId) {
    const query = `
      SELECT id FROM applications 
      WHERE job_id = $1 AND user_id = $2
    `;
    const result = await pool.query(query, [jobId, userId]);
    return result.rows[0];
  }
}

module.exports = Application;