<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.jobportal.model.User" %>
<%@ page import="com.jobportal.model.Application" %>
<%@ page import="com.jobportal.dao.ApplicationDao" %>
<%@ page import="java.util.List" %>
<%
    // Auth Check
    User user = (session != null) ? (User) session.getAttribute("user") : null;
    if (user == null || !"seeker".equalsIgnoreCase(user.getRole())) {
        response.sendRedirect("login.jsp?msg=unauthorized");
        return;
    }

    // Fetch Seeker's Applications
    ApplicationDao appDao = new ApplicationDao();
    List<Application> appList = appDao.getApplicationsBySeeker(user.getId());
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Seeker Dashboard | CareerPulse</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
</head>
<body>

    <header>
        <div class="nav-container">
            <a href="index.jsp" class="logo">Career<span>Pulse</span></a>
            <ul class="nav-links">
                <li><a href="jobs">Find Jobs</a></li>
                <li><a href="seeker-dash.jsp" class="active">My Dashboard</a></li>
                <li><span style="color: var(--text-secondary);">Welcome, <strong><%= user.getFullName() %></strong></span></li>
                <li><a href="login?action=logout" class="btn-secondary">Logout</a></li>
            </ul>
        </div>
    </header>

    <main>
        <div class="dash-header">
            <div class="user-welcome">
                <h1>My Applications</h1>
                <p>Track your active applications and status updates below</p>
            </div>
            <a href="jobs" class="btn-primary">Browse New Jobs</a>
        </div>

        <%-- Dynamic Alert Messages --%>
        <%
            String msg = request.getParameter("msg");
            if ("apply_success".equals(msg)) {
        %>
            <div class="alert alert-success">Application submitted successfully!</div>
        <%
            } else if ("already_applied".equals(msg)) {
        %>
            <div class="alert alert-danger">You have already applied for this job listing.</div>
        <%
            } else if ("apply_failed".equals(msg)) {
        %>
            <div class="alert alert-danger">Application submission failed. Please try again.</div>
        <%
            }
        %>

        <div class="card" style="padding: 2rem;">
            <h3>Application History</h3>
            
            <% if (appList == null || appList.isEmpty()) { %>
                <div style="text-align: center; padding: 3rem 0; color: var(--text-secondary);">
                    <p style="font-size: 1.1rem; margin-bottom: 1.5rem;">You haven't applied to any jobs yet.</p>
                    <a href="jobs" class="btn-secondary">Search and Apply Now</a>
                </div>
            <% } else { %>
                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Job Title</th>
                                <th>Company</th>
                                <th>Applied Date</th>
                                <th>Resume Used</th>
                                <th>Status</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Application app : appList) { 
                                String statusClass = "badge-pending";
                                if ("Shortlisted".equalsIgnoreCase(app.getStatus())) statusClass = "badge-shortlisted";
                                else if ("Rejected".equalsIgnoreCase(app.getStatus())) statusClass = "badge-rejected";
                            %>
                                <tr>
                                    <td style="font-weight: 600;"><%= app.getJobTitle() %></td>
                                    <td><%= app.getCompanyName() %></td>
                                    <td><%= app.getAppliedAt() %></td>
                                    <td style="color: var(--text-secondary); font-size: 0.9rem;">
                                        <%= app.getResumeName() != null ? app.getResumeName() : "No resume attached" %>
                                    </td>
                                    <td>
                                        <span class="badge <%= statusClass %>"><%= app.getStatus() %></span>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
        </div>
    </main>

    <footer>
        <p>&copy; 2026 CareerPulse Job Portal. Powered by Java, Servlets, and JSP.</p>
    </footer>

</body>
</html>
