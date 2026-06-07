package com.jobportal.controller;

import com.jobportal.dao.JobDao;
import com.jobportal.model.Job;
import com.jobportal.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/jobs")
public class JobServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private JobDao jobDao;

    @Override
    public void init() {
        jobDao = new JobDao();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if ("delete".equals(action)) {
            // Check auth (Admin or Recruiter who owns it)
            if (user == null || (!"recruiter".equalsIgnoreCase(user.getRole()) && !"admin".equalsIgnoreCase(user.getRole()))) {
                response.sendRedirect("login.jsp?msg=unauthorized");
                return;
            }
            int jobId = Integer.parseInt(request.getParameter("id"));
            
            // Delete job
            boolean success = jobDao.deleteJob(jobId);
            if (success) {
                if ("admin".equalsIgnoreCase(user.getRole())) {
                    response.sendRedirect("admin-dash.jsp?msg=job_deleted");
                } else {
                    response.sendRedirect("recruiter-dash.jsp?msg=job_deleted");
                }
            } else {
                response.sendRedirect("index.jsp?msg=error");
            }
        } else {
            // Search or List jobs
            String keyword = request.getParameter("keyword");
            String location = request.getParameter("location");
            String category = request.getParameter("category");
            String type = request.getParameter("type");

            List<Job> jobList = jobDao.searchJobs(keyword, location, category, type);
            request.setAttribute("jobList", jobList);
            request.getRequestDispatcher("jobs.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null || (!"recruiter".equalsIgnoreCase(user.getRole()) && !"admin".equalsIgnoreCase(user.getRole()))) {
            response.sendRedirect("login.jsp?msg=unauthorized");
            return;
        }

        String action = request.getParameter("action");

        if ("post".equals(action)) {
            String title = request.getParameter("title");
            String company = user.getCompanyName(); // Recruiter's company
            if (company == null || company.isEmpty()) {
                company = request.getParameter("company"); // Fallback
            }
            String location = request.getParameter("location");
            String category = request.getParameter("category");
            String type = request.getParameter("type");
            String salary = request.getParameter("salary");
            String description = request.getParameter("description");
            String requirements = request.getParameter("requirements");

            Job job = new Job();
            job.setRecruiterId(user.getId());
            job.setTitle(title);
            job.setCompany(company);
            job.setLocation(location);
            job.setCategory(category);
            job.setType(type);
            job.setSalary(salary);
            job.setDescription(description);
            job.setRequirements(requirements);

            boolean success = jobDao.postJob(job);
            if (success) {
                response.sendRedirect("recruiter-dash.jsp?msg=job_posted");
            } else {
                request.setAttribute("errorMessage", "Failed to post job!");
                request.getRequestDispatcher("recruiter-dash.jsp").forward(request, response);
            }
        } else if ("update".equals(action)) {
            int jobId = Integer.parseInt(request.getParameter("jobId"));
            String title = request.getParameter("title");
            String company = request.getParameter("company");
            String location = request.getParameter("location");
            String category = request.getParameter("category");
            String type = request.getParameter("type");
            String salary = request.getParameter("salary");
            String description = request.getParameter("description");
            String requirements = request.getParameter("requirements");

            Job job = new Job();
            job.setId(jobId);
            job.setRecruiterId(user.getId());
            job.setTitle(title);
            job.setCompany(company);
            job.setLocation(location);
            job.setCategory(category);
            job.setType(type);
            job.setSalary(salary);
            job.setDescription(description);
            job.setRequirements(requirements);

            boolean success = jobDao.updateJob(job);
            if (success) {
                response.sendRedirect("recruiter-dash.jsp?msg=job_updated");
            } else {
                request.setAttribute("errorMessage", "Failed to update job!");
                request.getRequestDispatcher("recruiter-dash.jsp").forward(request, response);
            }
        }
    }
}
