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

@WebServlet("/user/my-reports")
public class MyReportsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Long userId = (Long) session.getAttribute("userId");

        Session dbSession = null;
        try {
            dbSession = HibernateUtil.getSessionFactory().openSession();

            Query<Report> query = dbSession.createQuery(
                "FROM Report WHERE user.userId = :userId ORDER BY createdAt DESC", Report.class);
            query.setParameter("userId", userId);

            List<Report> reports = query.list();

            request.setAttribute("reports", reports);
            request.getRequestDispatcher("/WEB-INF/views/user/my-reports.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error loading reports");
            request.getRequestDispatcher("/WEB-INF/views/user/my-reports.jsp").forward(request, response);
        } finally {
            if (dbSession != null) {
                dbSession.close();
            }
        }
    }
}

