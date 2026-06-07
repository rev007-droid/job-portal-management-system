package com.jobportal.dao;

import com.jobportal.model.User;
import com.jobportal.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class UserDao {

    // Register a new user
    public boolean registerUser(User user) {
        String query = "INSERT INTO users (username, password, email, role, full_name, phone, company_name, designation) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setString(1, user.getUsername());
            stmt.setString(2, user.getPassword()); // In production, hash the password
            stmt.setString(3, user.getEmail());
            stmt.setString(4, user.getRole());
            stmt.setString(5, user.getFullName());
            stmt.setString(6, user.getPhone());
            stmt.setString(7, user.getCompanyName());
            stmt.setString(8, user.getDesignation());
            
            int rowsInserted = stmt.executeUpdate();
            return rowsInserted > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Authenticate a user
    public User loginUser(String username, String password) {
        String query = "SELECT * FROM users WHERE username = ? AND password = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setString(1, username);
            stmt.setString(2, password);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return extractUserFromResultSet(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // Find User by ID
    public User getUserById(int userId) {
        String query = "SELECT * FROM users WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, userId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return extractUserFromResultSet(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // Get all users (for Admin)
    public List<User> getAllUsers() {
        List<User> users = new ArrayList<>();
        String query = "SELECT * FROM users ORDER BY created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(query)) {
            
            while (rs.next()) {
                users.add(extractUserFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return users;
    }

    // Delete user (for Admin)
    public boolean deleteUser(int userId) {
        String query = "DELETE FROM users WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, userId);
            int rowsDeleted = stmt.executeUpdate();
            return rowsDeleted > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Get admin portal KPI statistics
    public Map<String, Integer> getAdminStatistics() {
        Map<String, Integer> stats = new HashMap<>();
        
        try (Connection conn = DBConnection.getConnection()) {
            // Get seeker count
            try (PreparedStatement stmt = conn.prepareStatement("SELECT COUNT(*) FROM users WHERE role = 'seeker'")) {
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) stats.put("totalSeekers", rs.getInt(1));
            }
            // Get recruiter count
            try (PreparedStatement stmt = conn.prepareStatement("SELECT COUNT(*) FROM users WHERE role = 'recruiter'")) {
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) stats.put("totalRecruiters", rs.getInt(1));
            }
            // Get jobs count
            try (PreparedStatement stmt = conn.prepareStatement("SELECT COUNT(*) FROM jobs")) {
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) stats.put("totalJobs", rs.getInt(1));
            }
            // Get applications count
            try (PreparedStatement stmt = conn.prepareStatement("SELECT COUNT(*) FROM applications")) {
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) stats.put("totalApplications", rs.getInt(1));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return stats;
    }

    private User extractUserFromResultSet(ResultSet rs) throws SQLException {
        User user = new User();
        user.setId(rs.getInt("id"));
        user.setUsername(rs.getString("username"));
        user.setPassword(rs.getString("password"));
        user.setEmail(rs.getString("email"));
        user.setRole(rs.getString("role"));
        user.setFullName(rs.getString("full_name"));
        user.setPhone(rs.getString("phone"));
        user.setCompanyName(rs.getString("company_name"));
        user.setDesignation(rs.getString("designation"));
        user.setCreatedAt(rs.getTimestamp("created_at"));
        return user;
    }
}
