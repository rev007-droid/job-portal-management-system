-- Create Database
CREATE DATABASE IF NOT EXISTS job_portal_db;
USE job_portal_db;

-- 1. Users Table (Job Seekers, Recruiters, and Admins)
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL, -- In production, passwords should be hashed
    email VARCHAR(100) NOT NULL UNIQUE,
    role VARCHAR(20) NOT NULL, -- 'seeker', 'recruiter', 'admin'
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    company_name VARCHAR(100), -- For recruiters
    designation VARCHAR(100), -- For recruiters
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Jobs Table (Job Postings by Recruiters)
CREATE TABLE IF NOT EXISTS jobs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    recruiter_id INT NOT NULL,
    title VARCHAR(100) NOT NULL,
    company VARCHAR(100) NOT NULL,
    location VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL, -- e.g., 'IT', 'Finance', 'Marketing', 'Healthcare'
    type VARCHAR(50) NOT NULL, -- e.g., 'Full-time', 'Part-time', 'Contract', 'Remote'
    salary VARCHAR(50),
    description TEXT NOT NULL,
    requirements TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (recruiter_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 3. Resumes Table (Resume attachments for Job Seekers)
CREATE TABLE IF NOT EXISTS resumes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    seeker_id INT NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(255) NOT NULL,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (seeker_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 4. Applications Table (Job Applications)
CREATE TABLE IF NOT EXISTS applications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    job_id INT NOT NULL,
    seeker_id INT NOT NULL,
    resume_id INT,
    status VARCHAR(20) DEFAULT 'Pending', -- 'Pending', 'Shortlisted', 'Rejected'
    cover_letter TEXT,
    applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (job_id) REFERENCES jobs(id) ON DELETE CASCADE,
    FOREIGN KEY (seeker_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (resume_id) REFERENCES resumes(id) ON DELETE SET NULL
);

-- ============================================================================
-- Seed Data for Testing
-- ============================================================================

-- 1. Insert Users
-- Passwords are plaintext for demonstration; in production, they would be hashed.
INSERT INTO users (username, password, email, role, full_name, phone, company_name, designation) VALUES
('admin', 'admin123', 'admin@jobportal.com', 'admin', 'System Administrator', '+1234567890', NULL, NULL),
('john_seeker', 'password123', 'john.doe@email.com', 'seeker', 'John Doe', '+1987654321', NULL, NULL),
('jane_seeker', 'password123', 'jane.smith@email.com', 'seeker', 'Jane Smith', '+1555666777', NULL, NULL),
('google_recruiter', 'recruiter123', 'hr@google.com', 'recruiter', 'Alice Johnson', '+1444333222', 'Google', 'Lead Technical Recruiter'),
('meta_recruiter', 'recruiter123', 'careers@meta.com', 'recruiter', 'Bob Miller', '+1888999000', 'Meta', 'Talent Acquisition Partner');

-- 2. Insert Jobs
INSERT INTO jobs (recruiter_id, title, company, location, category, type, salary, description, requirements) VALUES
(4, 'Senior Software Engineer (Java)', 'Google', 'Mountain View, CA', 'IT', 'Full-time', '$150,000 - $180,000', 'We are looking for a Senior Software Engineer with strong expertise in Java, microservices, and cloud architectures. You will lead a small team to build scalable core platform APIs.', '5+ years Java experience\nB.S. in Computer Science or equivalent\nExperience with Spring Boot and Kubernetes'),
(4, 'Frontend Engineer (React)', 'Google', 'Remote', 'IT', 'Remote', '$120,000 - $145,000', 'Join our design systems team to build responsive, accessible React components used across Google products. Focus on clean CSS, performance, and cross-browser support.', '3+ years React & modern CSS\nExperience with accessibility standards (WCAG)\nStrong JavaScript skills'),
(5, 'Data Analyst', 'Meta', 'New York, NY', 'Finance', 'Full-time', '$95,000 - $115,000', 'Help our product teams make data-driven decisions. You will analyze user engagement data, write complex SQL queries, and present visual dashboards to stakeholders.', 'Strong SQL & Python skills\nExperience with Tableau or PowerBI\nDegree in Statistics, Math, or Economics'),
(5, 'Product Manager', 'Meta', 'Menlo Park, CA', 'Marketing', 'Full-time', '$160,000 - $190,000', 'Lead the roadmap definition and execution for Meta Ads Manager. Work closely with design, engineering, and data science to build tools that help millions of small businesses grow.', '4+ years Product Management experience\nExperience in AdTech is a plus\nStrong product sense and communication skills');

-- 3. Insert Resumes
INSERT INTO resumes (seeker_id, file_name, file_path) VALUES
(2, 'john_doe_resume.pdf', 'uploads/resumes/john_doe_resume.pdf'),
(3, 'jane_smith_cv.docx', 'uploads/resumes/jane_smith_cv.docx');

-- 4. Insert Applications
INSERT INTO applications (job_id, seeker_id, resume_id, status, cover_letter) VALUES
(1, 2, 1, 'Shortlisted', 'I am a highly motivated Java Developer with 6 years of experience building web applications. I would love to join Google.'),
(3, 2, 1, 'Pending', 'Interested in data analytics role. I have extensive experience with Python and MySQL.'),
(2, 3, 2, 'Pending', 'Hi, I am a frontend developer specializing in responsive design. Here is my resume for the React role.');
