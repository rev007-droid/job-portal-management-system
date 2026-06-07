package com.jobportal.model;

import java.io.Serializable;
import java.sql.Timestamp;

public class Resume implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private int seekerId;
    private String fileName;
    private String filePath;
    private Timestamp uploadedAt;

    public Resume() {}

    public Resume(int id, int seekerId, String fileName, String filePath, Timestamp uploadedAt) {
        this.id = id;
        this.seekerId = seekerId;
        this.fileName = fileName;
        this.filePath = filePath;
        this.uploadedAt = uploadedAt;
    }

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getSeekerId() { return seekerId; }
    public void setSeekerId(int seekerId) { this.seekerId = seekerId; }

    public String getFileName() { return fileName; }
    public void setFileName(String fileName) { this.fileName = fileName; }

    public String getFilePath() { return filePath; }
    public void setFilePath(String filePath) { this.filePath = filePath; }

    public Timestamp getUploadedAt() { return uploadedAt; }
    public void setUploadedAt(Timestamp uploadedAt) { this.uploadedAt = uploadedAt; }
}
