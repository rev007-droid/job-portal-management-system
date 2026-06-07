<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.jobportal.model.User" %>
<%@ page import="com.jobportal.model.Job" %>
<%@ page import="com.jobportal.dao.JobDao" %>
<%@ page import="java.util.List" %>
<%
    // Get user from session
    User user = (session != null) ? (User) session.getAttribute("user") : null;
    
    // Get job list from request or fetch all if not set
    List<Job> jobList = (List<Job>) request.getAttribute("jobList");
    if (jobList == null) {
        JobDao jobDao = new JobDao();
        jobList = jobDao.getAllJobs();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Search Jobs | CareerPulse</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
    <style>
        .filter-panel {
            background: var(--glass-bg);
            border: 1px solid var(--glass-border);
            padding: 1.5rem;
            border-radius: 12px;
            margin-bottom: 2rem;
            display: grid;
            grid-template-columns: 2fr 1fr 1fr 1fr auto;
            gap: 1rem;
            align-items: end;
        }
        .filter-panel .form-group {
            margin-bottom: 0;
        }
        
        /* Modal Style */
        .modal {
            display: none;
            position: fixed;
            z-index: 1000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            overflow: auto;
            background-color: rgba(15, 23, 42, 0.85);
            backdrop-filter: blur(8px);
        }
        .modal-content {
            background: var(--bg-secondary);
            border: 1px solid var(--glass-border);
            border-radius: 16px;
            margin: 10% auto;
            padding: 2.5rem;
            max-width: 600px;
            position: relative;
            box-shadow: var(--shadow-lg);
        }
        .close-btn {
            position: absolute;
            top: 1.25rem;
            right: 1.5rem;
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--text-secondary);
            cursor: pointer;
            transition: color 0.2s;
        }
        .close-btn:hover {
            color: var(--text-primary);
        }
    </style>
</head>
<body>

    <header>
        <div class="nav-container">
            <a href="index.jsp" class="logo">Career<span>Pulse</span></a>
            <ul class="nav-links">
                <li><a href="jobs" class="active">Find Jobs</a></li>
                <% if (user != null) { 
                    String dash = "seeker-dash.jsp";
                    if ("recruiter".equals(user.getRole())) dash = "recruiter-dash.jsp";
                    else if ("admin".equals(user.getRole())) dash = "admin-dash.jsp";
                %>
                    <li><a href="<%= dash %>">Dashboard</a></li>
                    <li><a href="login?action=logout" class="btn-secondary">Logout</a></li>
                <% } else { %>
                    <li><a href="login.jsp">Login</a></li>
                    <li><a href="register.jsp" class="btn-primary">Register</a></li>
                <% } %>
            </ul>
        </div>
    </header>

    <main>
        <div class="user-welcome" style="margin-bottom: 2rem;">
            <h1>Search Opportunities</h1>
            <p>Find the perfect career match from top-tier recruiters</p>
        </div>

        <!-- Filter Panel -->
        <form action="jobs" method="GET" class="filter-panel">
            <div class="form-group">
                <label for="keyword">Keyword</label>
                <input type="text" id="keyword" name="keyword" class="form-control" placeholder="Job title, description..." value="<%= request.getParameter("keyword") != null ? request.getParameter("keyword") : "" %>">
            </div>
            <div class="form-group">
                <label for="location">Location</label>
                <input type="text" id="location" name="location" class="form-control" placeholder="e.g. Remote" value="<%= request.getParameter("location") != null ? request.getParameter("location") : "" %>">
            </div>
            <div class="form-group">
                <label for="category">Category</label>
                <select id="category" name="category" class="form-control">
                    <option value="All">All Categories</option>
                    <option value="IT" <%= "IT".equals(request.getParameter("category")) ? "selected" : "" %>>IT / Software</option>
                    <option value="Finance" <%= "Finance".equals(request.getParameter("category")) ? "selected" : "" %>>Finance</option>
                    <option value="HR" <%= "HR".equals(request.getParameter("category")) ? "selected" : "" %>>Human Resources</option>
                    <option value="Marketing" <%= "Marketing".equals(request.getParameter("category")) ? "selected" : "" %>>Marketing</option>
                </select>
            </div>
            <div class="form-group">
                <label for="type">Job Type</label>
                <select id="type" name="type" class="form-control">
                    <option value="All">All Types</option>
                    <option value="Full-time" <%= "Full-time".equals(request.getParameter("type")) ? "selected" : "" %>>Full-time</option>
                    <option value="Part-time" <%= "Part-time".equals(request.getParameter("type")) ? "selected" : "" %>>Part-time</option>
                    <option value="Remote" <%= "Remote".equals(request.getParameter("type")) ? "selected" : "" %>>Remote</option>
                    <option value="Contract" <%= "Contract".equals(request.getParameter("type")) ? "selected" : "" %>>Contract</option>
                </select>
            </div>
            <button type="submit" class="btn-primary" style="padding: 0.75rem 1.5rem;">Filter</button>
        </form>

        <!-- Jobs Grid -->
        <div class="job-grid">
            <% if (jobList.isEmpty()) { %>
                <div style="grid-column: 1/-1; text-align: center; padding: 4rem 0;">
                    <p style="color: var(--text-secondary); font-size: 1.1rem;">No jobs found matching your filters.</p>
                </div>
            <% } else { 
                for (Job job : jobList) { 
            %>
                <div class="job-card">
                    <span class="job-company"><%= job.getCompany() %></span>
                    <h3 class="job-title"><%= job.getTitle() %></h3>
                    <div class="job-tags">
                        <span class="tag"><%= job.getLocation() %></span>
                        <span class="tag"><%= job.getType() %></span>
                        <span class="tag"><%= job.getCategory() %></span>
                    </div>
                    <p class="job-description">
                        <%= job.getDescription().length() > 140 ? job.getDescription().substring(0, 140) + "..." : job.getDescription() %>
                    </p>
                    <div class="job-meta">
                        <span class="job-salary"><%= job.getSalary() %></span>
                        
                        <% if (user == null) { %>
                            <a href="login.jsp?msg=unauthorized" class="btn-primary" style="font-size: 0.85rem; padding: 0.5rem 1rem;">Login to Apply</a>
                        <% } else if ("seeker".equalsIgnoreCase(user.getRole())) { %>
                            <button class="btn-primary" style="font-size: 0.85rem; padding: 0.5rem 1rem;" 
                                    onclick="openApplyModal('<%= job.getId() %>', '<%= job.getTitle().replace("'", "\\'") %>', '<%= job.getCompany().replace("'", "\\'") %>')">
                                Apply Now
                            </button>
                        <% } else { %>
                            <span style="color: var(--text-secondary); font-size: 0.85rem; font-weight: 500;">Listing Active</span>
                        <% } %>
                    </div>
                </div>
            <% } 
            } %>
        </div>
    </main>

    <!-- Application Modal -->
    <div id="applyModal" class="modal">
        <div class="modal-content">
            <span class="close-btn" onclick="closeApplyModal()">&times;</span>
            <h2 id="modalTitle" style="margin-bottom: 0.5rem; font-weight: 800;">Apply for Job</h2>
            <p id="modalCompany" style="color: var(--accent-indigo); font-weight: 700; text-transform: uppercase; font-size: 0.9rem; margin-bottom: 2rem;">Company Name</p>
            
            <form action="applications" method="POST" enctype="multipart/form-data">
                <input type="hidden" name="action" value="apply">
                <input type="hidden" id="modalJobId" name="jobId" value="">
                
                <div class="form-group">
                    <label for="resumeFile">Resume Upload (PDF or DOCX)</label>
                    <input type="file" id="resumeFile" name="resumeFile" class="form-control" accept=".pdf,.doc,.docx" required>
                    <small style="color: var(--text-secondary); margin-top: 0.25rem; display: block;">If you have previously uploaded a resume, you can leave this empty to reuse it.</small>
                </div>
                
                <div class="form-group">
                    <label for="coverLetter">Cover Letter / Pitch</label>
                    <textarea id="coverLetter" name="coverLetter" class="form-control" rows="4" placeholder="Briefly describe why you are a good fit for this role..." required></textarea>
                </div>
                
                <button type="submit" class="btn-primary" style="width: 100%; padding: 0.8rem; margin-top: 1rem;">Submit Application</button>
            </form>
        </div>
    </div>

    <script>
        var modal = document.getElementById("applyModal");

        function openApplyModal(jobId, jobTitle, company) {
            document.getElementById("modalJobId").value = jobId;
            document.getElementById("modalTitle").innerText = "Apply for: " + jobTitle;
            document.getElementById("modalCompany").innerText = company;
            modal.style.display = "block";
        }

        function closeApplyModal() {
            modal.style.display = "none";
        }

        // Close when clicking outside of modal
        window.onclick = function(event) {
            if (event.target == modal) {
                modal.style.display = "none";
            }
        }
    </script>

    <footer>
        <p>&copy; 2026 CareerPulse Job Portal. Powered by Java, Servlets, and JSP.</p>
    </footer>

</body>
</html>
