<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login | CareerPulse</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
</head>
<body>

    <header>
        <div class="nav-container">
            <a href="index.jsp" class="logo">Career<span>Pulse</span></a>
            <ul class="nav-links">
                <li><a href="jobs">Find Jobs</a></li>
                <li><a href="login.jsp" class="active">Login</a></li>
                <li><a href="register.jsp" class="btn-primary">Register</a></li>
            </ul>
        </div>
    </header>

    <main>
        <div class="card form-container">
            <h2 class="form-title">Welcome Back</h2>
            <p class="form-subtitle">Login to manage your profile and view listings</p>

            <%-- Success / Logout Notification Messages --%>
            <%
                String msg = request.getParameter("msg");
                if ("register_success".equals(msg)) {
            %>
                <div class="alert alert-success">Registration successful! Please login below.</div>
            <%
                } else if ("logged_out".equals(msg)) {
            %>
                <div class="alert alert-success">You have logged out successfully.</div>
            <%
                } else if ("unauthorized".equals(msg)) {
            %>
                <div class="alert alert-danger">Please login to access this section.</div>
            <%
                }
            %>

            <%-- Error Messages --%>
            <%
                String error = (String) request.getAttribute("errorMessage");
                if (error != null) {
            %>
                <div class="alert alert-danger"><%= error %></div>
            <%
                }
            %>

            <form action="login" method="POST">
                <div class="form-group">
                    <label for="username">Username</label>
                    <input type="text" id="username" name="username" class="form-control" placeholder="Enter your username" required autocomplete="username">
                </div>

                <div class="form-group">
                    <label for="password">Password</label>
                    <input type="password" id="password" name="password" class="form-control" placeholder="Enter your password" required autocomplete="current-password">
                </div>

                <button type="submit" class="btn-primary" style="width: 100%; padding: 0.8rem; margin-top: 1rem;">Login</button>
            </form>
            
            <p style="text-align: center; color: var(--text-secondary); margin-top: 1.5rem; font-size: 0.9rem;">
                Don't have an account? <a href="register.jsp" style="color: var(--accent-indigo); text-decoration: none; font-weight: 600;">Sign up here</a>
            </p>
        </div>
    </main>

    <footer>
        <p>&copy; 2026 CareerPulse Job Portal. Powered by Java, Servlets, and JSP.</p>
    </footer>

</body>
</html>
