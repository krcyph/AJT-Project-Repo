<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.phishguard.model.Report" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%
    if (session == null || session.getAttribute("userId") == null || !"ADMIN".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    String username = (String) session.getAttribute("username");
    List<Report> reports = (List<Report>) request.getAttribute("reports");
    Long totalReports = (Long) request.getAttribute("totalReports");
    Long phishingReports = (Long) request.getAttribute("phishingReports");
    Long pendingReports = (Long) request.getAttribute("pendingReports");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Admin - View Reports</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Inter', 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background: #f8f9fc; }
        .navbar { background: linear-gradient(135deg, #0f172a 0%, #1e293b 100%); color: white; padding: 18px 40px; display: flex; justify-content: space-between; align-items: center; box-shadow: 0 4px 20px rgba(15, 23, 42, 0.15); }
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
        .admin-badge { background: #fbbf24; color: #0f172a; padding: 3px 8px; border-radius: 6px; font-size: 0.75em; font-weight: 700; margin-left: 5px; }
        .container { max-width: 1400px; margin: 40px auto; padding: 0 30px; }
        .stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 20px; margin-bottom: 35px; }
        .stat-box { background: white; padding: 28px; border-radius: 14px; text-align: center; box-shadow: 0 2px 12px rgba(0,0,0,0.06); border: 1px solid #e5e7eb; transition: all 0.3s ease; }
        .stat-box:hover { transform: translateY(-4px); box-shadow: 0 8px 24px rgba(59, 130, 246, 0.15); border-color: #3b82f6; }
        .stat-number { font-size: 2.8em; background: linear-gradient(135deg, #1e40af, #3b82f6); -webkit-background-clip: text; -webkit-text-fill-color: transparent; font-weight: 700; }
        .stat-label { color: #64748b; margin-top: 8px; font-weight: 500; }
        .reports-table { background: white; border-radius: 16px; padding: 30px; box-shadow: 0 2px 12px rgba(0,0,0,0.06); border: 1px solid #e5e7eb; }
        .reports-table h2 { color: #1e293b; font-weight: 600; margin-bottom: 25px; }
        .reports-grid { display: grid; gap: 18px; }
        .report-card { background: #f8f9fc; padding: 25px; border-radius: 14px; border: 1px solid #e5e7eb; transition: all 0.3s ease; }
        .report-card:hover { transform: translateY(-4px); box-shadow: 0 8px 24px rgba(59, 130, 246, 0.12); border-color: #3b82f6; background: white; }
        .report-header { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 18px; gap: 15px; flex-wrap: wrap; }
        .status-badge-container { display: flex; align-items: center; gap: 10px; }
        .shield-icon { font-size: 1.5em; }
        .badge { padding: 8px 18px; border-radius: 8px; color: white; font-size: 0.9em; font-weight: 700; text-transform: capitalize; }
        .badge-safe { background: #10b981; }
        .badge-suspicious { background: #f59e0b; }
        .badge-phishing { background: #ef4444; }
        .score-display { display: flex; align-items: center; gap: 10px; }
        .score-text { font-size: 1.1em; font-weight: 600; color: #1e293b; }
        .report-url { background: white; padding: 16px; border-radius: 10px; word-break: break-all; margin: 14px 0; font-family: 'Consolas', 'Courier New', monospace; font-size: 0.9em; color: #1e293b; border: 1px solid #e5e7eb; line-height: 1.5; }
        .report-footer { display: flex; justify-content: space-between; align-items: center; margin-top: 16px; padding-top: 16px; border-top: 1px solid #e5e7eb; }
        .report-meta { display: flex; gap: 15px; align-items: center; flex-wrap: wrap; font-size: 0.9em; color: #64748b; }
        .report-user { color: #3b82f6; font-weight: 600; }
        .report-date { color: #94a3b8; }
        .report-id { color: #3b82f6; font-weight: 600; font-size: 0.95em; }
        .btn { padding: 9px 16px; border: none; border-radius: 8px; cursor: pointer; font-size: 0.85em; text-decoration: none; display: inline-block; font-weight: 500; transition: all 0.3s ease; }
        .btn-danger { background: linear-gradient(135deg, #dc2626, #ef4444); color: white; }
        .btn-danger:hover { transform: translateY(-2px); box-shadow: 0 6px 20px rgba(220, 38, 38, 0.3); }
        .confirmed-badge { color: #10b981; font-weight: 600; font-size: 0.9em; }
        .modal { display: none; position: fixed; z-index: 1000; left: 0; top: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.5); }
        .modal-content { background: white; margin: 10% auto; padding: 35px; border-radius: 16px; max-width: 500px; box-shadow: 0 20px 60px rgba(0,0,0,0.3); }
        .modal-content h3 { margin-bottom: 20px; color: #1e293b; }
        .modal-close { float: right; font-size: 28px; cursor: pointer; color: #94a3b8; line-height: 1; margin-top: -10px; }
        .modal-close:hover { color: #1e293b; }
        .form-group { margin: 18px 0; }
        .form-group label { display: block; margin-bottom: 8px; font-weight: 600; color: #1e293b; }
        .form-group input, .form-group textarea { width: 100%; padding: 12px 14px; border: 2px solid #e5e7eb; border-radius: 8px; font-size: 0.95em; transition: all 0.3s ease; font-family: inherit; }
        .form-group input:focus, .form-group textarea:focus { outline: none; border-color: #3b82f6; box-shadow: 0 0 0 4px rgba(59, 130, 246, 0.1); }
        .confirm-url { background: #f1f5f9; padding: 12px; border-radius: 8px; margin: 15px 0; word-break: break-all; font-size: 0.9em; color: #475569; }
    </style>
</head>
<body>
    <nav class="navbar">
        <h1>🛡️ PhishGuard - Admin Dashboard</h1>
        <div class="nav-items">
            <a href="<%= request.getContextPath() %>/admin/dashboard" class="nav-btn">🏠 Dashboard</a>
            <a href="<%= request.getContextPath() %>/admin/view-reports" class="nav-btn">📊 View Reports</a>
            <a href="<%= request.getContextPath() %>/admin/manage-blacklist" class="nav-btn">🚫 Blacklist</a>
            <div class="dropdown">
                <button class="dropdown-toggle">
                    <span class="profile-info">👑 <%= username %> <span class="admin-badge">ADMIN</span></span> ▾
                </button>
                <div class="dropdown-content">
                    <a href="<%= request.getContextPath() %>/logout">🚪 Logout</a>
                </div>
            </div>
        </div>
    </nav>

    <div class="container">
        <div class="stats">
            <div class="stat-box">
                <div class="stat-number"><%= totalReports != null ? totalReports : 0 %></div>
                <div class="stat-label">Total Reports</div>
            </div>
            <div class="stat-box">
                <div class="stat-number"><%= phishingReports != null ? phishingReports : 0 %></div>
                <div class="stat-label">Phishing Detected</div>
            </div>
            <div class="stat-box">
                <div class="stat-number"><%= pendingReports != null ? pendingReports : 0 %></div>
                <div class="stat-label">Pending Review</div>
            </div>
        </div>

        <div class="reports-table">
            <h2>All Submitted Reports</h2>
            <% if (reports == null || reports.isEmpty()) { %>
                <p style="text-align: center; color: #999; padding: 40px;">No reports submitted yet</p>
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

                            boolean isConfirmed = "CONFIRMED_PHISHING".equals(report.getStatus());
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

                            <div class="report-footer">
                                <div class="report-meta">
                                    <span class="report-date"><%= report.getCreatedAt().format(dateFormatter) %></span>
                                    <span>•</span>
                                    <span class="report-user">👤 <%= report.getUser().getUsername() %></span>
                                    <span>•</span>
                                    <span class="report-id">#<%= report.getReportId() %></span>
                                </div>
                                <div>
                                    <% if (!isConfirmed && ("PHISHING".equals(report.getLabel()) || "SUSPICIOUS".equals(report.getLabel()))) { %>
                                        <button class="btn btn-danger" onclick="confirmPhishing(<%= report.getReportId() %>, '<%= report.getUrl().replace("'", "\\'") %>')">Confirm Phishing</button>
                                    <% } else if (isConfirmed) { %>
                                        <span class="confirmed-badge">✓ Confirmed</span>
                                    <% } %>
                                </div>
                            </div>
                        </div>
                    <% } %>
                </div>
            <% } %>
        </div>
    </div>

    <!-- Confirm Phishing Modal -->
    <div id="confirmModal" class="modal">
        <div class="modal-content">
            <span class="modal-close" onclick="closeConfirmModal()">&times;</span>
            <h3>🚨 Confirm as Phishing</h3>
            <form id="confirmForm" method="post" action="<%= request.getContextPath() %>/admin/confirm-phishing">
                <input type="hidden" name="reportId" id="confirmReportId">

                <div class="form-group">
                    <label>URL to be confirmed:</label>
                    <div class="confirm-url" id="confirmUrl"></div>
                </div>

                <div class="form-group">
                    <label for="reason">Reason (Optional):</label>
                    <textarea name="reason" id="reason" rows="3" placeholder="Why is this confirmed as phishing?"></textarea>
                </div>

                <div style="text-align: right; margin-top: 20px;">
                    <button type="button" class="btn" style="background: #64748b; color: white; margin-right: 10px;" onclick="closeConfirmModal()">Cancel</button>
                    <button type="submit" class="btn btn-danger">Confirm & Add to Blacklist</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function confirmPhishing(reportId, url) {
            document.getElementById('confirmReportId').value = reportId;
            document.getElementById('confirmUrl').textContent = url;
            document.getElementById('confirmModal').style.display = 'block';
        }

        function closeConfirmModal() {
            document.getElementById('confirmModal').style.display = 'none';
            document.getElementById('confirmForm').reset();
        }

        // Close modal when clicking outside
        window.onclick = function(event) {
            var modal = document.getElementById('confirmModal');
            if (event.target == modal) {
                closeConfirmModal();
            }
        }
    </script>
</body>
</html>

