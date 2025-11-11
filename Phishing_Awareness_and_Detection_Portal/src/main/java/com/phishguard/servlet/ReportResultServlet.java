package com.phishguard.servlet;

import com.phishguard.service.PhishingDetectionService;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/user/report-result")
public class ReportResultServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        PhishingDetectionService.DetectionResult result =
            (PhishingDetectionService.DetectionResult) session.getAttribute("detectionResult");
        Long reportId = (Long) session.getAttribute("reportId");

        if (result == null) {
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
            return;
        }

        request.setAttribute("result", result);
        request.setAttribute("reportId", reportId);

        // Clear from session
        session.removeAttribute("detectionResult");
        session.removeAttribute("reportId");

        request.getRequestDispatcher("/WEB-INF/views/user/report-result.jsp").forward(request, response);
    }
}

