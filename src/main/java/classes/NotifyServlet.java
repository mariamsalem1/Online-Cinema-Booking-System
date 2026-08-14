package classes;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@WebServlet("/notify")
public class NotifyServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String toEmail = request.getParameter("email");
        String movie = request.getParameter("movie_title");
        if (movie == null || movie.isBlank()) {
            movie = request.getParameter("movieName");
        }

        String date = request.getParameter("showDate");
        String time = request.getParameter("showTime");
        String tickets = request.getParameter("ticketCount");

        String subject = "Vintage Cinema — we'll notify you";
        String content = "Dear guest,\n\n"
                + "Thank you for your interest in Vintage Cinema.\n"
                + (movie != null ? "Title: " + movie + "\n" : "")
                + (date != null ? "Date: " + date + "\n" : "")
                + (time != null ? "Time: " + time + "\n" : "")
                + (tickets != null ? "Tickets: " + tickets + "\n" : "")
                + "\nWe will email you when this title is available to book.\n\n"
                + "Vintage Cinema";

        try {
            if (toEmail != null && !toEmail.isBlank()) {
                GmailSender.send(toEmail, subject, content);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        String redirect = "commingsoonjsp.jsp?notified=1";
        if (movie != null && !movie.isBlank()) {
            redirect += "&movie=" + URLEncoder.encode(movie, StandardCharsets.UTF_8);
        }
        response.sendRedirect(redirect);
    }
}
