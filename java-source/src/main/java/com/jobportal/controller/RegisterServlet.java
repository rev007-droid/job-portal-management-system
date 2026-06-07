package com.jobportal.controller;

import com.jobportal.dao.UserDao;
import com.jobportal.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserDao userDao;

    @Override
    public void init() {
        userDao = new UserDao();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("register.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String email = request.getParameter("email");
        String role = request.getParameter("role");
        String fullName = request.getParameter("fullName");
        String phone = request.getParameter("phone");
        
        // Fields specific to recruiter
        String companyName = null;
        String designation = null;
        if ("recruiter".equals(role)) {
            companyName = request.getParameter("companyName");
            designation = request.getParameter("designation");
        }

        User user = new User();
        user.setUsername(username);
        user.setPassword(password); // In production, hash the password
        user.setEmail(email);
        user.setRole(role);
        user.setFullName(fullName);
        user.setPhone(phone);
        user.setCompanyName(companyName);
        user.setDesignation(designation);

        boolean isSuccess = userDao.registerUser(user);

        if (isSuccess) {
            response.sendRedirect("login.jsp?msg=register_success");
        } else {
            request.setAttribute("errorMessage", "Registration failed! Username or Email might already exist.");
            request.getRequestDispatcher("register.jsp").forward(request, response);
        }
    }
}
