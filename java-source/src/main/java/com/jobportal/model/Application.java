package com.jobportal.model;

import java.io.Serializable;
import java.sql.Timestamp;

public class Application implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private int jobId;
    private int seekerId;
    private Integer resumeId;
    private String status; // Pending, Shortlisted, Rejected
    private String coverLetter;
    private Timestamp appliedAt;

    // Helper fields for easier JSP display (joining table details)
    private String jobTitle;
    private String companyName;
    private String seekerName;
    private String resumeName;

    public Application() {}

    public Application(int id, int jobId, int seekerId, Integer resumeId, String status, String coverLetter, Timestamp appliedAt) {
        this.id = id;
        this.jobId = jobId;
        this.seekerId = seekerId;
        this.resumeId = resumeId;
        this.status = status;
        this.coverLetter = coverLetter;
        this.appliedAt = appliedAt;
    }

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getJobId() { return jobId; }
    public void setJobId(int jobId) { this.jobId = jobId; }

    public int getSeekerId() { return seekerId; }
    public void setSeekerId(int seekerId) { this.seekerId = seekerId; }

    public Integer getResumeId() { return resumeId; }
    public void setResumeId(Integer resumeId) { this.resumeId = resumeId; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getCoverLetter() { return coverLetter; }
    public void setCoverLetter(String coverLetter) { this.coverLetter = coverLetter; }

    public Timestamp getAppliedAt() { return appliedAt; }
    public void setAppliedAt(Timestamp appliedAt) { this.appliedAt = appliedAt; }

    // Helper getters and setters
    public String getJobTitle() { return jobTitle; }
    public void setJobTitle(String jobTitle) { this.jobTitle = jobTitle; }

    public String getCompanyName() { return companyName; }
    public void setCompanyName(String companyName) { this.companyName = companyName; }

    public String getSeekerName() { return seekerName; }
    public void setSeekerName(String seekerName) { this.seekerName = seekerName; }

    public String getResumeName() { return resumeName; }
    public void setResumeName(String resumeName) { this.resumeName = resumeName; }
}
