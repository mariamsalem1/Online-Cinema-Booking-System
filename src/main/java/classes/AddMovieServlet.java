package classes;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

@WebServlet("/AddMovieServlet")
public class AddMovieServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("admin.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Boolean isAdmin = (Boolean) request.getSession().getAttribute("isAdmin");
        if (isAdmin == null || !isAdmin) {
            response.sendRedirect("login.jsp?error=admin");
            return;
        }

        String movieTitle = request.getParameter("movie");
        String description = request.getParameter("description");
        String durationStr = request.getParameter("duration");
        String rateStr = request.getParameter("rate");
        String trailerurl = request.getParameter("trailerurl");

        try {
            int duration = Integer.parseInt(durationStr);
            double rate = Double.parseDouble(rateStr);

            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement stmt = conn.prepareStatement(
                         "INSERT INTO Movies (title, description, duration, rating, trailerURL) VALUES (?, ?, ?, ?, ?)")) {
                stmt.setString(1, movieTitle);
                stmt.setString(2, description);
                stmt.setInt(3, duration);
                stmt.setDouble(4, rate);
                stmt.setString(5, trailerurl);
                stmt.executeUpdate();
            }
            response.sendRedirect("admin.jsp?msg=movie");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("admin.jsp?error=movie");
        }
    }
}
