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
    industry = null,
    nickname = null,
    pronouns = null,
    headline = null,
    githubUrl = null,
    companyTag = null,
    publicProfileUrl = null,
    profileImageUrl = null,
    connections = 0,
    experience = [],
    education = [],
    skills = [],
    totalEducationCount = 0,
    totalSkillCount = 0,
    verified = false
  }) {
    try {
      const saltRounds = 10;
      const passwordHash = await bcrypt.hash(password, saltRounds);
      
      const query = `
        INSERT INTO users (
          email, password_hash, name, role,
          first_name, last_name, nickname, pronouns,
          headline, title, company, company_tag,
          industry, location, city, github_url,
          public_profile_url, profile_image_url, connections,
          experience, education, skills,
          total_education_count, total_skill_count,
          verified
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17, $18, $19, $20, $21, $22, $23, $24, $25)
        RETURNING id, email, name, role, created_at, updated_at,
                  first_name, last_name, nickname, pronouns,
                  headline, title, company, company_tag,
                  industry, location, city, github_url,
                  public_profile_url, profile_image_url, connections,
                  experience, education, skills,
                  total_education_count, total_skill_count,
                  verified
      `;
      
      const values = [
        email, 
        passwordHash, 
        name, 
        role,
        firstName,
        lastName,
        nickname,
        pronouns,
        headline,
        title,
        company,
        companyTag,
        industry,
        location,
        city,
        githubUrl,
        publicProfileUrl,
        profileImageUrl,
        connections || 0,
        JSON.stringify(experience || []),
        JSON.stringify(education || []),
        JSON.stringify(skills || []),
        totalEducationCount || 0,
        totalSkillCount || 0,
        verified || false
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
    const query = `
      SELECT id, email, password_hash, name, role, created_at, updated_at,
             first_name, last_name, nickname, pronouns,
             headline, title, company, company_tag,
             industry, location, city, github_url,
             public_profile_url, profile_image_url, connections,
             experience, education, skills,
             total_education_count, total_skill_count,
             verified
      FROM users 
      WHERE email = $1
    `;
    const result = await pool.query(query, [email]);
    return result.rows[0];
  }

  static async findById(id) {
    const query = `
      SELECT id, email, name, role, created_at, updated_at,
             first_name, last_name, nickname, pronouns,
             headline, title, company, company_tag,
             industry, location, city, github_url,
             public_profile_url, profile_image_url, connections,
             experience, education, skills,
             total_education_count, total_skill_count,
             verified
      FROM users
      WHERE id = $1
    `;
    const result = await pool.query(query, [id]);
    return result.rows[0];
  }

  static async verifyPassword(plainPassword, hashedPassword) {
    return await bcrypt.compare(plainPassword, hashedPassword);
  }

  // Update complete profile after signup
  static async updateCompleteProfile(id, profileData) {
    const {
      firstName, lastName, nickname, pronouns,
      headline, company, companyTag, location,
      city, title, industry, githubUrl,
      publicProfileUrl, profileImageUrl,
      experience, education, skills,
      totalEducationCount, totalSkillCount
    } = profileData;

    const query = `
      UPDATE users 
      SET 
        first_name = COALESCE($1, first_name),
        last_name = COALESCE($2, last_name),
        nickname = COALESCE($3, nickname),
        pronouns = COALESCE($4, pronouns),
        headline = COALESCE($5, headline),
        company = COALESCE($6, company),
        company_tag = COALESCE($7, company_tag),
        location = COALESCE($8, location),
        city = COALESCE($9, city),
        title = COALESCE($10, title),
        industry = COALESCE($11, industry),
        github_url = COALESCE($12, github_url),
        public_profile_url = COALESCE($13, public_profile_url),
        profile_image_url = COALESCE($14, profile_image_url),
        experience = COALESCE($15, experience),
        education = COALESCE($16, education),
        skills = COALESCE($17, skills),
        total_education_count = COALESCE($18, total_education_count),
        total_skill_count = COALESCE($19, total_skill_count),
        updated_at = CURRENT_TIMESTAMP
      WHERE id = $20
      RETURNING id, email, name, role, created_at, updated_at,
                first_name, last_name, nickname, pronouns,
                headline, title, company, company_tag,
                industry, location, city, github_url,
                public_profile_url, profile_image_url, connections,
                experience, education, skills,
                total_education_count, total_skill_count,
                verified
    `;
    
    const values = [
      firstName, lastName, nickname, pronouns,
      headline, company, companyTag, location,
      city, title, industry, githubUrl,
      publicProfileUrl, profileImageUrl,
      experience ? JSON.stringify(experience) : null,
      education ? JSON.stringify(education) : null,
      skills ? JSON.stringify(skills) : null,
      totalEducationCount, totalSkillCount,
      id
    ];
    
    const result = await pool.query(query, values);
    return result.rows[0];
  }

  // Update profile image
  static async updateProfileImage(id, imageUrl) {
    const query = `
      UPDATE users 
      SET profile_image_url = $1, updated_at = CURRENT_TIMESTAMP
      WHERE id = $2
      RETURNING id, email, name, role, created_at, updated_at,
                first_name, last_name, nickname, pronouns,
                headline, title, company, company_tag,
                industry, location, city, github_url,
                public_profile_url, profile_image_url, connections,
                experience, education, skills,
                total_education_count, total_skill_count,
                verified
    `;
    const result = await pool.query(query, [imageUrl, id]);
    return result.rows[0];
  }

  // Add experience
  static async addExperience(id, experienceData) {
    const query = `
      UPDATE users 
      SET experience = experience || $1::jsonb,
          total_skill_count = total_skill_count + 1,
          updated_at = CURRENT_TIMESTAMP
      WHERE id = $2
      RETURNING *
    `;
    const result = await pool.query(query, [JSON.stringify(experienceData), id]);
    return result.rows[0];
  }

  // Add education
  static async addEducation(id, educationData) {
    const query = `
      UPDATE users 
      SET education = education || $1::jsonb,
          total_education_count = total_education_count + 1,
          updated_at = CURRENT_TIMESTAMP
      WHERE id = $2
      RETURNING *
    `;
    const result = await pool.query(query, [JSON.stringify(educationData), id]);
    return result.rows[0];
  }

  // Add skill
  static async addSkill(id, skillData) {
    const query = `
      UPDATE users 
      SET skills = skills || $1::jsonb,
          total_skill_count = total_skill_count + 1,
          updated_at = CURRENT_TIMESTAMP
      WHERE id = $2
      RETURNING *
    `;
    const result = await pool.query(query, [JSON.stringify(skillData), id]);
    return result.rows[0];
  }
}

module.exports = User;