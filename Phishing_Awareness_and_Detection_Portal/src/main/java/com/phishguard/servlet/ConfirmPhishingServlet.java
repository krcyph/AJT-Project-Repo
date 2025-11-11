package com.phishguard.servlet;

import com.phishguard.model.DomainBlacklist;
import com.phishguard.model.Report;
import com.phishguard.model.User;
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
import java.net.URL;

@WebServlet("/admin/confirm-phishing")
public class ConfirmPhishingServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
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

        Long reportId = Long.parseLong(request.getParameter("reportId"));
        String reason = request.getParameter("reason");
        Long userId = (Long) session.getAttribute("userId");

        Session dbSession = null;
        Transaction transaction = null;

        try {
            dbSession = HibernateUtil.getSessionFactory().openSession();
            transaction = dbSession.beginTransaction();

            // Get report
            Report report = dbSession.get(Report.class, reportId);

            if (report != null) {
                // Update report status
                report.setStatus("CONFIRMED_PHISHING");
                report.setLabel("PHISHING");
                report.setScore(100);
                dbSession.update(report);

                // Extract domain and add to blacklist
                try {
                    URL url = new URL(report.getUrl());
                    String domain = url.getHost();

                    // Check if domain already in blacklist
                    Long count = dbSession.createQuery(
                        "SELECT COUNT(d) FROM DomainBlacklist d WHERE d.domain = :domain", Long.class)
                        .setParameter("domain", domain)
                        .uniqueResult();

                    if (count == 0) {
                        User admin = dbSession.get(User.class, userId);

                        DomainBlacklist blacklist = new DomainBlacklist();
                        blacklist.setDomain(domain);
                        blacklist.setReason(reason != null && !reason.trim().isEmpty() ?
                            reason : "Confirmed phishing from report #" + reportId);
                        blacklist.setAddedBy(admin);
                        blacklist.setIsActive(true);

                        dbSession.save(blacklist);
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }

            transaction.commit();
            response.sendRedirect(request.getContextPath() + "/admin/view-reports?success=confirmed");

        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/view-reports?error=failed");
        } finally {
            if (dbSession != null) {
                dbSession.close();
            }
        }
    }
}

