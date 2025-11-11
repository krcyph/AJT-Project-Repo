package com.phishguard.servlet;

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

@WebServlet("/user/dashboard")
public class UserDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession httpSession = request.getSession(false);

        if (httpSession == null || httpSession.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Long userId = (Long) httpSession.getAttribute("userId");

        Session session = null;
        try {
            session = HibernateUtil.getSessionFactory().openSession();

            // Total reports submitted by this user
            Query<Long> totalReportsQuery = session.createQuery(
                "SELECT COUNT(r) FROM Report r WHERE r.user.userId = :userId",
                Long.class
            );
            totalReportsQuery.setParameter("userId", userId);
            Long totalReports = totalReportsQuery.uniqueResult();

            // Phishing detected count
            Query<Long> phishingQuery = session.createQuery(
                "SELECT COUNT(r) FROM Report r WHERE r.user.userId = :userId AND r.label = 'PHISHING'",
                Long.class
            );
            phishingQuery.setParameter("userId", userId);
            Long phishingCount = phishingQuery.uniqueResult();

            // Safe links count
            Query<Long> safeQuery = session.createQuery(
                "SELECT COUNT(r) FROM Report r WHERE r.user.userId = :userId AND r.label = 'SAFE'",
                Long.class
            );
            safeQuery.setParameter("userId", userId);
            Long safeCount = safeQuery.uniqueResult();

            // Set attributes for JSP
            request.setAttribute("totalReports", totalReports != null ? totalReports : 0L);
            request.setAttribute("phishingCount", phishingCount != null ? phishingCount : 0L);
            request.setAttribute("safeCount", safeCount != null ? safeCount : 0L);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("totalReports", 0L);
            request.setAttribute("phishingCount", 0L);
            request.setAttribute("safeCount", 0L);
        } finally {
            if (session != null && session.isOpen()) {
                session.close();
            }
        }

        // Forward to user dashboard page
        request.getRequestDispatcher("/WEB-INF/views/user/dashboard.jsp").forward(request, response);
    }
}

