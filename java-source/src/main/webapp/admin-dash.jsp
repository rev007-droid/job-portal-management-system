<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.jobportal.model.User" %>
<%@ page import="com.jobportal.model.Job" %>
<%@ page import="com.jobportal.dao.UserDao" %>
<%@ page import="com.jobportal.dao.JobDao" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%
    // Auth Check
    User user = (session != null) ? (User) session.getAttribute("user") : null;
    if (user == null || !"admin".equalsIgnoreCase(user.getRole())) {
        response.sendRedirect("login.jsp?msg=unauthorized");
        return;
    }

    UserDao userDao = new UserDao();
    JobDao jobDao = new JobDao();

    Map<String, Integer> stats = userDao.getAdminStatistics();
    List<User> userList = userDao.getAllUsers();
    List<Job> allJobs = jobDao.getAllJobs();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard | CareerPulse</title>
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
                <li><a href="admin-dash.jsp" class="active">Admin Portal</a></li>
                <li><span style="color: var(--text-secondary);">Role: <strong>Administrator</strong></span></li>
                <li><a href="login?action=logout" class="btn-secondary">Logout</a></li>
            </ul>
        </div>
    </header>

    <main>
        <div class="dash-header">
            <div class="user-welcome">
                <h1>Administrative Console</h1>
                <p>System statistics, user logs, and portal management controls.</p>
            </div>
        </div>

        <%-- Statistics Grid --%>
        <div class="stats-grid">
            <div class="stat-card">
                <span class="stat-title">Active Job Seekers</span>
                <span class="stat-value"><%= stats.getOrDefault("totalSeekers", 0) %></span>
            </div>
            <div class="stat-card">
                <span class="stat-title">Registered Recruiters</span>
                <span class="stat-value"><%= stats.getOrDefault("totalRecruiters", 0) %></span>
            </div>
            <div class="stat-card">
                <span class="stat-title">Total Job Openings</span>
                <span class="stat-value"><%= stats.getOrDefault("totalJobs", 0) %></span>
            </div>
            <div class="stat-card">
                <span class="stat-title">Applications Submitted</span>
                <span class="stat-value"><%= stats.getOrDefault("totalApplications", 0) %></span>
            </div>
        </div>

        <%-- Alerts --%>
        <%
            String msg = request.getParameter("msg");
            if ("user_deleted".equals(msg)) {
        %>
            <div class="alert alert-success">User account deleted successfully.</div>
        <%
            } else if ("job_deleted".equals(msg)) {
        %>
            <div class="alert alert-success">Job post removed from system.</div>
        <%
            }
        %>

        <div class="tabs-header">
            <button class="tab-btn active" id="btn-users" onclick="switchTab('users')">Manage Users</button>
            <button class="tab-btn" id="btn-jobs" onclick="switchTab('jobs')">Manage Job Postings</button>
        </div>

        <!-- Section 1: User Management -->
        <div id="tab-users" class="tab-content active">
            <div class="card" style="padding: 2rem;">
                <h3>User Directory</h3>
                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Name</th>
                                <th>Username</th>
                                <th>Email</th>
                                <th>Role</th>
                                <th>Company</th>
                                <th>Joined Date</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (User u : userList) { 
                                String roleBadge = "badge-pending"; // seeker
                                if ("recruiter".equalsIgnoreCase(u.getRole())) roleBadge = "badge-shortlisted";
                                else if ("admin".equalsIgnoreCase(u.getRole())) roleBadge = "badge-rejected"; // custom styles
                            %>
                                <tr>
                                    <td style="font-weight: 600;"><%= u.getFullName() %></td>
                                    <td><%= u.getUsername() %></td>
                                    <td><%= u.getEmail() %></td>
                                    <td>
                                        <span class="badge <%= roleBadge %>"><%= u.getRole() %></span>
                                    </td>
                                    <td><%= u.getCompanyName() != null ? u.getCompanyName() : "-" %></td>
                                    <td><%= u.getCreatedAt() %></td>
                                    <td>
                                        <% if (!"admin".equalsIgnoreCase(u.getRole())) { %>
                                            <form action="UserServlet" method="POST" onsubmit="return confirm('Are you sure you want to delete this user? This will also remove all their jobs/applications.');" style="display:inline;">
                                                <input type="hidden" name="action" value="delete">
                                                <input type="hidden" name="userId" value="<%= u.getId() %>">
                                                <button type="submit" class="btn-secondary" style="color: var(--accent-red); border-color: rgba(239, 68, 68, 0.2); padding: 0.35rem 0.75rem; font-size: 0.8rem;">Delete</button>
                                            </form>
                                        <% } else { %>
                                            <span style="color: var(--text-secondary); font-size: 0.85rem;">Protected</span>
                                        <% } %>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Section 2: Job Listing Management -->
        <div id="tab-jobs" class="tab-content">
            <div class="card" style="padding: 2rem;">
                <h3>Active Portal Listings</h3>
                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Job Title</th>
                                <th>Company</th>
                                <th>Location</th>
                                <th>Category</th>
                                <th>Type</th>
                                <th>Salary</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Job j : allJobs) { %>
                                <tr>
                                    <td style="font-weight: 600;"><%= j.getTitle() %></td>
                                    <td><%= j.getCompany() %></td>
                                    <td><%= j.getLocation() %></td>
                                    <td><%= j.getCategory() %></td>
                                    <td><%= j.getType() %></td>
                                    <td><%= j.getSalary() %></td>
                                    <td>
                                        <a href="jobs?action=delete&id=<%= j.getId() %>" class="btn-secondary" 
                                           style="color: var(--accent-red); border-color: rgba(239, 68, 68, 0.2); padding: 0.35rem 0.75rem; font-size: 0.8rem;"
                                           onclick="return confirm('Are you sure you want to delete this job listing?');">
                                            Remove Listing
                                        </a>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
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
