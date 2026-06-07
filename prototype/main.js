/* CareerPulse Job Portal - Frontend Prototype Javascript Engine */

// ============================================================================
// 1. Initial Mock Database State (Equivalent to MySQL Tables)
// ============================================================================
const DEFAULT_USERS = [
    { id: 1, username: "admin", password: "admin123", email: "admin@jobportal.com", role: "admin", fullName: "System Administrator", phone: "+1234567890", companyName: null, designation: null, createdAt: "2026-06-07 10:00:00" },
    { id: 2, username: "john_seeker", password: "password123", email: "john.doe@email.com", role: "seeker", fullName: "John Doe", phone: "+1987654321", companyName: null, designation: null, createdAt: "2026-06-07 10:05:00" },
    { id: 3, username: "jane_seeker", password: "password123", email: "jane.smith@email.com", role: "seeker", fullName: "Jane Smith", phone: "+1555666777", companyName: null, designation: null, createdAt: "2026-06-07 10:10:00" },
    { id: 4, username: "google_recruiter", password: "recruiter123", email: "hr@google.com", role: "recruiter", fullName: "Alice Johnson", phone: "+1444333222", companyName: "Google", designation: "Lead Technical Recruiter", createdAt: "2026-06-07 10:15:00" },
    { id: 5, username: "meta_recruiter", password: "recruiter123", email: "careers@meta.com", role: "recruiter", fullName: "Bob Miller", phone: "+1888999000", companyName: "Meta", designation: "Talent Acquisition Partner", createdAt: "2026-06-07 10:20:00" }
];

const DEFAULT_JOBS = [
    { id: 1, recruiterId: 4, title: "Senior Software Engineer (Java)", company: "Google", location: "Mountain View, CA", category: "IT", type: "Full-time", salary: "$150,000 - $180,000", description: "We are looking for a Senior Software Engineer with strong expertise in Java, microservices, and cloud architectures. You will lead a small team to build scalable core platform APIs.", requirements: "5+ years Java experience\nB.S. in Computer Science or equivalent\nExperience with Spring Boot and Kubernetes", createdAt: "2026-06-07 10:30:00" },
    { id: 2, recruiterId: 4, title: "Frontend Engineer (React)", company: "Google", location: "Remote", category: "IT", type: "Remote", salary: "$120,000 - $145,000", description: "Join our design systems team to build responsive, accessible React components used across Google products. Focus on clean CSS, performance, and cross-browser support.", requirements: "3+ years React & modern CSS\nExperience with accessibility standards (WCAG)\nStrong JavaScript skills", createdAt: "2026-06-07 10:35:00" },
    { id: 3, recruiterId: 5, title: "Data Analyst", company: "Meta", location: "New York, NY", category: "Finance", type: "Full-time", salary: "$95,000 - $115,000", description: "Help our product teams make data-driven decisions. You will analyze user engagement data, write complex SQL queries, and present visual dashboards to stakeholders.", requirements: "Strong SQL & Python skills\nExperience with Tableau or PowerBI\nDegree in Statistics, Math, or Economics", createdAt: "2026-06-07 10:40:00" },
    { id: 4, recruiterId: 5, title: "Product Manager", company: "Meta", location: "Menlo Park, CA", category: "Marketing", type: "Full-time", salary: "$160,000 - $190,000", description: "Lead the roadmap definition and execution for Meta Ads Manager. Work closely with design, engineering, and data science to build tools that help millions of small businesses grow.", requirements: "4+ years Product Management experience\nExperience in AdTech is a plus\nStrong product sense and communication skills", createdAt: "2026-06-07 10:45:00" }
];

const DEFAULT_RESUMES = [
    { id: 1, seekerId: 2, fileName: "john_doe_resume.pdf", filePath: "uploads/resumes/john_doe_resume.pdf", uploadedAt: "2026-06-07 10:25:00" },
    { id: 2, seekerId: 3, fileName: "jane_smith_cv.docx", filePath: "uploads/resumes/jane_smith_cv.docx", uploadedAt: "2026-06-07 10:28:00" }
];

const DEFAULT_APPLICATIONS = [
    { id: 1, jobId: 1, seekerId: 2, resumeId: 1, status: "Shortlisted", coverLetter: "I am a highly motivated Java Developer with 6 years of experience building web applications. I would love to join Google.", appliedAt: "2026-06-07 10:32:00" },
    { id: 2, jobId: 3, seekerId: 2, resumeId: 1, status: "Pending", coverLetter: "Interested in data analytics role. I have extensive experience with Python and MySQL.", appliedAt: "2026-06-07 10:42:00" },
    { id: 3, jobId: 2, seekerId: 3, resumeId: 2, status: "Pending", coverLetter: "Hi, I am a frontend developer specializing in responsive design. Here is my resume for the React role.", appliedAt: "2026-06-07 10:48:00" }
];

// ============================================================================
// 2. State Management (LocalStorage Wrappers)
// ============================================================================
class Database {
    static init() {
        if (!localStorage.getItem("jp_users")) {
            localStorage.setItem("jp_users", JSON.stringify(DEFAULT_USERS));
            localStorage.setItem("jp_jobs", JSON.stringify(DEFAULT_JOBS));
            localStorage.setItem("jp_resumes", JSON.stringify(DEFAULT_RESUMES));
            localStorage.setItem("jp_applications", JSON.stringify(DEFAULT_APPLICATIONS));
        }
    }

    static get(table) {
        return JSON.parse(localStorage.getItem(`jp_${table}`) || "[]");
    }

    static save(table, data) {
        localStorage.setItem(`jp_${table}`, JSON.stringify(data));
        // Force refresh DB Monitor UI if open
        DBMonitor.updateUI();
    }
}

// Session State
let currentUser = JSON.parse(sessionStorage.getItem("jp_current_user") || "null");

// Initialize Database
Database.init();

// ============================================================================
// 3. Selectors / Elements
// ============================================================================
const screens = {
    welcome: document.getElementById("screen-welcome"),
    jobs: document.getElementById("screen-jobs"),
    auth: document.getElementById("screen-auth"),
    seekerDash: document.getElementById("screen-seeker-dash"),
    recruiterDash: document.getElementById("screen-recruiter-dash"),
    adminDash: document.getElementById("screen-admin-dash")
};

const nav = {
    logo: document.getElementById("nav-logo"),
    jobs: document.getElementById("nav-jobs"),
    dashboard: document.getElementById("nav-dashboard"),
    dbViewer: document.getElementById("nav-db-viewer"),
    authContainer: document.getElementById("nav-auth-container"),
    userContainer: document.getElementById("nav-user-container"),
    username: document.getElementById("nav-username"),
    login: document.getElementById("nav-login"),
    register: document.getElementById("nav-register"),
    logout: document.getElementById("nav-logout")
};

// ============================================================================
// 4. Utility Functions (Notifications, Dates, Helpers)
// ============================================================================
function showToast(message, type = "info") {
    const container = document.getElementById("toast-container");
    const toast = document.createElement("div");
    toast.className = `toast toast-${type}`;
    
    let iconClass = "fa-circle-info";
    if (type === "success") iconClass = "fa-circle-check";
    if (type === "warning") iconClass = "fa-circle-exclamation";
    if (type === "danger") iconClass = "fa-triangle-exclamation";

    toast.innerHTML = `
        <i class="fa-solid ${iconClass} toast-icon-${type}"></i>
        <span class="toast-message">${message}</span>
    `;
    container.appendChild(toast);
    
    // Auto-remove after 4 seconds
    setTimeout(() => {
        toast.style.animation = "toastSlideIn 0.3s reverse ease-in forwards";
        setTimeout(() => toast.remove(), 300);
    }, 4000);
}

function getFormattedDate() {
    const now = new Date();
    const year = now.getFullYear();
    const month = String(now.getMonth() + 1).padStart(2, "0");
    const day = String(now.getDate()).padStart(2, "0");
    const hours = String(now.getHours()).padStart(2, "0");
    const minutes = String(now.getMinutes()).padStart(2, "0");
    const seconds = String(now.getSeconds()).padStart(2, "0");
    return `${year}-${month}-${day} ${hours}:${minutes}:${seconds}`;
}

// Switch Screens
function showScreen(screenKey) {
    // Deactivate all screens
    Object.values(screens).forEach(screen => screen.classList.remove("active"));
    // Deactivate nav links
    nav.jobs.classList.remove("active");
    nav.dashboard.classList.remove("active");
    
    // Activate requested screen
    if (screens[screenKey]) {
        screens[screenKey].classList.add("active");
        
        // Highlight active nav links
        if (screenKey === "welcome" || screenKey === "jobs") {
            nav.jobs.classList.add("active");
        } else if (screenKey.includes("Dash")) {
            nav.dashboard.classList.add("active");
        }
    }
    
    // Scroll to top
    window.scrollTo({ top: 0, behavior: "smooth" });
}

// Update Global Stats Shown on Welcome screen
function updatePortalStats() {
    const users = Database.get("users");
    const jobs = Database.get("jobs");
    const applications = Database.get("applications");
    
    const seekersCount = users.filter(u => u.role === "seeker").length;
    const recruitersCount = users.filter(u => u.role === "recruiter").length;
    const jobsCount = jobs.length;
    const applicationsCount = applications.length;

    const elSeekers = document.getElementById("stat-seekers");
    const elRecruiters = document.getElementById("stat-recruiters");
    const elJobs = document.getElementById("stat-jobs");
    const elApplications = document.getElementById("stat-applications");

    if (elSeekers) elSeekers.innerText = seekersCount.toLocaleString();
    if (elRecruiters) elRecruiters.innerText = recruitersCount.toLocaleString();
    if (elJobs) elJobs.innerText = jobsCount.toLocaleString();
    if (elApplications) elApplications.innerText = applicationsCount.toLocaleString();
}

// ============================================================================
// 5. Auth Controller
// ============================================================================
function updateSessionNavbar() {
    if (currentUser) {
        nav.authContainer.classList.add("hidden");
        nav.userContainer.classList.remove("hidden");
        nav.dashboard.classList.remove("hidden");
        nav.username.innerText = currentUser.fullName;
    } else {
        nav.authContainer.classList.remove("hidden");
        nav.userContainer.classList.add("hidden");
        nav.dashboard.classList.add("hidden");
    }
}

function handleLogin(username, password) {
    const users = Database.get("users");
    const user = users.find(u => u.username === username && u.password === password);

    if (user) {
        currentUser = user;
        sessionStorage.setItem("jp_current_user", JSON.stringify(currentUser));
        updateSessionNavbar();
        showToast(`Signed in successfully as ${user.fullName}!`, "success");
        
        // Redirect to appropriate dashboard
        redirectToDashboard();
    } else {
        showToast("Invalid username or password credentials.", "danger");
    }
}

function handleLogout() {
    currentUser = null;
    sessionStorage.removeItem("jp_current_user");
    updateSessionNavbar();
    showToast("Signed out from account session.", "info");
    showScreen("welcome");
}

function handleRegister(fullName, email, phone, role, username, password, company, designation) {
    const users = Database.get("users");
    
    // Check constraints
    if (users.some(u => u.username === username)) {
        showToast("Registration failed: Username already exists.", "danger");
        return;
    }
    if (users.some(u => u.email === email)) {
        showToast("Registration failed: Email address already registered.", "danger");
        return;
    }

    const newUser = {
        id: users.length > 0 ? Math.max(...users.map(u => u.id)) + 1 : 1,
        username,
        password,
        email,
        role,
        fullName,
        phone: phone || null,
        companyName: role === "recruiter" ? company : null,
        designation: role === "recruiter" ? designation : null,
        createdAt: getFormattedDate()
    };

    users.push(newUser);
    Database.save("users", users);
    showToast("Account created successfully! Please log in.", "success");
    
    // Switch auth tab to Login and prefill
    document.getElementById("tab-login-btn").click();
    document.getElementById("login-username").value = username;
    document.getElementById("login-password").value = password;
}

function redirectToDashboard() {
    if (!currentUser) return;
    
    if (currentUser.role === "seeker") {
        renderSeekerDashboard();
        showScreen("seekerDash");
    } else if (currentUser.role === "recruiter") {
        renderRecruiterDashboard();
        showScreen("recruiterDash");
    } else if (currentUser.role === "admin") {
        renderAdminDashboard();
        showScreen("adminDash");
    }
}

// Setup Auth Tabs switching
document.getElementById("tab-login-btn").addEventListener("click", () => {
    document.getElementById("tab-login-btn").classList.add("active");
    document.getElementById("tab-register-btn").classList.remove("active");
    document.getElementById("form-login").classList.add("active");
    document.getElementById("form-register").classList.remove("active");
});

document.getElementById("tab-register-btn").addEventListener("click", () => {
    document.getElementById("tab-register-btn").classList.add("active");
    document.getElementById("tab-login-btn").classList.remove("active");
    document.getElementById("form-register").classList.add("active");
    document.getElementById("form-login").classList.remove("active");
});

document.getElementById("reg-role").addEventListener("change", (e) => {
    const recruiterFields = document.getElementById("reg-recruiter-fields");
    const companyInput = document.getElementById("reg-company");
    const designationInput = document.getElementById("reg-designation");

    if (e.target.value === "recruiter") {
        recruiterFields.classList.remove("hidden");
        companyInput.required = true;
        designationInput.required = true;
    } else {
        recruiterFields.classList.add("hidden");
        companyInput.required = false;
        designationInput.required = false;
    }
});

// Auth form submissions
document.getElementById("form-login").addEventListener("submit", (e) => {
    e.preventDefault();
    const userVal = document.getElementById("login-username").value.trim();
    const passVal = document.getElementById("login-password").value;
    handleLogin(userVal, passVal);
});

document.getElementById("form-register").addEventListener("submit", (e) => {
    e.preventDefault();
    const fullName = document.getElementById("reg-fullname").value.trim();
    const email = document.getElementById("reg-email").value.trim();
    const phone = document.getElementById("reg-phone").value.trim();
    const role = document.getElementById("reg-role").value;
    const username = document.getElementById("reg-username").value.trim();
    const password = document.getElementById("reg-password").value;
    
    const company = document.getElementById("reg-company").value.trim();
    const designation = document.getElementById("reg-designation").value.trim();

    handleRegister(fullName, email, phone, role, username, password, company, designation);
});

// Quick demo buttons click
document.querySelectorAll(".quick-acc-btn").forEach(btn => {
    btn.addEventListener("click", (e) => {
        const username = btn.getAttribute("data-user");
        const password = btn.getAttribute("data-pass");
        document.getElementById("login-username").value = username;
        document.getElementById("login-password").value = password;
        handleLogin(username, password);
    });
});

// ============================================================================
// 6. Jobs listings Controller
// ============================================================================
function renderJobListings() {
    const jobs = Database.get("jobs");
    const keyword = document.getElementById("filter-keyword").value.toLowerCase().trim();
    const location = document.getElementById("filter-location").value.toLowerCase().trim();
    const category = document.getElementById("filter-category").value;
    const type = document.getElementById("filter-type").value;
    const container = document.getElementById("jobs-container");
    
    container.innerHTML = "";

    // Filter jobs
    const filteredJobs = jobs.filter(job => {
        const matchKeyword = !keyword || 
            job.title.toLowerCase().includes(keyword) || 
            job.company.toLowerCase().includes(keyword) || 
            job.description.toLowerCase().includes(keyword);

        const matchLocation = !location || job.location.toLowerCase().includes(location);
        const matchCategory = category === "All" || job.category === category;
        const matchType = type === "All" || job.type === type;

        return matchKeyword && matchLocation && matchCategory && matchType;
    });

    if (filteredJobs.length === 0) {
        container.innerHTML = `
            <div style="grid-column: 1/-1; text-align: center; padding: 4rem 0; color: var(--text-muted);">
                <i class="fa-regular fa-folder-open" style="font-size: 3rem; margin-bottom: 1rem; color: var(--primary);"></i>
                <p style="font-size: 1.1rem;">No matching job listings found.</p>
                <p style="font-size: 0.85rem; margin-top: 0.25rem;">Try adjusting filters or search query terms.</p>
            </div>
        `;
        return;
    }

    filteredJobs.forEach(job => {
        const card = document.createElement("div");
        card.className = "job-card-wrapper";
        
        let applyButtonHtml = "";
        if (!currentUser) {
            applyButtonHtml = `<button class="btn-primary btn-apply" data-id="${job.id}">Login to Apply</button>`;
        } else if (currentUser.role === "seeker") {
            const apps = Database.get("applications");
            const alreadyApplied = apps.some(a => a.jobId === job.id && a.seekerId === currentUser.id);
            if (alreadyApplied) {
                applyButtonHtml = `<button class="btn-secondary" disabled><i class="fa-solid fa-circle-check" style="color: var(--success);"></i> Applied</button>`;
            } else {
                applyButtonHtml = `<button class="btn-primary btn-apply" data-id="${job.id}">Apply Now</button>`;
            }
        } else {
            applyButtonHtml = `<span style="font-size: 0.85rem; color: var(--text-muted); font-weight: 500;"><i class="fa-solid fa-circle-dot" style="color: var(--success);"></i> Listing Active</span>`;
        }

        card.innerHTML = `
            <div class="job-card-header">
                <span class="job-card-company">${job.company}</span>
                <span class="job-pill job-pill-category">${job.category}</span>
            </div>
            <h3 class="job-card-title">${job.title}</h3>
            <div class="job-card-pills">
                <span class="job-pill"><i class="fa-solid fa-location-dot"></i> ${job.location}</span>
                <span class="job-pill"><i class="fa-solid fa-clock"></i> ${job.type}</span>
            </div>
            <p class="job-card-body">${job.description.length > 130 ? job.description.substring(0, 130) + "..." : job.description}</p>
            <div class="job-card-footer">
                <span class="job-card-salary">${job.salary}</span>
                ${applyButtonHtml}
            </div>
        `;

        // Bind Apply Action
        const btnApply = card.querySelector(".btn-apply");
        if (btnApply) {
            btnApply.addEventListener("click", () => {
                if (!currentUser) {
                    showToast("You must log in to submit a job application.", "warning");
                    showScreen("auth");
                } else {
                    openApplyModal(job);
                }
            });
        }

        container.appendChild(card);
    });
}

// Live Filtering Events
document.getElementById("filter-keyword").addEventListener("input", renderJobListings);
document.getElementById("filter-location").addEventListener("input", renderJobListings);
document.getElementById("filter-category").addEventListener("change", renderJobListings);
document.getElementById("filter-type").addEventListener("change", renderJobListings);

document.getElementById("filter-reset-btn").addEventListener("click", () => {
    document.getElementById("filter-keyword").value = "";
    document.getElementById("filter-location").value = "";
    document.getElementById("filter-category").value = "All";
    document.getElementById("filter-type").value = "All";
    renderJobListings();
});

// Welcome search redirection
document.getElementById("welcome-search-btn").addEventListener("click", () => {
    const query = document.getElementById("welcome-search").value;
    document.getElementById("filter-keyword").value = query;
    showScreen("jobs");
    renderJobListings();
});

document.getElementById("welcome-search").addEventListener("keypress", (e) => {
    if (e.key === "Enter") {
        document.getElementById("welcome-search-btn").click();
    }
});

// ============================================================================
// 7. Modals Controllers (Apply & Post Job)
// ============================================================================
const applyModal = {
    el: document.getElementById("apply-modal"),
    close: document.getElementById("apply-modal-close-btn"),
    company: document.getElementById("apply-modal-company"),
    title: document.getElementById("apply-modal-title"),
    jobId: document.getElementById("apply-modal-job-id"),
    resumeSelect: document.getElementById("apply-modal-resume-select"),
    coverLetter: document.getElementById("apply-modal-cover-letter"),
    form: document.getElementById("form-submit-application")
};

function openApplyModal(job) {
    applyModal.jobId.value = job.id;
    applyModal.company.innerText = job.company;
    applyModal.title.innerText = job.title;
    applyModal.coverLetter.value = "";
    
    // Load seeker resumes
    const resumes = Database.get("resumes").filter(r => r.seekerId === currentUser.id);
    applyModal.resumeSelect.innerHTML = "";

    if (resumes.length === 0) {
        applyModal.resumeSelect.innerHTML = `<option value="">-- No Uploaded Resumes --</option>`;
        applyModal.resumeSelect.required = false;
        applyModal.resumeSelect.disabled = true;
        showToast("Please upload a resume in your dashboard first to apply.", "warning");
    } else {
        resumes.forEach((res, index) => {
            const opt = document.createElement("option");
            opt.value = res.id;
            opt.innerText = `${res.fileName} (Uploaded: ${res.uploadedAt.split(" ")[0]})`;
            if (index === 0) opt.selected = true;
            applyModal.resumeSelect.appendChild(opt);
        });
        applyModal.resumeSelect.required = true;
        applyModal.resumeSelect.disabled = false;
    }

    applyModal.el.style.display = "block";
}

function closeApplyModal() {
    applyModal.el.style.display = "none";
}

applyModal.close.addEventListener("click", closeApplyModal);

applyModal.form.addEventListener("submit", (e) => {
    e.preventDefault();
    const jobId = parseInt(applyModal.jobId.value);
    const resumeId = applyModal.resumeSelect.value ? parseInt(applyModal.resumeSelect.value) : null;
    const coverLetter = applyModal.coverLetter.value.trim();

    if (!resumeId) {
        showToast("You must have an uploaded resume to submit applications.", "danger");
        return;
    }

    const applications = Database.get("applications");
    
    // Check if already applied (security failcheck)
    if (applications.some(a => a.jobId === jobId && a.seekerId === currentUser.id)) {
        showToast("You have already applied for this vacancy.", "warning");
        closeApplyModal();
        return;
    }

    const newApp = {
        id: applications.length > 0 ? Math.max(...applications.map(a => a.id)) + 1 : 1,
        jobId,
        seekerId: currentUser.id,
        resumeId,
        status: "Pending",
        coverLetter,
        appliedAt: getFormattedDate()
    };

    applications.push(newApp);
    Database.save("applications", applications);
    showToast("Application submitted successfully!", "success");
    
    closeApplyModal();
    renderJobListings();
    
    // Update Seeker Dashboard stats if they're on it
    if (screens.seekerDash.classList.contains("active")) {
        renderSeekerDashboard();
    }
});

// Recruiter Post Job Modal
const postJobModal = {
    el: document.getElementById("post-job-modal"),
    close: document.getElementById("post-job-close-btn"),
    form: document.getElementById("form-post-job")
};

function openPostJobModal() {
    if (!currentUser || currentUser.role !== "recruiter") return;
    postJobModal.form.reset();
    postJobModal.el.style.display = "block";
}

function closePostJobModal() {
    postJobModal.el.style.display = "none";
}

postJobModal.close.addEventListener("click", closePostJobModal);

postJobModal.form.addEventListener("submit", (e) => {
    e.preventDefault();
    const title = document.getElementById("post-job-title").value.trim();
    const location = document.getElementById("post-job-location").value.trim();
    const salary = document.getElementById("post-job-salary").value.trim();
    const category = document.getElementById("post-job-category").value;
    const type = document.getElementById("post-job-type").value;
    const description = document.getElementById("post-job-description").value.trim();
    const requirements = document.getElementById("post-job-requirements").value.trim();

    const jobs = Database.get("jobs");
    const newJob = {
        id: jobs.length > 0 ? Math.max(...jobs.map(j => j.id)) + 1 : 1,
        recruiterId: currentUser.id,
        title,
        company: currentUser.companyName,
        location,
        category,
        type,
        salary,
        description,
        requirements,
        createdAt: getFormattedDate()
    };

    jobs.push(newJob);
    Database.save("jobs", jobs);
    showToast("New job opening published successfully!", "success");
    
    closePostJobModal();
    renderRecruiterDashboard();
});

// Close modals when clicking outside
window.addEventListener("click", (e) => {
    if (e.target === applyModal.el) closeApplyModal();
    if (e.target === postJobModal.el) closePostJobModal();
});

// ============================================================================
// 8. Seeker Dashboard Renderer
// ============================================================================
function renderSeekerDashboard() {
    if (!currentUser || currentUser.role !== "seeker") return;
    
    document.getElementById("seeker-name").innerText = currentUser.fullName;

    // Load active resume details
    const resumes = Database.get("resumes");
    const activeResume = resumes.find(r => r.seekerId === currentUser.id);

    const activeBox = document.getElementById("seeker-active-resume");
    const noResumeBox = document.getElementById("seeker-no-resume");

    if (activeResume) {
        activeBox.classList.remove("hidden");
        noResumeBox.classList.add("hidden");
        document.getElementById("seeker-resume-filename").innerText = activeResume.fileName;
        document.getElementById("seeker-resume-date").innerText = `Uploaded: ${activeResume.uploadedAt}`;
    } else {
        activeBox.classList.add("hidden");
        noResumeBox.classList.remove("hidden");
    }

    // Load applications table
    const apps = Database.get("applications").filter(a => a.seekerId === currentUser.id);
    const jobs = Database.get("jobs");
    const tbody = document.getElementById("seeker-applications-tbody");
    
    tbody.innerHTML = "";

    if (apps.length === 0) {
        tbody.innerHTML = `
            <tr>
                <td colspan="5" style="text-align: center; color: var(--text-muted); padding: 3rem 0;">
                    <i class="fa-solid fa-chart-bar-skewed" style="font-size: 2rem; margin-bottom: 0.75rem; color: var(--primary);"></i>
                    <p>No job application entries filed yet.</p>
                </td>
            </tr>
        `;
        return;
    }

    apps.forEach(app => {
        const job = jobs.find(j => j.id === app.jobId) || { title: "Deleted Listing", company: "N/A" };
        const res = resumes.find(r => r.id === app.resumeId) || { fileName: "Vault File" };
        
        let statusClass = "badge-p-pending";
        if (app.status === "Shortlisted") statusClass = "badge-p-shortlisted";
        if (app.status === "Rejected") statusClass = "badge-p-rejected";

        const tr = document.createElement("tr");
        tr.innerHTML = `
            <td style="font-weight:600; color:var(--text-main);">${job.title}</td>
            <td>${job.company}</td>
            <td>${app.appliedAt}</td>
            <td style="font-size:0.85rem; color:var(--text-muted);"><i class="fa-regular fa-file-pdf"></i> ${res.fileName}</td>
            <td><span class="badge ${statusClass}">${app.status}</span></td>
        `;
        tbody.appendChild(tr);
    });
}

// Seeker Upload resume triggers
document.getElementById("upload-trigger-btn").addEventListener("click", () => {
    document.getElementById("resume-file-input").click();
});

document.getElementById("resume-file-input").addEventListener("change", (e) => {
    const file = e.target.files[0];
    if (!file) return;

    // Simulate upload delay with a beautiful notification
    showToast(`Uploading ${file.name}...`, "info");
    
    setTimeout(() => {
        const resumes = Database.get("resumes");
        
        // Remove existing resume for seeker (one active resume model)
        const filteredResumes = resumes.filter(r => r.seekerId !== currentUser.id);
        
        const newResume = {
            id: resumes.length > 0 ? Math.max(...resumes.map(r => r.id)) + 1 : 1,
            seekerId: currentUser.id,
            fileName: file.name,
            filePath: `uploads/resumes/${file.name}`,
            uploadedAt: getFormattedDate()
        };

        filteredResumes.push(newResume);
        Database.save("resumes", filteredResumes);
        showToast("Resume vault updated successfully!", "success");
        renderSeekerDashboard();
    }, 1200);
});

document.getElementById("seeker-browse-btn").addEventListener("click", () => {
    showScreen("jobs");
    renderJobListings();
});

// ============================================================================
// 9. Recruiter Dashboard Renderer
// ============================================================================
function renderRecruiterDashboard() {
    if (!currentUser || currentUser.role !== "recruiter") return;

    document.getElementById("recruiter-banner-name").innerText = currentUser.fullName;
    document.getElementById("recruiter-banner-details").innerText = `${currentUser.designation} at ${currentUser.companyName}`;

    const jobs = Database.get("jobs");
    const apps = Database.get("applications");
    const users = Database.get("users");
    const resumes = Database.get("resumes");

    // Recruiter's jobs
    const myJobs = jobs.filter(j => j.recruiterId === currentUser.id);
    const myJobIds = myJobs.map(j => j.id);

    // Candidates applying for recruiter's jobs
    const myApps = apps.filter(a => myJobIds.includes(a.jobId));

    // Update Tab Counters
    document.getElementById("rec-count-apps").innerText = myApps.length;
    document.getElementById("rec-count-jobs").innerText = myJobs.length;

    // Render Sub-tab 1: Applications Received
    const appsTbody = document.getElementById("recruiter-apps-tbody");
    appsTbody.innerHTML = "";

    if (myApps.length === 0) {
        appsTbody.innerHTML = `
            <tr>
                <td colspan="6" style="text-align: center; color: var(--text-muted); padding: 3rem 0;">
                    <i class="fa-regular fa-folder" style="font-size: 2rem; margin-bottom: 0.75rem; color: var(--primary);"></i>
                    <p>No candidate applications received yet.</p>
                </td>
            </tr>
        `;
    } else {
        myApps.forEach(app => {
            const seeker = users.find(u => u.id === app.seekerId) || { fullName: "Unknown Candidate" };
            const job = jobs.find(j => j.id === app.jobId) || { title: "Deleted Vacancy" };
            const resume = resumes.find(r => r.id === app.resumeId) || { fileName: "CV.pdf" };

            let statusClass = "badge-p-pending";
            if (app.status === "Shortlisted") statusClass = "badge-p-shortlisted";
            if (app.status === "Rejected") statusClass = "badge-p-rejected";

            const tr = document.createElement("tr");
            tr.innerHTML = `
                <td style="font-weight:600; color:var(--text-main);">${seeker.fullName}</td>
                <td>${job.title}</td>
                <td>${app.appliedAt}</td>
                <td>
                    <a href="#" class="view-resume-mock" style="color: var(--accent); text-decoration: none;" data-filename="${resume.fileName}">
                        <i class="fa-solid fa-file-pdf"></i> ${resume.fileName}
                    </a>
                </td>
                <td><span class="badge ${statusClass}">${app.status}</span></td>
                <td>
                    <button class="btn-primary btn-shortlist" data-id="${app.id}" style="padding:0.35rem 0.7rem; font-size:0.8rem; background:var(--success); box-shadow:none;"><i class="fa-solid fa-check"></i> Shortlist</button>
                    <button class="btn-secondary btn-reject" data-id="${app.id}" style="padding:0.35rem 0.7rem; font-size:0.8rem; color:var(--danger); border-color:rgba(239,68,68,0.25);"><i class="fa-solid fa-xmark"></i> Reject</button>
                </td>
            `;

            // Shortlist Action
            tr.querySelector(".btn-shortlist").addEventListener("click", () => {
                updateApplicationStatus(app.id, "Shortlisted");
            });

            // Reject Action
            tr.querySelector(".btn-reject").addEventListener("click", () => {
                updateApplicationStatus(app.id, "Rejected");
            });

            // Mock File View Action
            tr.querySelector(".view-resume-mock").addEventListener("click", (e) => {
                e.preventDefault();
                showToast(`Downloading CV mock file: ${resume.fileName}`, "info");
            });

            appsTbody.appendChild(tr);
        });
    }

    // Render Sub-tab 2: Active Listings
    const jobsTbody = document.getElementById("recruiter-jobs-tbody");
    jobsTbody.innerHTML = "";

    if (myJobs.length === 0) {
        jobsTbody.innerHTML = `
            <tr>
                <td colspan="7" style="text-align: center; color: var(--text-muted); padding: 3rem 0;">
                    <p>No active job vacancy listings posted by your company.</p>
                </td>
            </tr>
        `;
    } else {
        myJobs.forEach(job => {
            const tr = document.createElement("tr");
            tr.innerHTML = `
                <td style="font-weight:600; color:var(--text-main);">${job.title}</td>
                <td>${job.location}</td>
                <td><span class="job-pill">${job.category}</span></td>
                <td>${job.type}</td>
                <td>${job.salary}</td>
                <td>${job.createdAt.split(" ")[0]}</td>
                <td>
                    <button class="btn-secondary btn-delete-job" data-id="${job.id}" style="padding:0.35rem 0.7rem; font-size:0.8rem; color:var(--danger); border-color:rgba(239,68,68,0.25);"><i class="fa-regular fa-trash-can"></i> Delete</button>
                </td>
            `;

            tr.querySelector(".btn-delete-job").addEventListener("click", () => {
                if (confirm("Are you sure you want to delete this job listing? All corresponding candidate applications will be removed as well.")) {
                    deleteJobListing(job.id);
                }
            });

            jobsTbody.appendChild(tr);
        });
    }
}

function updateApplicationStatus(appId, status) {
    const apps = Database.get("applications");
    const appIndex = apps.findIndex(a => a.id === appId);
    
    if (appIndex !== -1) {
        apps[appIndex].status = status;
        Database.save("applications", apps);
        showToast(`Candidate application status updated to ${status}!`, "success");
        renderRecruiterDashboard();
    }
}

function deleteJobListing(jobId) {
    let jobs = Database.get("jobs");
    jobs = jobs.filter(j => j.id !== jobId);
    Database.save("jobs", jobs);

    // Cascade delete applications
    let apps = Database.get("applications");
    apps = apps.filter(a => a.jobId !== jobId);
    Database.save("applications", apps);

    showToast("Job opening removed from listings.", "warning");
    renderRecruiterDashboard();
}

// Setup Recruiter sub-tabs switching
const recTabs = {
    cands: document.getElementById("recruiter-sub-candidates"),
    jobs: document.getElementById("recruiter-sub-jobs"),
    btnCands: document.getElementById("rec-tab-candidates-btn"),
    btnJobs: document.getElementById("rec-tab-jobs-btn")
};

function switchRecTab(tabKey) {
    recTabs.cands.classList.remove("active");
    recTabs.jobs.classList.remove("active");
    recTabs.btnCands.classList.remove("active");
    recTabs.btnJobs.classList.remove("active");

    if (tabKey === "cands") {
        recTabs.cands.classList.add("active");
        recTabs.btnCands.classList.add("active");
    } else {
        recTabs.jobs.classList.add("active");
        recTabs.btnJobs.classList.add("active");
    }
}

recTabs.btnCands.addEventListener("click", () => switchRecTab("cands"));
recTabs.btnJobs.addEventListener("click", () => switchRecTab("jobs"));
document.getElementById("recruiter-post-trigger-btn").addEventListener("click", openPostJobModal);

// ============================================================================
// 10. Admin Dashboard Renderer
// ============================================================================
function renderAdminDashboard() {
    if (!currentUser || currentUser.role !== "admin") return;

    const users = Database.get("users");
    const jobs = Database.get("jobs");
    const apps = Database.get("applications");
    const resumes = Database.get("resumes");

    // Metrics
    document.getElementById("admin-stat-users").innerText = users.length;
    document.getElementById("admin-stat-jobs").innerText = jobs.length;
    document.getElementById("admin-stat-apps").innerText = apps.length;
    document.getElementById("admin-stat-resumes").innerText = resumes.length;

    // Render User Management Directory
    const usersTbody = document.getElementById("admin-users-tbody");
    usersTbody.innerHTML = "";

    users.forEach(u => {
        let roleBadgeClass = "badge-role-seeker";
        if (u.role === "recruiter") roleBadgeClass = "badge-role-recruiter";
        if (u.role === "admin") roleBadgeClass = "badge-role-admin";

        const tr = document.createElement("tr");
        tr.innerHTML = `
            <td style="font-weight:600; color:var(--text-main);">${u.fullName}</td>
            <td>${u.username}</td>
            <td>${u.email}</td>
            <td><span class="badge ${roleBadgeClass}">${u.role}</span></td>
            <td>${u.companyName || "-"}</td>
            <td>${u.createdAt.split(" ")[0]}</td>
            <td>
                ${u.role !== "admin" ? `
                    <button class="btn-secondary btn-delete-user" data-id="${u.id}" style="padding:0.35rem 0.7rem; font-size:0.8rem; color:var(--danger); border-color:rgba(239,68,68,0.25);"><i class="fa-regular fa-user-xmark"></i> Remove</button>
                ` : `<span style="font-size:0.8rem; color:var(--text-muted); font-weight:600;">System Protected</span>`}
            </td>
        `;

        const btnDel = tr.querySelector(".btn-delete-user");
        if (btnDel) {
            btnDel.addEventListener("click", () => {
                if (confirm(`Are you sure you want to remove user "${u.fullName}"? This will delete all of their listings, applications, and logs recursively.`)) {
                    deleteUserAccount(u.id);
                }
            });
        }
        usersTbody.appendChild(tr);
    });

    // Render Listings Management Directory
    const jobsTbody = document.getElementById("admin-jobs-tbody");
    jobsTbody.innerHTML = "";

    jobs.forEach(j => {
        const tr = document.createElement("tr");
        tr.innerHTML = `
            <td style="font-weight:600; color:var(--text-main);">${j.title}</td>
            <td>${j.company}</td>
            <td>${j.location}</td>
            <td><span class="job-pill">${j.category}</span></td>
            <td>${j.type}</td>
            <td>${j.salary}</td>
            <td>
                <button class="btn-secondary btn-admin-delete-job" data-id="${j.id}" style="padding:0.35rem 0.7rem; font-size:0.8rem; color:var(--danger); border-color:rgba(239,68,68,0.25);"><i class="fa-solid fa-ban"></i> Delete</button>
            </td>
        `;

        tr.querySelector(".btn-admin-delete-job").addEventListener("click", () => {
            if (confirm("Are you sure you want to remove this job opening? This listing will be taken offline immediately.")) {
                // Same logic as recruiter deleting job
                let allJobs = Database.get("jobs");
                allJobs = allJobs.filter(item => item.id !== j.id);
                Database.save("jobs", allJobs);

                let allApps = Database.get("applications");
                allApps = allApps.filter(a => a.jobId !== j.id);
                Database.save("applications", allApps);

                showToast("Listing removed successfully.", "warning");
                renderAdminDashboard();
            }
        });
        jobsTbody.appendChild(tr);
    });
}

function deleteUserAccount(userId) {
    let users = Database.get("users");
    users = users.filter(u => u.id !== userId);
    Database.save("users", users);

    // Cascade deleted user data
    let jobs = Database.get("jobs").filter(j => j.recruiterId !== userId);
    Database.save("jobs", jobs);

    let resumes = Database.get("resumes").filter(r => r.seekerId !== userId);
    Database.save("resumes", resumes);

    // Filter application cascades
    const remainingJobIds = jobs.map(j => j.id);
    let apps = Database.get("applications").filter(a => 
        a.seekerId !== userId && remainingJobIds.includes(a.jobId)
    );
    Database.save("applications", apps);

    showToast("User account deleted successfully.", "warning");
    renderAdminDashboard();
}

// Setup Admin sub-tab toggling
const adminTabs = {
    users: document.getElementById("admin-sub-users"),
    jobs: document.getElementById("admin-sub-jobs"),
    btnUsers: document.getElementById("admin-tab-users-btn"),
    btnJobs: document.getElementById("admin-tab-jobs-btn")
};

function switchAdminTab(tabKey) {
    adminTabs.users.classList.remove("active");
    adminTabs.jobs.classList.remove("active");
    adminTabs.btnUsers.classList.remove("active");
    adminTabs.btnJobs.classList.remove("active");

    if (tabKey === "users") {
        adminTabs.users.classList.add("active");
        adminTabs.btnUsers.classList.add("active");
    } else {
        adminTabs.jobs.classList.add("active");
        adminTabs.btnJobs.classList.add("active");
    }
}

adminTabs.btnUsers.addEventListener("click", () => switchAdminTab("users"));
adminTabs.btnJobs.addEventListener("click", () => switchAdminTab("jobs"));

// ============================================================================
// 11. Database Live Monitor
// ============================================================================
class DBMonitor {
    static activeTable = "users";
    static drawer = document.getElementById("db-monitor-drawer");
    static codeViewer = document.getElementById("db-table-code");

    static init() {
        // Bind open click
        nav.dbViewer.addEventListener("click", (e) => {
            e.preventDefault();
            this.open();
        });

        // Bind close click
        document.getElementById("db-close-btn").addEventListener("click", () => {
            this.close();
        });

        // Bind tab switching
        document.querySelectorAll(".drawer-tab").forEach(tab => {
            tab.addEventListener("click", (e) => {
                document.querySelectorAll(".drawer-tab").forEach(t => t.classList.remove("active"));
                tab.classList.add("active");
                this.activeTable = tab.getAttribute("data-table");
                this.updateUI();
            });
        });
    }

    static open() {
        this.drawer.classList.add("open");
        this.updateUI();
    }

    static close() {
        this.drawer.classList.remove("open");
    }

    static updateUI() {
        if (!this.drawer.classList.contains("open")) return;
        
        const data = Database.get(this.activeTable);
        
        if (data.length === 0) {
            this.codeViewer.innerText = `/* TABLE '${this.activeTable}' IS CURRENTLY EMPTY */\n[]`;
            return;
        }

        // Format as SQL/JSON view
        let codeStr = `/* MySQL Table: jp_${this.activeTable} */\n`;
        codeStr += JSON.stringify(data, null, 2);
        this.codeViewer.innerText = codeStr;
    }
}

DBMonitor.init();

// ============================================================================
// 12. Main Setup & Routing
// ============================================================================
// Logo click welcome redirect
nav.logo.addEventListener("click", (e) => {
    e.preventDefault();
    showScreen("welcome");
});

// Jobs click search screen redirect
nav.jobs.addEventListener("click", (e) => {
    e.preventDefault();
    showScreen("jobs");
    renderJobListings();
});

// Login button redirects to auth page login tab
nav.login.addEventListener("click", (e) => {
    e.preventDefault();
    showScreen("auth");
    document.getElementById("tab-login-btn").click();
});

// Register button redirects to auth page register tab
nav.register.addEventListener("click", (e) => {
    e.preventDefault();
    showScreen("auth");
    document.getElementById("tab-register-btn").click();
});

// Logout triggers standard logout method
nav.logout.addEventListener("click", (e) => {
    e.preventDefault();
    handleLogout();
});

// Nav Dashboard click redirects to role dashboard
nav.dashboard.addEventListener("click", (e) => {
    e.preventDefault();
    redirectToDashboard();
});

// Run Initial Renderings
updateSessionNavbar();
updatePortalStats();
renderJobListings();

// Handle active session on refresh
if (currentUser) {
    redirectToDashboard();
} else {
    showScreen("welcome");
}
