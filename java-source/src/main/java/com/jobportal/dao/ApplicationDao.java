package com.jobportal.dao;

import com.jobportal.model.Application;
import com.jobportal.model.Resume;
import com.jobportal.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ApplicationDao {

    // Upload/Register a new Resume
    public int uploadResume(Resume resume) {
        String query = "INSERT INTO resumes (seeker_id, file_name, file_path) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query, Statement.RETURN_GENERATED_KEYS)) {
            
            stmt.setInt(1, resume.getSeekerId());
            stmt.setString(2, resume.getFileName());
            stmt.setString(3, resume.getFilePath());
            
            int rowsInserted = stmt.executeUpdate();
            if (rowsInserted > 0) {
                try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        return generatedKeys.getInt(1);
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return -1;
    }

    // Get Seeker's Active Resume
    public Resume getResumeBySeekerId(int seekerId) {
        String query = "SELECT * FROM resumes WHERE seeker_id = ? ORDER BY uploaded_at DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, seekerId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Resume resume = new Resume();
                    resume.setId(rs.getInt("id"));
                    resume.setSeekerId(rs.getInt("seeker_id"));
                    resume.setFileName(rs.getString("file_name"));
                    resume.setFilePath(rs.getString("file_path"));
                    resume.setUploadedAt(rs.getTimestamp("uploaded_at"));
                    return resume;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // Submit a new application
    public boolean applyForJob(Application app) {
        String query = "INSERT INTO applications (job_id, seeker_id, resume_id, status, cover_letter) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, app.getJobId());
            stmt.setInt(2, app.getSeekerId());
            if (app.getResumeId() != null) {
                stmt.setInt(3, app.getResumeId());
            } else {
                stmt.setNull(3, Types.INTEGER);
            }
            stmt.setString(4, app.getStatus()); // Usually 'Pending'
            stmt.setString(5, app.getCoverLetter());
            
            int rowsInserted = stmt.executeUpdate();
            return rowsInserted > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Check if Seeker has already applied to a Job
    public boolean hasApplied(int seekerId, int jobId) {
        String query = "SELECT COUNT(*) FROM applications WHERE seeker_id = ? AND job_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, seekerId);
            stmt.setInt(2, jobId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // Update Application Status (Shortlisted/Rejected)
    public boolean updateApplicationStatus(int applicationId, String status) {
        String query = "UPDATE applications SET status = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setString(1, status);
            stmt.setInt(2, applicationId);
            
            int rowsUpdated = stmt.executeUpdate();
            return rowsUpdated > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Get Applications submitted by a specific Seeker
    public List<Application> getApplicationsBySeeker(int seekerId) {
        List<Application> apps = new ArrayList<>();
        String query = "SELECT a.*, j.title AS job_title, j.company AS company_name, r.file_name AS resume_name " +
                       "FROM applications a " +
                       "JOIN jobs j ON a.job_id = j.id " +
                       "LEFT JOIN resumes r ON a.resume_id = r.id " +
                       "WHERE a.seeker_id = ? " +
                       "ORDER BY a.applied_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, seekerId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Application app = extractApplicationFromResultSet(rs);
                    app.setJobTitle(rs.getString("job_title"));
                    app.setCompanyName(rs.getString("company_name"));
                    app.setResumeName(rs.getString("resume_name"));
                    apps.add(app);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return apps;
    }

    // Get Applications received for a specific Recruiter's jobs
    public List<Application> getApplicationsForRecruiter(int recruiterId) {
        List<Application> apps = new ArrayList<>();
        String query = "SELECT a.*, j.title AS job_title, j.company AS company_name, u.full_name AS seeker_name, r.file_name AS resume_name " +
                       "FROM applications a " +
                       "JOIN jobs j ON a.job_id = j.id " +
                       "JOIN users u ON a.seeker_id = u.id " +
                       "LEFT JOIN resumes r ON a.resume_id = r.id " +
                       "WHERE j.recruiter_id = ? " +
                       "ORDER BY a.applied_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, recruiterId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Application app = extractApplicationFromResultSet(rs);
                    app.setJobTitle(rs.getString("job_title"));
                    app.setCompanyName(rs.getString("company_name"));
                    app.setSeekerName(rs.getString("seeker_name"));
                    app.setResumeName(rs.getString("resume_name"));
                    apps.add(app);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return apps;
    }

    private Application extractApplicationFromResultSet(ResultSet rs) throws SQLException {
        Application app = new Application();
        app.setId(rs.getInt("id"));
        app.setJobId(rs.getInt("job_id"));
        app.setSeekerId(rs.getInt("seeker_id"));
        int resumeId = rs.getInt("resume_id");
        app.setResumeId(rs.wasNull() ? null : resumeId);
        app.setStatus(rs.getString("status"));
        app.setCoverLetter(rs.getString("cover_letter"));
        app.setAppliedAt(rs.getTimestamp("applied_at"));
        return app;
    }
}
