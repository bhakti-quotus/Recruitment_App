// server/models/jobModel.js
const pool = require('../config/database');

class Job {
  static async create({
    title,
    company,
    workplaceType,
    location,
    employmentType,
    description,
    skills = [],
    openings = 1,
    salaryMin = null,
    salaryMax = null,
    applicationDeadline = null,
    externalApplyUrl = null,
    postedBy,
    postedByRole,
  }) {
    const query = `
      INSERT INTO jobs (
        title, company, workplace_type, location, employment_type,
        description, skills, openings, salary_min, salary_max,
        application_deadline, external_apply_url, status,
        posted_by, posted_by_role
      )
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, 'open', $13, $14)
      RETURNING *
    `;

    const values = [
      title,
      company,
      workplaceType,
      location,
      employmentType,
      description,
      skills,
      openings,
      salaryMin,
      salaryMax,
      applicationDeadline,
      externalApplyUrl,
      postedBy,
      postedByRole,
    ];

    const result = await pool.query(query, values);
    return result.rows[0];
  }

  static async findAll({ limit = 50, postedBy = null } = {}) {
    let query = `
      SELECT *
      FROM jobs
      WHERE status = 'open'
    `;
    const values = [];
    
    if (postedBy) {
      query += ` AND posted_by = $${values.length + 1}`;
      values.push(postedBy);
    }
    
    query += ` ORDER BY created_at DESC LIMIT $${values.length + 1}`;
    values.push(limit);
    
    const result = await pool.query(query, values);
    return result.rows;
  }

  static async findById(id) {
    const query = 'SELECT * FROM jobs WHERE id = $1';
    const result = await pool.query(query, [id]);
    return result.rows[0];
  }

  static async findByPoster(userId) {
    const query = `
      SELECT *
      FROM jobs
      WHERE posted_by = $1
      ORDER BY created_at DESC
    `;
    const result = await pool.query(query, [userId]);
    return result.rows;
  }
}

module.exports = Job;