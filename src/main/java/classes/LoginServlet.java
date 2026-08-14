package classes;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String rememberMe = request.getParameter("rememberMe");
        String userType = request.getParameter("userType");
        String adminFlag = request.getParameter("admin");

        boolean adminLogin = "admin".equalsIgnoreCase(userType) || "true".equalsIgnoreCase(adminFlag);

        if (username == null || password == null || username.isBlank() || password.isBlank()) {
            response.sendRedirect("login.jsp?error=1");
            return;
        }

        try {
            if (adminLogin) {
                if (AdminDAO.checkLogin(username, password)) {
                    HttpSession session = request.getSession();
                    session.setAttribute("username", username);
                    session.setAttribute("isAdmin", Boolean.TRUE);
                    rememberUsername(response, username, rememberMe);
                    response.sendRedirect("admin.jsp");
                } else {
                    response.sendRedirect("login.jsp?error=1");
                }
                return;
            }

            try (Connection conn = DBConnection.getConnection()) {
                String sql = "SELECT userID, name, email, password, balance FROM Users WHERE name = ? AND password = ?";
                PreparedStatement stmt = conn.prepareStatement(sql);
                stmt.setString(1, username);
                stmt.setString(2, password);
                ResultSet rs = stmt.executeQuery();

                if (rs.next()) {
                    HttpSession session = request.getSession();
                    session.setAttribute("userID", rs.getInt("userID"));
                    session.setAttribute("username", rs.getString("name"));
                    session.setAttribute("userEmail", rs.getString("email"));
                    session.setAttribute("isAdmin", Boolean.FALSE);

                    double balance = rs.getDouble("balance");
                    if (rs.wasNull()) {
                        balance = DBConnection.DEFAULT_BALANCE;
                    }
                    session.setAttribute("balance", balance);

                    rememberUsername(response, username, rememberMe);
                    response.sendRedirect("homee.jsp");
                } else {
                    response.sendRedirect("login.jsp?error=1");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("login.jsp?error=1");
        }
    }

    private void rememberUsername(HttpServletResponse response, String username, String rememberMe) {
        Cookie usernameCookie = new Cookie("username", rememberMe != null ? username : "");
        usernameCookie.setMaxAge(rememberMe != null ? 7 * 24 * 60 * 60 : 0);
        response.addCookie(usernameCookie);
    }
}
