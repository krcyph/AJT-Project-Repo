<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (session == null || session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    String username = (String) session.getAttribute("username");
    String email = (String) session.getAttribute("email");

    // Get statistics from request attributes
    Long totalReports = (Long) request.getAttribute("totalReports");
    Long phishingCount = (Long) request.getAttribute("phishingCount");
    Long safeCount = (Long) request.getAttribute("safeCount");

    // Default to 0 if null
    totalReports = totalReports != null ? totalReports : 0L;
    phishingCount = phishingCount != null ? phishingCount : 0L;
    safeCount = safeCount != null ? safeCount : 0L;
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>User Dashboard - PhishGuard</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Inter', 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background: #f8f9fc; }
        .navbar { background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%); color: white; padding: 18px 40px; display: flex; justify-content: space-between; align-items: center; box-shadow: 0 4px 20px rgba(30, 64, 175, 0.15); }
        .navbar h1 { font-size: 1.4em; font-weight: 600; letter-spacing: -0.5px; }
        .navbar .nav-items { display: flex; align-items: center; gap: 12px; }
        .nav-btn { color: white; text-decoration: none; padding: 10px 18px; background: rgba(255,255,255,0.15); border-radius: 8px; font-size: 0.9em; font-weight: 500; transition: all 0.3s ease; border: none; cursor: pointer; }
        .nav-btn:hover { background: rgba(255,255,255,0.25); transform: translateY(-2px); }
        .dropdown { position: relative; display: inline-block; }
        .dropdown-toggle { color: white; text-decoration: none; padding: 10px 18px; background: rgba(255,255,255,0.15); border-radius: 8px; cursor: pointer; display: flex; align-items: center; gap: 8px; border: none; font-size: 0.9em; font-weight: 500; transition: all 0.3s ease; }
        .dropdown-toggle:hover { background: rgba(255,255,255,0.25); transform: translateY(-2px); }
        .dropdown-content { display: none; position: absolute; background-color: white; min-width: 180px; box-shadow: 0 10px 40px rgba(0,0,0,0.15); border-radius: 10px; z-index: 1; right: 0; top: 100%; margin-top: 2px; overflow: hidden; border: 1px solid #e5e7eb; }
        .dropdown-content a { color: #1f2937; padding: 14px 18px; text-decoration: none; display: flex; align-items: center; gap: 8px; transition: all 0.2s ease; font-size: 0.9em; }
        .dropdown-content a:hover { background-color: #f3f4f6; color: #3b82f6; }
        .dropdown:hover .dropdown-content { display: block; }
        .profile-info { font-size: 0.9em; display: flex; align-items: center; gap: 6px; }
        .container { max-width: 1200px; margin: 40px auto; padding: 0 30px; }
        .welcome-section { padding: 20px 0; margin-bottom: 30px; }
        .welcome-section h2 { color: #1e293b; font-size: 1.5em; font-weight: 400; }
        .dashboard-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 15px; margin-bottom: 30px; }
        .stat-card { background: white; padding: 20px; border-radius: 12px; box-shadow: 0 2px 8px rgba(0,0,0,0.05); border: 1px solid #e5e7eb; transition: all 0.3s ease; }
        .stat-card:hover { transform: translateY(-2px); box-shadow: 0 4px 16px rgba(59, 130, 246, 0.1); border-color: #3b82f6; }
        .stat-top { display: flex; align-items: center; gap: 15px; margin-bottom: 10px; }
        .stat-icon { font-size: 2em; }
        .stat-value { font-size: 1.8em; font-weight: 700; color: #1e293b; }
        .stat-label { color: #64748b; font-size: 0.85em; font-weight: 500; }
        .stat-card.total { border-left: 4px solid #3b82f6; }
        .stat-card.danger { border-left: 4px solid #ef4444; }
        .stat-card.safe { border-left: 4px solid #10b981; }
        .form-container { background: white; padding: 35px 40px; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); border: 1px solid #e5e7eb; }
        .form-container h3 { color: #1e293b; margin-bottom: 10px; font-size: 1.5em; font-weight: 600; }
        .form-container p { color: #64748b; margin-bottom: 25px; line-height: 1.6; font-size: 0.95em; }
        .form-group { margin-bottom: 24px; }
        .form-group label { display: block; color: #1e293b; font-weight: 600; margin-bottom: 8px; font-size: 0.95em; }
        .form-group input, .form-group textarea { width: 100%; padding: 12px 14px; border: 2px solid #e5e7eb; border-radius: 10px; font-size: 0.95em; font-family: inherit; transition: all 0.3s ease; background: #f9fafb; }
        .form-group input:focus, .form-group textarea:focus { outline: none; border-color: #3b82f6; background: white; box-shadow: 0 0 0 4px rgba(59, 130, 246, 0.1); }
        .form-group textarea { resize: vertical; min-height: 100px; }
        .form-group small { display: block; color: #64748b; margin-top: 5px; font-size: 0.85em; }
        .error-message { background: #fef2f2; border-left: 4px solid #ef4444; color: #991b1b; padding: 12px 16px; border-radius: 8px; margin-bottom: 20px; font-size: 0.9em; }
        .btn { padding: 12px 28px; background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%); color: white; border: none; border-radius: 10px; font-size: 1em; font-weight: 600; cursor: pointer; transition: all 0.3s ease; }
        .btn:hover { transform: translateY(-2px); box-shadow: 0 8px 25px rgba(59, 130, 246, 0.3); }
        .btn-secondary { background: linear-gradient(135deg, #475569 0%, #64748b 100%); margin-left: 10px; text-decoration: none; display: inline-block; }
        .btn-secondary:hover { box-shadow: 0 8px 25px rgba(71, 85, 105, 0.3); }
        @media (max-width: 768px) {
            .navbar { flex-direction: column; gap: 15px; padding: 15px 20px; }
            .container { padding: 0 15px; }
            .dashboard-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
    <nav class="navbar">
        <h1>🛡️ PhishGuard - User Dashboard</h1>
        <div class="nav-items">
            <a href="<%= request.getContextPath() %>/user/dashboard" class="nav-btn">🏠 Dashboard</a>
            <a href="<%= request.getContextPath() %>/user/my-reports" class="nav-btn">📊 My Reports</a>
            <a href="<%= request.getContextPath() %>/awareness" class="nav-btn">📚 Learn About Phishing</a>
            <div class="dropdown">
                <button class="dropdown-toggle">
                    <span class="profile-info">👤 <%= username %></span> ▾
                </button>
                <div class="dropdown-content">
                    <a href="<%= request.getContextPath() %>/logout">🚪 Logout</a>
                </div>
            </div>
        </div>
    </nav>

    <div class="container">
        <div class="welcome-section">
            <h2>Welcome, <%= username %></h2>
        </div>

        <div class="dashboard-grid">
            <div class="stat-card total">
                <div class="stat-top">
                    <div class="stat-icon">📊</div>
                    <div class="stat-value"><%= totalReports %></div>
                </div>
                <div class="stat-label">Total Reports Submitted</div>
            </div>
            <div class="stat-card danger">
                <div class="stat-top">
                    <div class="stat-icon">⚠️</div>
                    <div class="stat-value"><%= phishingCount %></div>
                </div>
                <div class="stat-label">Phishing URLs Detected</div>
            </div>
            <div class="stat-card safe">
                <div class="stat-top">
                    <div class="stat-icon">✅</div>
                    <div class="stat-value"><%= safeCount %></div>
                </div>
                <div class="stat-label">Safe URLs</div>
            </div>
        </div>

        <div class="form-container">
            <h3>🔍 Submit Suspicious URL</h3>
            <p>Found a suspicious link? Submit it here for analysis. Our system will check it against multiple phishing indicators.</p>

            <% if (request.getAttribute("error") != null) { %>
                <div class="error-message">
                    <%= request.getAttribute("error") %>
                </div>
            <% } %>

            <form action="<%= request.getContextPath() %>/user/submit-report" method="post">
                <div class="form-group">
                    <label for="url">Suspicious URL *</label>
                    <input type="url" id="url" name="url" required
                           placeholder="https://example.com/suspicious-link"
                           pattern="https?://.+"
                           title="Please enter a valid URL starting with http:// or https://">
                    <small>Enter the complete URL including http:// or https://</small>
                </div>

                <div class="form-group">
                    <label for="note">Additional Notes (Optional)</label>
                    <textarea id="note" name="note"
                              placeholder="Where did you find this link? Why do you think it's suspicious?"></textarea>
                    <small>Provide context to help us better understand the threat</small>
                </div>

                <div>
                    <button type="submit" class="btn">🔍 Analyze URL</button>
                </div>
            </form>
        </div>
    </div>
</body>
</html>

