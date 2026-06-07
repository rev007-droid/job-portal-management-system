<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.jobportal.model.User" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CareerPulse | Job Portal Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
    <style>
        .hero {
            text-align: center;
            padding: 5rem 1rem 3rem 1rem;
            max-width: 800px;
            margin: 0 auto;
        }
        .hero h1 {
            font-size: 3.5rem;
            font-weight: 800;
            line-height: 1.1;
            margin-bottom: 1.5rem;
            letter-spacing: -1px;
            background: linear-gradient(135deg, #ffffff 30%, #a855f7 70%, #6366f1 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .hero p {
            font-size: 1.25rem;
            color: var(--text-secondary);
            margin-bottom: 2.5rem;
            line-height: 1.6;
        }
        .search-box {
            background: var(--glass-bg);
            border: 1px solid var(--glass-border);
            padding: 0.75rem;
            border-radius: 50px;
            display: flex;
            gap: 0.5rem;
            max-width: 650px;
            margin: 0 auto 4rem auto;
            box-shadow: var(--shadow-lg);
        }
        .search-box input {
            background: transparent;
            border: none;
            outline: none;
            color: var(--text-primary);
            padding: 0.75rem 1.5rem;
            font-size: 1rem;
            flex-grow: 1;
            font-family: inherit;
        }
        .search-box button {
            border-radius: 50px;
            padding: 0.75rem 2rem;
            font-size: 1rem;
        }
        .features-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 2rem;
            margin-top: 2rem;
        }
        .feature-card {
            background: var(--glass-bg);
            border: 1px solid var(--glass-border);
            padding: 2rem;
            border-radius: 16px;
            text-align: left;
        }
        .feature-card h3 {
            font-size: 1.25rem;
            margin-bottom: 0.75rem;
            color: var(--text-primary);
        }
        .feature-card p {
            color: var(--text-secondary);
            font-size: 0.95rem;
            line-height: 1.5;
        }
    </style>
</head>
<body>

    <header>
        <div class="nav-container">
            <a href="index.jsp" class="logo">Career<span>Pulse</span></a>
            <ul class="nav-links">
                <li><a href="jobs" class="active">Find Jobs</a></li>
                <%
                    User user = (session != null) ? (User) session.getAttribute("user") : null;
                    if (user != null) {
                        String dashboardLink = "index.jsp";
                        if ("seeker".equalsIgnoreCase(user.getRole())) dashboardLink = "seeker-dash.jsp";
                        else if ("recruiter".equalsIgnoreCase(user.getRole())) dashboardLink = "recruiter-dash.jsp";
                        else if ("admin".equalsIgnoreCase(user.getRole())) dashboardLink = "admin-dash.jsp";
                %>
                    <li><a href="<%= dashboardLink %>">Dashboard</a></li>
                    <li><a href="login?action=logout" class="btn-secondary">Logout</a></li>
                <% } else { %>
                    <li><a href="login.jsp">Login</a></li>
                    <li><a href="register.jsp" class="btn-primary">Register</a></li>
                <% } %>
            </ul>
        </div>
    </header>

    <main>
        <div class="hero">
            <h1>Discover Your Next Dream Career</h1>
            <p>Connect with leading recruiters, apply in one click with your verified resume, and track your applications in real-time. The ultimate portal for matches that matter.</p>
            
            <form action="jobs" method="GET" class="search-box">
                <input type="text" name="keyword" placeholder="Job title, keywords, or company..." required>
                <button type="submit" class="btn-primary">Search Jobs</button>
            </form>
        </div>

        <div class="features-grid">
            <div class="feature-card">
                <h3>For Job Seekers</h3>
                <p>Build your professional profile, upload your resume, browse curated jobs by department, and track application progress from submission to shortlist.</p>
            </div>
            <div class="feature-card">
                <h3>For Recruiters</h3>
                <p>Post open positions with specific salary ranges and criteria, manage incoming candidate applications, and update application status via an interactive tracking portal.</p>
            </div>
            <div class="feature-card">
                <h3>Fully Audited</h3>
                <p>Monitored by system administrators who oversee listings, protect security, and ensure seamless role authentication and database interactions.</p>
            </div>
        </div>
    </main>

    <footer>
        <p>&copy; 2026 CareerPulse Job Portal. Powered by Java, Servlets, and JSP.</p>
    </footer>

</body>
</html>
