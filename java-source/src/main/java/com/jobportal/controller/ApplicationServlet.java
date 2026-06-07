package com.jobportal.controller;

import com.jobportal.dao.ApplicationDao;
import com.jobportal.model.Application;
import com.jobportal.model.Resume;
import com.jobportal.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.File;
import java.io.IOException;

@WebServlet("/applications")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2,  // 2MB
        maxFileSize = 1024 * 1024 * 10,       // 10MB
        maxRequestSize = 1024 * 1024 * 50      // 50MB
)
public class ApplicationServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private ApplicationDao applicationDao;
    private static final String UPLOAD_DIR = "uploads/resumes";

    @Override
    public void init() {
        applicationDao = new ApplicationDao();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            response.sendRedirect("login.jsp?msg=unauthorized");
            return;
        }

        String action = request.getParameter("action");
        if ("download".equals(action)) {
            // Stream resume file to recruiter/admin
            String fileName = request.getParameter("file");
            if (fileName == null || fileName.isEmpty()) {
                response.sendRedirect("index.jsp?msg=error");
                return;
            }

            String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIR;
            File file = new File(uploadPath + File.separator + fileName);

            if (file.exists()) {
                response.setContentType("application/octet-stream");
                response.setContentLength((int) file.length());
                response.setHeader("Content-Disposition", "attachment; filename=\"" + file.getName() + "\"");

                try (java.io.FileInputStream inStream = new java.io.FileInputStream(file);
                     java.io.OutputStream outStream = response.getOutputStream()) {
                    byte[] buffer = new byte[4096];
                    int bytesRead;
                    while ((bytesRead = inStream.read(buffer)) != -1) {
                        outStream.write(buffer, 0, bytesRead);
                    }
                }
            } else {
                response.sendRedirect("index.jsp?msg=file_not_found");
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            response.sendRedirect("login.jsp?msg=unauthorized");
            return;
        }

        String action = request.getParameter("action");

        if ("apply".equals(action)) {
            if (!"seeker".equalsIgnoreCase(user.getRole())) {
                response.sendRedirect("login.jsp?msg=unauthorized");
                return;
            }

            int jobId = Integer.parseInt(request.getParameter("jobId"));
            String coverLetter = request.getParameter("coverLetter");

            // 1. Check if already applied
            if (applicationDao.hasApplied(user.getId(), jobId)) {
                response.sendRedirect("seeker-dash.jsp?msg=already_applied");
                return;
            }

            // 2. Handle Resume Upload (if any new resume is uploaded, or retrieve existing)
            int resumeId = -1;
            Part filePart = request.getPart("resumeFile");
            String fileName = getFileName(filePart);

            if (fileName != null && !fileName.isEmpty()) {
                // Ensure upload folder exists
                String applicationPath = getServletContext().getRealPath("");
                String uploadPath = applicationPath + File.separator + UPLOAD_DIR;
                File uploadDir = new File(uploadPath);
                if (!uploadDir.exists()) {
                    uploadDir.mkdirs();
                }

                String filePath = UPLOAD_DIR + File.separator + fileName;
                filePart.write(uploadPath + File.separator + fileName);

                // Create resume record
                Resume resume = new Resume();
                resume.setSeekerId(user.getId());
                resume.setFileName(fileName);
                resume.setFilePath(filePath);
                resumeId = applicationDao.uploadResume(resume);
            } else {
                // Get existing resume if they didn't upload a new one
                Resume existingResume = applicationDao.getResumeBySeekerId(user.getId());
                if (existingResume != null) {
                    resumeId = existingResume.getId();
                }
            }

            // 3. Create Application
            Application app = new Application();
            app.setJobId(jobId);
            app.setSeekerId(user.getId());
            if (resumeId != -1) {
                app.setResumeId(resumeId);
            }
            app.setStatus("Pending");
            app.setCoverLetter(coverLetter);

            boolean success = applicationDao.applyForJob(app);
            if (success) {
                response.sendRedirect("seeker-dash.jsp?msg=apply_success");
            } else {
                response.sendRedirect("seeker-dash.jsp?msg=apply_failed");
            }

        } else if ("status_update".equals(action)) {
            // Update application status (Shortlisted/Rejected) by recruiter
            if (!"recruiter".equalsIgnoreCase(user.getRole())) {
                response.sendRedirect("login.jsp?msg=unauthorized");
                return;
            }

            int appId = Integer.parseInt(request.getParameter("appId"));
            String status = request.getParameter("status"); // Shortlisted, Rejected

            boolean success = applicationDao.updateApplicationStatus(appId, status);
            if (success) {
                response.sendRedirect("recruiter-dash.jsp?msg=status_updated");
            } else {
                response.sendRedirect("recruiter-dash.jsp?msg=status_failed");
            }
        }
    }

    // Helper method to extract filename from HTTP Header Content-Disposition
    private String getFileName(Part part) {
        String contentDisp = part.getHeader("content-disposition");
        String[] tokens = contentDisp.split(";");
        for (String token : tokens) {
            if (token.trim().startsWith("filename")) {
                return token.substring(token.indexOf("=") + 2, token.length() - 1);
            }
        }
        return "";
    }
}
