package com.phishguard.service;

import com.phishguard.model.DomainBlacklist;
import com.phishguard.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.query.Query;

import java.net.URL;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class PhishingDetectionService {

    // Suspicious keywords that might indicate phishing
    private static final List<String> SUSPICIOUS_KEYWORDS = Arrays.asList(
        "login", "verify", "confirm", "password", "bank", "account",
        "secure", "update", "suspended", "locked", "urgent", "verify",
        "paypal", "ebay", "amazon", "apple", "microsoft", "google",
        "signin", "credential", "billing", "payment"
    );

    // Risky TLDs (Top Level Domains)
    private static final List<String> RISKY_TLDS = Arrays.asList(
        ".tk", ".ml", ".ga", ".cf", ".gq", ".pw", ".cc", ".top", ".xyz"
    );

    public DetectionResult analyzeURL(String urlString) {
        DetectionResult result = new DetectionResult();
        result.setUrl(urlString);

        int score = 0;
        List<String> reasons = new ArrayList<>();

        try {
            URL url = new URL(urlString);
            String host = url.getHost().toLowerCase();
            String path = url.getPath().toLowerCase();
            String query = url.getQuery() != null ? url.getQuery().toLowerCase() : "";
            String fullUrl = urlString.toLowerCase();

            // Check 1: Domain in blacklist
            if (isDomainBlacklisted(host)) {
                score += 50;
                reasons.add("Domain is in blacklist");
                result.setLabel("PHISHING");
                result.setScore(100);
                result.setReasons(reasons);
                return result;
            }

            // Check 2: @ symbol in URL (redirects)
            if (fullUrl.contains("@")) {
                score += 15;
                reasons.add("Contains '@' symbol (possible redirect)");
            }

            // Check 3: HTTP instead of HTTPS
            if (url.getProtocol().equals("http")) {
                score += 10;
                reasons.add("Uses HTTP instead of HTTPS");
            }

            // Check 4: Long domain name
            if (host.length() > 30) {
                score += 12;
                reasons.add("Unusually long domain name");
            }

            // Check 5: Excessive subdomains
            String[] domainParts = host.split("\\.");
            if (domainParts.length > 4) {
                score += 15;
                reasons.add("Too many subdomains (" + domainParts.length + ")");
            }

            // Check 6: IP address instead of domain
            if (host.matches("\\d+\\.\\d+\\.\\d+\\.\\d+")) {
                score += 20;
                reasons.add("Uses IP address instead of domain name");
            }

            // Check 7: Suspicious keywords
            int keywordCount = 0;
            for (String keyword : SUSPICIOUS_KEYWORDS) {
                if (fullUrl.contains(keyword)) {
                    keywordCount++;
                }
            }
            if (keywordCount > 0) {
                score += keywordCount * 5;
                reasons.add("Contains " + keywordCount + " suspicious keyword(s)");
            }

            // Check 8: Risky TLD
            for (String tld : RISKY_TLDS) {
                if (host.endsWith(tld)) {
                    score += 20;
                    reasons.add("Uses risky TLD: " + tld);
                    break;
                }
            }

            // Check 9: Excessive hyphens or underscores
            long hyphenCount = host.chars().filter(ch -> ch == '-' || ch == '_').count();
            if (hyphenCount > 3) {
                score += 8;
                reasons.add("Excessive hyphens/underscores in domain");
            }

            // Check 10: URL shorteners (common in phishing)
            List<String> shorteners = Arrays.asList("bit.ly", "tinyurl", "goo.gl", "ow.ly", "t.co");
            for (String shortener : shorteners) {
                if (host.contains(shortener)) {
                    score += 10;
                    reasons.add("Uses URL shortener service");
                    break;
                }
            }

            // Check 11: Suspicious port numbers
            int port = url.getPort();
            if (port != -1 && port != 80 && port != 443) {
                score += 10;
                reasons.add("Uses non-standard port: " + port);
            }

            // Determine label based on score
            if (score >= 50) {
                result.setLabel("PHISHING");
            } else if (score >= 25) {
                result.setLabel("SUSPICIOUS");
            } else {
                result.setLabel("SAFE");
            }

            if (reasons.isEmpty()) {
                reasons.add("No suspicious indicators found");
            }

        } catch (Exception e) {
            score = 30;
            reasons.add("Invalid URL format");
            result.setLabel("SUSPICIOUS");
        }

        result.setScore(Math.min(score, 100));
        result.setReasons(reasons);

        return result;
    }

    private boolean isDomainBlacklisted(String domain) {
        Session session = null;
        try {
            session = HibernateUtil.getSessionFactory().openSession();

            Query<Long> query = session.createQuery(
                "SELECT COUNT(d) FROM DomainBlacklist d WHERE d.domain = :domain AND d.isActive = true",
                Long.class
            );
            query.setParameter("domain", domain);

            Long count = query.uniqueResult();
            return count != null && count > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        } finally {
            if (session != null) {
                session.close();
            }
        }
    }

    // Inner class for detection results
    public static class DetectionResult {
        private String url;
        private int score;
        private String label;
        private List<String> reasons;

        public DetectionResult() {
            this.reasons = new ArrayList<>();
        }

        // Getters and setters
        public String getUrl() { return url; }
        public void setUrl(String url) { this.url = url; }

        public int getScore() { return score; }
        public void setScore(int score) { this.score = score; }

        public String getLabel() { return label; }
        public void setLabel(String label) { this.label = label; }

        public List<String> getReasons() { return reasons; }
        public void setReasons(List<String> reasons) { this.reasons = reasons; }
    }
}

