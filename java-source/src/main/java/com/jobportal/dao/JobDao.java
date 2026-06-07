package com.jobportal.dao;

import com.jobportal.model.Job;
import com.jobportal.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class JobDao {

    // Post a new job listing
    public boolean postJob(Job job) {
        String query = "INSERT INTO jobs (recruiter_id, title, company, location, category, type, salary, description, requirements) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, job.getRecruiterId());
            stmt.setString(2, job.getTitle());
            stmt.setString(3, job.getCompany());
            stmt.setString(4, job.getLocation());
            stmt.setString(5, job.getCategory());
            stmt.setString(6, job.getType());
            stmt.setString(7, job.getSalary());
            stmt.setString(8, job.getDescription());
            stmt.setString(9, job.getRequirements());
            
            int rowsInserted = stmt.executeUpdate();
            return rowsInserted > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Update job listing
    public boolean updateJob(Job job) {
        String query = "UPDATE jobs SET title = ?, company = ?, location = ?, category = ?, type = ?, salary = ?, description = ?, requirements = ? WHERE id = ? AND recruiter_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setString(1, job.getTitle());
            stmt.setString(2, job.getCompany());
            stmt.setString(3, job.getLocation());
            stmt.setString(4, job.getCategory());
            stmt.setString(5, job.getType());
            stmt.setString(6, job.getSalary());
            stmt.setString(7, job.getDescription());
            stmt.setString(8, job.getRequirements());
            stmt.setInt(9, job.getId());
            stmt.setInt(10, job.getRecruiterId());
            
            int rowsUpdated = stmt.executeUpdate();
            return rowsUpdated > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Delete job listing
    public boolean deleteJob(int jobId) {
        String query = "DELETE FROM jobs WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, jobId);
            int rowsDeleted = stmt.executeUpdate();
            return rowsDeleted > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Get job by ID
    public Job getJobById(int jobId) {
        String query = "SELECT * FROM jobs WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, jobId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return extractJobFromResultSet(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // Get all jobs
    public List<Job> getAllJobs() {
        List<Job> jobs = new ArrayList<>();
        String query = "SELECT * FROM jobs ORDER BY created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(query)) {
            
            while (rs.next()) {
                jobs.add(extractJobFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return jobs;
    }

    // Get jobs by Recruiter ID
    public List<Job> getJobsByRecruiter(int recruiterId) {
        List<Job> jobs = new ArrayList<>();
        String query = "SELECT * FROM jobs WHERE recruiter_id = ? ORDER BY created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, recruiterId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    jobs.add(extractJobFromResultSet(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return jobs;
    }

    // Dynamic job search and filtering
    public List<Job> searchJobs(String keyword, String location, String category, String type) {
        List<Job> jobs = new ArrayList<>();
        
        StringBuilder queryBuilder = new StringBuilder("SELECT * FROM jobs WHERE 1=1");
        List<Object> params = new ArrayList<>();
        
        if (keyword != null && !keyword.trim().isEmpty()) {
            queryBuilder.append(" AND (title LIKE ? OR company LIKE ? OR description LIKE ?)");
            String match = "%" + keyword.trim() + "%";
            params.add(match);
            params.add(match);
            params.add(match);
        }
        
        if (location != null && !location.trim().isEmpty() && !location.equalsIgnoreCase("All")) {
            queryBuilder.append(" AND location = ?");
            params.add(location.trim());
        }
        
        if (category != null && !category.trim().isEmpty() && !category.equalsIgnoreCase("All")) {
            queryBuilder.append(" AND category = ?");
            params.add(category.trim());
        }
        
        if (type != null && !type.trim().isEmpty() && !type.equalsIgnoreCase("All")) {
            queryBuilder.append(" AND type = ?");
            params.add(type.trim());
        }
        
        queryBuilder.append(" ORDER BY created_at DESC");
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(queryBuilder.toString())) {
            
            for (int i = 0; i < params.size(); i++) {
                stmt.setObject(i + 1, params.get(i));
            }
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    jobs.add(extractJobFromResultSet(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return jobs;
    }

    private Job extractJobFromResultSet(ResultSet rs) throws SQLException {
        Job job = new Job();
        job.setId(rs.getInt("id"));
        job.setRecruiterId(rs.getInt("recruiter_id"));
        job.setTitle(rs.getString("title"));
        job.setCompany(rs.getString("company"));
        job.setLocation(rs.getString("location"));
        job.setCategory(rs.getString("category"));
        job.setType(rs.getString("type"));
        job.setSalary(rs.getString("salary"));
        job.setDescription(rs.getString("description"));
        job.setRequirements(rs.getString("requirements"));
        job.setCreatedAt(rs.getTimestamp("created_at"));
        return job;
    }
}
