package com.phishguard.servlet;

import com.phishguard.model.Report;
import com.phishguard.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.query.Query;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/admin/view-reports")
public class AdminViewReportsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String role = (String) session.getAttribute("role");
        if (!"ADMIN".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
            return;
        }

        Session dbSession = null;
        try {
            dbSession = HibernateUtil.getSessionFactory().openSession();

            Query<Report> query = dbSession.createQuery(
                "FROM Report ORDER BY createdAt DESC", Report.class);

            List<Report> reports = query.list();

            // Get statistics
            Query<Long> totalQuery = dbSession.createQuery("SELECT COUNT(r) FROM Report r", Long.class);
            Long totalReports = totalQuery.uniqueResult();

            Query<Long> phishingQuery = dbSession.createQuery(
                "SELECT COUNT(r) FROM Report r WHERE r.label = 'PHISHING'", Long.class);
            Long phishingReports = phishingQuery.uniqueResult();

            Query<Long> pendingQuery = dbSession.createQuery(
                "SELECT COUNT(r) FROM Report r WHERE r.status = 'PENDING'", Long.class);
            Long pendingReports = pendingQuery.uniqueResult();

            request.setAttribute("reports", reports);
            request.setAttribute("totalReports", totalReports);
            request.setAttribute("phishingReports", phishingReports);
            request.setAttribute("pendingReports", pendingReports);

            request.getRequestDispatcher("/WEB-INF/views/admin/view-reports.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error loading reports");
            request.getRequestDispatcher("/WEB-INF/views/admin/view-reports.jsp").forward(request, response);
        } finally {
            if (dbSession != null) {
                dbSession.close();
            }
        }
    }
}

