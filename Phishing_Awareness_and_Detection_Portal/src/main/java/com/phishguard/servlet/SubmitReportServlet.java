package com.phishguard.servlet;

import com.phishguard.model.Report;
import com.phishguard.model.User;
import com.phishguard.service.PhishingDetectionService;
import com.phishguard.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/user/submit-report")
public class SubmitReportServlet extends HttpServlet {

    private final PhishingDetectionService detectionService = new PhishingDetectionService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // Redirect to dashboard since the submit form is now integrated there
        response.sendRedirect(request.getContextPath() + "/user/dashboard");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Long userId = (Long) session.getAttribute("userId");
        String url = request.getParameter("url");
        String note = request.getParameter("note");

        // Validation
        if (url == null || url.trim().isEmpty()) {
            session.setAttribute("submitError", "URL is required");
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
            return;
        }

        Session dbSession = null;
        Transaction transaction = null;

        try {
            // Analyze URL
            PhishingDetectionService.DetectionResult result = detectionService.analyzeURL(url);

            dbSession = HibernateUtil.getSessionFactory().openSession();
            transaction = dbSession.beginTransaction();

            // Get user
            User user = dbSession.get(User.class, userId);

            // Create report
            Report report = new Report();
            report.setUser(user);
            report.setUrl(url);
            report.setNote(note);
            report.setScore(result.getScore());
            report.setLabel(result.getLabel());
            report.setStatus("ANALYZED");

            dbSession.save(report);
            transaction.commit();

            // Store detection result in session for result page
            session.setAttribute("detectionResult", result);
            session.setAttribute("reportId", report.getReportId());

            response.sendRedirect(request.getContextPath() + "/user/report-result");

        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            e.printStackTrace();
            session.setAttribute("submitError", "An error occurred while analyzing the URL. Please try again.");
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
        } finally {
            if (dbSession != null) {
                dbSession.close();
            }
        }
    }
}

