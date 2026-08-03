// server/models/jobModel.js
const pool = require('../config/database');

class Job {
static async create({
  title,
  company,
  workplaceType,
  location,
  employmentType,
  experienceLevel = 'Not Applicable',
  jobFunction = null,
  industries = [],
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
      experience_level, job_function, industries, description, skills,
      openings, salary_min, salary_max, application_deadline,
      external_apply_url, status, posted_by, posted_by_role
    )
    VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, 'open', $16, $17)
    RETURNING *
  `;

  const values = [
    title,
    company,
    workplaceType,
    location,
    employmentType,
    experienceLevel,
    jobFunction,
    industries,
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


// server/models/jobModel.js

static async findAll({ limit = 50, postedBy = null, filters = {} } = {}) {
  let query = `
    SELECT *
    FROM jobs
    WHERE status = 'open'
  `;
  const values = [];
  let paramCounter = 1;
  
  // Add postedBy filter
  if (postedBy) {
    query += ` AND posted_by = $${paramCounter}`;
    values.push(postedBy);
    paramCounter++;
  }

   // NEW: Add search filter (searches in title and company)
  if (filters.search && filters.search.trim().length > 0) {
    const searchTerm = `%${filters.search.trim()}%`;
    query += ` AND (title ILIKE $${paramCounter} OR company ILIKE $${paramCounter})`;
    values.push(searchTerm);
    paramCounter++;
  }
  
  // Add employment type filter
  if (filters.employmentType) {
    query += ` AND employment_type = $${paramCounter}`;
    values.push(filters.employmentType);
    paramCounter++;
  }
  
  // Add experience level filter
  if (filters.experienceLevel) {
    query += ` AND experience_level = $${paramCounter}`;
    values.push(filters.experienceLevel);
    paramCounter++;
  }
  
  // NEW: Add location filter (partial match for flexibility)
  if (filters.location) {
    query += ` AND location ILIKE $${paramCounter}`;
    values.push(`%${filters.location}%`);
    paramCounter++;
  }
  
  // NEW: Add workplace type filter (Remote/Hybrid/On-site)
  if (filters.workplaceType) {
    query += ` AND workplace_type = $${paramCounter}`;
    values.push(filters.workplaceType);
    paramCounter++;
  }
  
  // ✅ FIX: Add salary range filter - UNCOMMENT this section
  if (filters.salaryRange && filters.salaryRange !== 'Any salary') {
    console.log('💰 Processing salary filter:', filters.salaryRange);
    
    // Remove "$" and "," symbols for parsing
    const cleanSalary = filters.salaryRange.replace(/\$/g, '').replace(/,/g, '');
    console.log('💰 Cleaned salary string:', cleanSalary);
    
    // Check for format: "0 - 50000" or "50000 - 100000"
    const rangeMatch = cleanSalary.match(/([\d]+)\s*-\s*([\d]+)/);
    if (rangeMatch) {
      const minSalary = parseInt(rangeMatch[1]);
      const maxSalary = parseInt(rangeMatch[2]);
      console.log(`💰 Range filter: Min: ${minSalary}, Max: ${maxSalary}`);
      
      // Find jobs where salary range overlaps with the requested range
      // For example: job with salary 60k-80k should match filter 50k-100k
      query += ` AND (salary_max >= $${paramCounter} AND salary_min <= $${paramCounter + 1})`;
      values.push(minSalary, maxSalary);
      paramCounter += 2;
    }
    
    // Check for format: "150000+" (starts with number and ends with +)
    const plusMatch = cleanSalary.match(/([\d]+)\s*\+/);
    if (plusMatch) {
      const minSalary = parseInt(plusMatch[1]);
      console.log(`💰 Plus filter: Min: ${minSalary}`);
      
      // Find jobs where salary_min is greater than or equal to the threshold
      query += ` AND salary_min >= $${paramCounter}`;
      values.push(minSalary);
      paramCounter++;
    }
    
    // Check if it's just a number (e.g., "50000")
    if (!rangeMatch && !plusMatch) {
      const numMatch = cleanSalary.match(/([\d]+)/);
      if (numMatch) {
        const minSalary = parseInt(numMatch[1]);
        console.log(`💰 Single number filter: ${minSalary}`);
        
        query += ` AND salary_max >= $${paramCounter}`;
        values.push(minSalary);
        paramCounter++;
      }
    }
  }
  query += ` ORDER BY created_at DESC LIMIT $${paramCounter}`;
  values.push(limit);
  
  console.log('📝 SQL Query:', query);
  console.log('📝 Values:', values);
  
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