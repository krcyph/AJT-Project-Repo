package com.phishguard.servlet;

import com.phishguard.model.DomainBlacklist;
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

@WebServlet("/admin/remove-blacklist")
public class RemoveBlacklistServlet extends HttpServlet {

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

        Long id = Long.parseLong(request.getParameter("id"));

        Session dbSession = null;
        Transaction transaction = null;

        try {
            dbSession = HibernateUtil.getSessionFactory().openSession();
            transaction = dbSession.beginTransaction();

            DomainBlacklist blacklist = dbSession.get(DomainBlacklist.class, id);

            if (blacklist != null) {
                // Set as inactive instead of deleting
                blacklist.setIsActive(false);
                dbSession.update(blacklist);
            }

            transaction.commit();

            response.sendRedirect(request.getContextPath() +
                "/admin/manage-blacklist?success=" + java.net.URLEncoder.encode("Domain removed from blacklist", "UTF-8"));

        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() +
                "/admin/manage-blacklist?error=" + java.net.URLEncoder.encode("Failed to remove domain", "UTF-8"));
        } finally {
            if (dbSession != null) {
                dbSession.close();
            }
        }
    }
}

