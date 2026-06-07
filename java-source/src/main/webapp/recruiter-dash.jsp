<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.jobportal.model.User" %>
<%@ page import="com.jobportal.model.Job" %>
<%@ page import="com.jobportal.model.Application" %>
<%@ page import="com.jobportal.dao.JobDao" %>
<%@ page import="com.jobportal.dao.ApplicationDao" %>
<%@ page import="java.util.List" %>
<%
    // Auth Check
    User user = (session != null) ? (User) session.getAttribute("user") : null;
    if (user == null || !"recruiter".equalsIgnoreCase(user.getRole())) {
        response.sendRedirect("login.jsp?msg=unauthorized");
        return;
    }

    JobDao jobDao = new JobDao();
    ApplicationDao appDao = new ApplicationDao();

    List<Job> myJobs = jobDao.getJobsByRecruiter(user.getId());
    List<Application> incomingApps = appDao.getApplicationsForRecruiter(user.getId());
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Recruiter Dashboard | CareerPulse</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
    <style>
        .tabs-header {
            display: flex;
            gap: 1rem;
            margin-bottom: 2rem;
            border-bottom: 1px solid var(--glass-border);
            padding-bottom: 0.5rem;
        }
        .tab-btn {
            background: transparent;
            border: none;
            color: var(--text-secondary);
            font-size: 1rem;
            font-weight: 600;
            padding: 0.5rem 1rem;
            cursor: pointer;
            border-radius: 4px;
            transition: all 0.2s ease;
        }
        .tab-btn.active {
            color: var(--accent-indigo);
            border-bottom: 2px solid var(--accent-indigo);
            border-radius: 0;
        }
        .tab-content {
            display: none;
        }
        .tab-content.active {
            display: block;
        }
    </style>
</head>
<body>

    <header>
        <div class="nav-container">
            <a href="index.jsp" class="logo">Career<span>Pulse</span></a>
            <ul class="nav-links">
                <li><a href="recruiter-dash.jsp" class="active">Recruiter Panel</a></li>
                <li><span style="color: var(--text-secondary);">Company: <strong><%= user.getCompanyName() %></strong></span></li>
                <li><a href="login?action=logout" class="btn-secondary">Logout</a></li>
            </ul>
        </div>
    </header>

    <main>
        <div class="dash-header">
            <div class="user-welcome">
                <h1><%= user.getFullName() %></h1>
                <p><%= user.getDesignation() %> at <%= user.getCompanyName() %></p>
            </div>
            <button onclick="switchTab('post-job')" class="btn-primary">Post a New Job</button>
        </div>

        <%-- Alerts --%>
        <%
            String msg = request.getParameter("msg");
            if ("job_posted".equals(msg)) {
        %>
            <div class="alert alert-success">Job vacancy posted successfully!</div>
        <%
            } else if ("job_deleted".equals(msg)) {
        %>
            <div class="alert alert-success">Job vacancy listing removed successfully.</div>
        <%
            } else if ("status_updated".equals(msg)) {
        %>
            <div class="alert alert-success">Applicant status updated successfully.</div>
        <%
            }
        %>

        <div class="tabs-header">
            <button class="tab-btn active" id="btn-candidates" onclick="switchTab('candidates')">Incoming Applications (<%= incomingApps.size() %>)</button>
            <button class="tab-btn" id="btn-my-jobs" onclick="switchTab('my-jobs')">Active Job Listings (<%= myJobs.size() %>)</button>
            <button class="tab-btn" id="btn-post-job" onclick="switchTab('post-job')">Post Job</button>
        </div>

        <!-- Section 1: Candidates Applications -->
        <div id="tab-candidates" class="tab-content active">
            <div class="card" style="padding: 2rem;">
                <h3>Incoming Applicant Applications</h3>
                <% if (incomingApps.isEmpty()) { %>
                    <p style="color: var(--text-secondary); margin-top: 1rem;">No applications received yet.</p>
                <% } else { %>
                    <div class="table-responsive">
                        <table class="data-table">
                            <thead>
                                <tr>
                                    <th>Candidate</th>
                                    <th>Applied Job</th>
                                    <th>Applied Date</th>
                                    <th>Resume</th>
                                    <th>Status</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Application app : incomingApps) { 
                                    String statusClass = "badge-pending";
                                    if ("Shortlisted".equalsIgnoreCase(app.getStatus())) statusClass = "badge-shortlisted";
                                    else if ("Rejected".equalsIgnoreCase(app.getStatus())) statusClass = "badge-rejected";
                                %>
                                    <tr>
                                        <td style="font-weight: 600;"><%= app.getSeekerName() %></td>
                                        <td><%= app.getJobTitle() %></td>
                                        <td><%= app.getAppliedAt() %></td>
                                        <td>
                                            <% if (app.getResumeName() != null) { %>
                                                <a href="applications?action=download&file=<%= app.getResumeName() %>" style="color: var(--accent-indigo); text-decoration: none; font-weight: 500;">
                                                    Download Resume
                                                </a>
                                            <% } else { %>
                                                <span style="color: var(--text-secondary);">Not uploaded</span>
                                            <% } %>
                                        </td>
                                        <td>
                                            <span class="badge <%= statusClass %>"><%= app.getStatus() %></span>
                                        </td>
                                        <td>
                                            <form action="applications" method="POST" style="display: inline-block; margin-right: 0.5rem;">
                                                <input type="hidden" name="action" value="status_update">
                                                <input type="hidden" name="appId" value="<%= app.getId() %>">
                                                <input type="hidden" name="status" value="Shortlisted">
                                                <button type="submit" class="btn-primary" style="padding: 0.35rem 0.75rem; font-size: 0.8rem; background: var(--accent-green);">Shortlist</button>
                                            </form>
                                            <form action="applications" method="POST" style="display: inline-block;">
                                                <input type="hidden" name="action" value="status_update">
                                                <input type="hidden" name="appId" value="<%= app.getId() %>">
                                                <input type="hidden" name="status" value="Rejected">
                                                <button type="submit" class="btn-secondary" style="padding: 0.35rem 0.75rem; font-size: 0.8rem; border-color: rgba(239,68,68,0.4); color: var(--accent-red);">Reject</button>
                                            </form>
                                        </td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                <% } %>
            </div>
        </div>

        <!-- Section 2: Active Listings -->
        <div id="tab-my-jobs" class="tab-content">
            <div class="card" style="padding: 2rem;">
                <h3>Active Job Vacancies</h3>
                <% if (myJobs.isEmpty()) { %>
                    <p style="color: var(--text-secondary); margin-top: 1rem;">You haven't posted any jobs yet.</p>
                <% } else { %>
                    <div class="table-responsive">
                        <table class="data-table">
                            <thead>
                                <tr>
                                    <th>Job Title</th>
                                    <th>Location</th>
                                    <th>Type</th>
                                    <th>Category</th>
                                    <th>Salary Range</th>
                                    <th>Created At</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Job job : myJobs) { %>
                                    <tr>
                                        <td style="font-weight: 600;"><%= job.getTitle() %></td>
                                        <td><%= job.getLocation() %></td>
                                        <td><%= job.getType() %></td>
                                        <td><%= job.getCategory() %></td>
                                        <td><%= job.getSalary() %></td>
                                        <td><%= job.getCreatedAt() %></td>
                                        <td>
                                            <a href="jobs?action=delete&id=<%= job.getId() %>" class="btn-secondary" 
                                               style="color: var(--accent-red); border-color: rgba(239, 68, 68, 0.2); padding: 0.35rem 0.75rem; font-size: 0.8rem;"
                                               onclick="return confirm('Are you sure you want to delete this job posting?');">
                                                Delete
                                            </a>
                                        </td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                <% } %>
            </div>
        </div>

        <!-- Section 3: Job Posting Form -->
        <div id="tab-post-job" class="tab-content">
            <div class="card" style="max-width: 700px; margin: 0 auto; padding: 2rem;">
                <h3 style="margin-bottom: 1.5rem;">Create New Job Opening</h3>
                
                <form action="jobs" method="POST">
                    <input type="hidden" name="action" value="post">
                    
                    <div class="form-group">
                        <label for="title">Job Title</label>
                        <input type="text" id="title" name="title" class="form-control" placeholder="e.g. Senior Java Developer" required>
                    </div>

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 1rem;">
                        <div class="form-group">
                            <label for="location">Location</label>
                            <input type="text" id="location" name="location" class="form-control" placeholder="e.g. New York, NY or Remote" required>
                        </div>
                        <div class="form-group">
                            <label for="salary">Salary Range</label>
                            <input type="text" id="salary" name="salary" class="form-control" placeholder="e.g. $100k - $120k" required>
                        </div>
                    </div>

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 1rem;">
                        <div class="form-group">
                            <label for="category">Category</label>
                            <select id="category" name="category" class="form-control" required>
                                <option value="IT">IT / Software</option>
                                <option value="Finance">Finance</option>
                                <option value="HR">Human Resources</option>
                                <option value="Marketing">Marketing / Sales</option>
                                <option value="Healthcare">Healthcare</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="type">Job Type</label>
                            <select id="type" name="type" class="form-control" required>
                                <option value="Full-time">Full-time</option>
                                <option value="Part-time">Part-time</option>
                                <option value="Remote">Remote</option>
                                <option value="Contract">Contract</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="description">Job Description</label>
                        <textarea id="description" name="description" class="form-control" placeholder="Describe the responsibilities and scope of the job" required></textarea>
                    </div>

                    <div class="form-group">
                        <label for="requirements">Key Requirements</label>
                        <textarea id="requirements" name="requirements" class="form-control" placeholder="List core requirements (one per line)"></textarea>
                    </div>

                    <button type="submit" class="btn-primary" style="width: 100%; padding: 0.8rem; margin-top: 1rem;">Post Job Listing</button>
                </form>
            </div>
        </div>
    </main>

    <script>
        function switchTab(tabId) {
            // Hide all tabs
            var contents = document.getElementsByClassName("tab-content");
            for (var i = 0; i < contents.length; i++) {
                contents[i].classList.remove("active");
            }
            // Deactivate all buttons
            var buttons = document.getElementsByClassName("tab-btn");
            for (var i = 0; i < buttons.length; i++) {
                buttons[i].classList.remove("active");
            }

            // Show active tab
            document.getElementById("tab-" + tabId).classList.add("active");
            // Highlight button
            document.getElementById("btn-" + tabId).classList.add("active");
        }
    </script>

    <footer>
        <p>&copy; 2026 CareerPulse Job Portal. Powered by Java, Servlets, and JSP.</p>
    </footer>

</body>
</html>
