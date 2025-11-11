<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.phishguard.service.PhishingDetectionService.DetectionResult" %>
<%@ page import="java.util.List" %>
<%
    if (session == null || session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    String username = (String) session.getAttribute("username");
    DetectionResult result = (DetectionResult) request.getAttribute("result");
    Long reportId = (Long) request.getAttribute("reportId");

    if (result == null) {
        response.sendRedirect(request.getContextPath() + "/user/dashboard");
        return;
    }

    String badgeColor = "#4CAF50"; // Safe
    String badgeText = "SAFE";
    String icon = "✅";

    if ("PHISHING".equals(result.getLabel())) {
        badgeColor = "#f44336";
        badgeText = "PHISHING";
        icon = "🚨";
    } else if ("SUSPICIOUS".equals(result.getLabel())) {
        badgeColor = "#ff9800";
        badgeText = "SUSPICIOUS";
        icon = "⚠️";
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Detection Result - PhishGuard</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: #f8f9fc;
        }

        .navbar {
            background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%);
            color: white;
            padding: 18px 40px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 4px 20px rgba(30, 64, 175, 0.15);
        }

        .navbar h1 {
            font-size: 1.4em;
            font-weight: 600;
            letter-spacing: -0.5px;
        }

        .navbar .nav-items {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .nav-btn {
            color: white;
            text-decoration: none;
            padding: 10px 18px;
            background: rgba(255,255,255,0.15);
            border-radius: 8px;
            font-size: 0.9em;
            font-weight: 500;
            transition: all 0.3s ease;
            border: none;
            cursor: pointer;
        }

        .nav-btn:hover {
            background: rgba(255,255,255,0.25);
            transform: translateY(-2px);
        }

        .dropdown {
            position: relative;
            display: inline-block;
        }

        .dropdown-toggle {
            color: white;
            text-decoration: none;
            padding: 10px 18px;
            background: rgba(255,255,255,0.15);
            border-radius: 8px;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 8px;
            border: none;
            font-size: 0.9em;
            font-weight: 500;
            transition: all 0.3s ease;
        }

        .dropdown-toggle:hover {
            background: rgba(255,255,255,0.25);
            transform: translateY(-2px);
        }

        .dropdown-content {
            display: none;
            position: absolute;
            background-color: white;
            min-width: 180px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.15);
            border-radius: 10px;
            z-index: 1;
            right: 0;
            top: 100%;
            margin-top: 2px;
            overflow: hidden;
            border: 1px solid #e5e7eb;
        }

        .dropdown-content a {
            color: #1f2937;
            padding: 14px 18px;
            text-decoration: none;
            display: flex;
            align-items: center;
            gap: 8px;
            transition: all 0.2s ease;
            font-size: 0.9em;
        }

        .dropdown-content a:hover {
            background-color: #f3f4f6;
            color: #3b82f6;
        }

        .dropdown:hover .dropdown-content {
            display: block;
        }

        .profile-info {
            font-size: 0.9em;
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .container {
            max-width: 850px;
            margin: 40px auto;
            padding: 0 30px;
        }

        .result-card {
            background: white;
            padding: 50px 45px;
            border-radius: 16px;
            box-shadow: 0 2px 12px rgba(0,0,0,0.06);
            text-align: center;
            border: 1px solid #e5e7eb;
        }

        .result-icon {
            font-size: 5em;
            margin-bottom: 25px;
        }

        .result-badge {
            display: inline-block;
            padding: 12px 35px;
            border-radius: 30px;
            color: white;
            font-size: 1.6em;
            font-weight: 700;
            margin-bottom: 25px;
            letter-spacing: 1px;
        }

        .result-url {
            background: #f8f9fc;
            padding: 18px;
            border-radius: 10px;
            word-break: break-all;
            margin: 25px 0;
            color: #1e293b;
            font-family: 'Courier New', monospace;
            border: 1px solid #e5e7eb;
            font-size: 0.95em;
        }

        .score-container {
            margin: 35px 0;
        }

        .score-label {
            color: #64748b;
            margin-bottom: 12px;
            font-size: 1.15em;
            font-weight: 500;
        }

        .score-bar {
            height: 45px;
            background: #e5e7eb;
            border-radius: 25px;
            overflow: hidden;
            position: relative;
        }

        .score-fill {
            height: 100%;
            background: linear-gradient(90deg, #10b981, #f59e0b, #ef4444);
            transition: width 1s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: 700;
            font-size: 1.1em;
        }

        .reasons-section {
            text-align: left;
            margin-top: 35px;
            padding-top: 35px;
            border-top: 2px solid #e5e7eb;
        }

        .reasons-section h3 {
            color: #1e293b;
            margin-bottom: 18px;
            font-weight: 600;
            font-size: 1.3em;
        }

        .reason-item {
            background: #f8f9fc;
            padding: 14px 18px;
            margin: 12px 0;
            border-left: 4px solid #3b82f6;
            border-radius: 8px;
            color: #475569;
            line-height: 1.6;
        }

        .actions {
            margin-top: 35px;
            display: flex;
            gap: 12px;
            justify-content: center;
        }

        .btn {
            padding: 14px 28px;
            border: none;
            border-radius: 10px;
            font-size: 1em;
            font-weight: 600;
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
            transition: all 0.3s ease;
        }

        .btn:hover {
            transform: translateY(-2px);
        }

        .btn-primary {
            background: linear-gradient(135deg, #1e40af 0%, #3b82f6 100%);
            color: white;
        }

        .btn-primary:hover {
            box-shadow: 0 8px 25px rgba(59, 130, 246, 0.3);
        }

        .btn-secondary {
            background: linear-gradient(135deg, #475569 0%, #64748b 100%);
            color: white;
        }

        .btn-secondary:hover {
            box-shadow: 0 8px 25px rgba(71, 85, 105, 0.3);
        }

        .report-id {
            color: #94a3b8;
            font-size: 0.9em;
            margin-top: 25px;
            font-weight: 500;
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
        <div class="result-card">
            <div class="result-icon"><%= icon %></div>
            <div class="result-badge" style="background-color: <%= badgeColor %>;">
                <%= badgeText %>
            </div>

            <h2>Analysis Complete</h2>
            <p style="color: #666; margin: 15px 0;">We've analyzed the submitted URL for phishing indicators</p>

            <div class="result-url">
                <%= result.getUrl() %>
            </div>

            <div class="score-container">
                <div class="score-label">Risk Score</div>
                <div class="score-bar">
                    <div class="score-fill" style="width: <%= result.getScore() %>%;">
                        <%= result.getScore() %> / 100
                    </div>
                </div>
            </div>

            <div class="reasons-section">
                <h3>🔍 Detection Details</h3>
                <%
                    List<String> reasons = result.getReasons();
                    for (String reason : reasons) {
                %>
                    <div class="reason-item">
                        • <%= reason %>
                    </div>
                <% } %>
            </div>

            <div class="report-id">
                Report ID: #<%= reportId %>
            </div>

            <div class="actions">
                <a href="<%= request.getContextPath() %>/user/submit-report" class="btn btn-primary">
                    Submit Another URL
                </a>
                <a href="<%= request.getContextPath() %>/user/my-reports" class="btn btn-secondary">
                    View My Reports
                </a>
                <a href="<%= request.getContextPath() %>/user/dashboard" class="btn btn-secondary">
                    Dashboard
                </a>
            </div>
        </div>
    </div>

    <script>
        // Animate score bar on load
        window.addEventListener('load', function() {
            const scoreFill = document.querySelector('.score-fill');
            const targetWidth = scoreFill.style.width;
            scoreFill.style.width = '0%';
            setTimeout(() => {
                scoreFill.style.width = targetWidth;
            }, 100);
        });
    </script>
</body>
</html>

