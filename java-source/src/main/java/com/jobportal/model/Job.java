package com.jobportal.model;

import java.io.Serializable;
import java.sql.Timestamp;

public class Job implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private int recruiterId;
    private String title;
    private String company;
    private String location;
    private String category;
    private String type;
    private String salary;
    private String description;
    private String requirements;
    private Timestamp createdAt;

    public Job() {}

    public Job(int id, int recruiterId, String title, String company, String location, String category, String type, String salary, String description, String requirements, Timestamp createdAt) {
        this.id = id;
        this.recruiterId = recruiterId;
        this.title = title;
        this.company = company;
        this.location = location;
        this.category = category;
        this.type = type;
        this.salary = salary;
        this.description = description;
        this.requirements = requirements;
        this.createdAt = createdAt;
    }

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getRecruiterId() { return recruiterId; }
    public void setRecruiterId(int recruiterId) { this.recruiterId = recruiterId; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getCompany() { return company; }
    public void setCompany(String company) { this.company = company; }

    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }

    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }

    public String getType() { return type; }
    public void setType(String type) { this.type = type; }

    public String getSalary() { return salary; }
    public void setSalary(String salary) { this.salary = salary; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getRequirements() { return requirements; }
    public void setRequirements(String requirements) { this.requirements = requirements; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
