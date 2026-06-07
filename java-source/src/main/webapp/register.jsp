<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register | CareerPulse</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
    <style>
        .recruiter-fields {
            display: none;
            border-left: 2px solid var(--accent-indigo);
            padding-left: 1rem;
            margin-bottom: 1.5rem;
        }
    </style>
</head>
<body>

    <header>
        <div class="nav-container">
            <a href="index.jsp" class="logo">Career<span>Pulse</span></a>
            <ul class="nav-links">
                <li><a href="jobs">Find Jobs</a></li>
                <li><a href="login.jsp">Login</a></li>
                <li><a href="register.jsp" class="active">Register</a></li>
            </ul>
        </div>
    </header>

    <main>
        <div class="card form-container">
            <h2 class="form-title">Create Account</h2>
            <p class="form-subtitle">Join us to start matching with jobs or posting openings</p>

            <%-- Error Messages --%>
            <%
                String error = (String) request.getAttribute("errorMessage");
                if (error != null) {
            %>
                <div class="alert alert-danger"><%= error %></div>
            <%
                }
            %>

            <form action="register" method="POST">
                <div class="form-group">
                    <label for="fullName">Full Name</label>
                    <input type="text" id="fullName" name="fullName" class="form-control" placeholder="Enter your full name" required>
                </div>

                <div class="form-group">
                    <label for="email">Email Address</label>
                    <input type="email" id="email" name="email" class="form-control" placeholder="Enter your email" required autocomplete="email">
                </div>

                <div class="form-group">
                    <label for="phone">Phone Number</label>
                    <input type="tel" id="phone" name="phone" class="form-control" placeholder="e.g. +1 555-0199">
                </div>

                <div class="form-group">
                    <label for="role">Register As</label>
                    <select id="role" name="role" class="form-control" onchange="toggleRecruiterFields()" required>
                        <option value="seeker">Job Seeker</option>
                        <option value="recruiter">Recruiter</option>
                    </select>
                </div>

                <!-- Recruiter Specific Fields -->
                <div id="recruiterFields" class="recruiter-fields">
                    <div class="form-group">
                        <label for="companyName">Company Name</label>
                        <input type="text" id="companyName" name="companyName" class="form-control" placeholder="e.g. Google">
                    </div>
                    <div class="form-group">
                        <label for="designation">Designation</label>
                        <input type="text" id="designation" name="designation" class="form-control" placeholder="e.g. Senior Recruiter">
                    </div>
                </div>

                <div class="form-group">
                    <label for="username">Username</label>
                    <input type="text" id="username" name="username" class="form-control" placeholder="Choose a unique username" required autocomplete="username">
                </div>

                <div class="form-group">
                    <label for="password">Password</label>
                    <input type="password" id="password" name="password" class="form-control" placeholder="Choose a strong password" required autocomplete="new-password">
                </div>

                <button type="submit" class="btn-primary" style="width: 100%; padding: 0.8rem; margin-top: 1rem;">Sign Up</button>
            </form>
            
            <p style="text-align: center; color: var(--text-secondary); margin-top: 1.5rem; font-size: 0.9rem;">
                Already have an account? <a href="login.jsp" style="color: var(--accent-indigo); text-decoration: none; font-weight: 600;">Login here</a>
            </p>
        </div>
    </main>

    <script>
        function toggleRecruiterFields() {
            var roleSelect = document.getElementById("role");
            var recruiterFieldsDiv = document.getElementById("recruiterFields");
            var companyInput = document.getElementById("companyName");
            var designationInput = document.getElementById("designation");

            if (roleSelect.value === "recruiter") {
                recruiterFieldsDiv.style.display = "block";
                companyInput.required = true;
                designationInput.required = true;
            } else {
                recruiterFieldsDiv.style.display = "none";
                companyInput.required = false;
                designationInput.required = false;
                companyInput.value = "";
                designationInput.value = "";
            }
        }
    </script>

    <footer>
        <p>&copy; 2026 CareerPulse Job Portal. Powered by Java, Servlets, and JSP.</p>
    </footer>

</body>
</html>
