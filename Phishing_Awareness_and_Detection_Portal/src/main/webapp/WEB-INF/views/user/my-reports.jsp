<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.phishguard.model.Report" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%
    if (session == null || session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    String username = (String) session.getAttribute("username");
    List<Report> reports = (List<Report>) request.getAttribute("reports");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Reports - PhishGuard</title>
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
        .header { background: white; padding: 35px 40px; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); margin-bottom: 25px; border-left: 5px solid #3b82f6; }
        .header h2 { color: #1e293b; margin-bottom: 10px; font-size: 1.8em; font-weight: 600; }
        .header p { color: #64748b; font-size: 0.95em; }
        .reports-grid { display: grid; gap: 18px; }
        .report-card { background: white; padding: 30px; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); border: 1px solid #e5e7eb; transition: all 0.3s ease; position: relative; }
        .report-card:hover { transform: translateY(-4px); box-shadow: 0 8px 24px rgba(59, 130, 246, 0.12); border-color: #3b82f6; }
        .report-header { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 20px; gap: 15px; }
        .status-badge-container { display: flex; align-items: center; gap: 10px; }
        .shield-icon { font-size: 1.5em; }
        .badge { padding: 8px 18px; border-radius: 8px; color: white; font-size: 0.9em; font-weight: 700; text-transform: capitalize; letter-spacing: 0.3px; display: inline-block; }
        .badge-safe { background: #10b981; }
        .badge-suspicious { background: #f59e0b; display: flex; align-items: center; gap: 6px; }
        .badge-phishing { background: #ef4444; }
        .score-display { display: flex; align-items: center; gap: 10px; }
        .score-text { font-size: 1.1em; font-weight: 600; color: #1e293b; }
        .report-url { background: #f8f9fc; padding: 16px; border-radius: 10px; word-break: break-all; margin: 16px 0; font-family: 'Consolas', 'Courier New', monospace; font-size: 0.95em; color: #1e293b; border: 1px solid #e5e7eb; line-height: 1.5; }
        .report-footer { display: flex; justify-content: space-between; align-items: center; margin-top: 18px; padding-top: 18px; border-top: 1px solid #f1f5f9; color: #64748b; font-size: 0.9em; }
        .report-date { color: #94a3b8; font-size: 0.9em; }
        .empty-state { text-align: center; padding: 70px 20px; color: #94a3b8; background: white; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); }
        .empty-state-icon { font-size: 4.5em; margin-bottom: 20px; }
        .empty-state h3 { color: #475569; margin-bottom: 10px; font-size: 1.5em; }
        .btn { padding: 14px 28px; background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%); color: white; text-decoration: none; border-radius: 10px; display: inline-block; font-weight: 600; margin-top: 15px; transition: all 0.3s ease; }
        .btn:hover { transform: translateY(-2px); box-shadow: 0 8px 25px rgba(59, 130, 246, 0.3); }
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
        <div class="header">
            <h2>📊 Your Submitted Reports</h2>
            <p>View all URLs you've submitted for analysis</p>
        </div>

        <% if (reports == null || reports.isEmpty()) { %>
            <div class="empty-state">
                <div class="empty-state-icon">📭</div>
                <h3>No Reports Yet</h3>
                <p>You haven't submitted any URLs for analysis</p>
                <br>
                <a href="<%= request.getContextPath() %>/user/submit-report" class="btn">Submit Your First Report</a>
            </div>
        <% } else { %>
            <div class="reports-grid">
                <%
                    DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern("MMM d, yyyy 'at' hh:mm a");
                    for (Report report : reports) {
                        String badgeClass = "badge-safe";
                        String shieldIcon = "🛡️";
                        String badgeText = "Safe";

                        if ("PHISHING".equals(report.getLabel())) {
                            badgeClass = "badge-phishing";
                            shieldIcon = "🛡️";
                            badgeText = "Phishing";
                        } else if ("SUSPICIOUS".equals(report.getLabel())) {
                            badgeClass = "badge-suspicious";
                            shieldIcon = "⚠️";
                            badgeText = "Suspicious";
                        }
                %>
                    <div class="report-card">
                        <div class="report-header">
                            <div class="status-badge-container">
                                <span class="shield-icon"><%= shieldIcon %></span>
                                <span class="badge <%= badgeClass %>"><%= badgeText %></span>
                            </div>
                            <div class="score-display">
                                <span class="score-text">Score: <%= report.getScore() %>/100</span>
                            </div>
                        </div>

                        <div class="report-url"><%= report.getUrl() %></div>

                        <% if (report.getNote() != null && !report.getNote().trim().isEmpty()) { %>
                            <p style="color: #64748b; margin: 14px 0 0 0; font-size: 0.95em; line-height: 1.6;">
                                <strong style="color: #475569;">Note:</strong> <%= report.getNote() %>
                            </p>
                        <% } %>

                        <div class="report-footer">
                            <span class="report-date"><%= report.getCreatedAt().format(dateFormatter) %></span>
                            <span style="color: #3b82f6; font-weight: 600;">#<%= report.getReportId() %></span>
                        </div>
                    </div>
                <% } %>
            </div>
        <% } %>
    </div>
</body>
</html>

