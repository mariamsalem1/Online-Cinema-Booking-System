<%@ page import="java.sql.*, classes.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    Boolean isAdmin = (Boolean) session.getAttribute("isAdmin");
    if (isAdmin == null || !isAdmin) {
        response.sendRedirect("login.jsp?error=admin");
        return;
    }

    String msg = "";
    if ("movie".equals(request.getParameter("msg"))) {
        msg = "Film added.";
    } else if ("movie".equals(request.getParameter("error"))) {
        msg = "Could not add that film.";
    }

    if ("POST".equalsIgnoreCase(request.getMethod()) && request.getParameter("action") != null) {
        String action = request.getParameter("action");
        try (Connection conn = DBConnection.getConnection()) {
            if ("addMovie".equals(action)) {
                String title = request.getParameter("title");
                String trailer = request.getParameter("trailer");
                String showtime = request.getParameter("showtime");
                String screen = request.getParameter("screen");

                PreparedStatement movieStmt = conn.prepareStatement(
                        "INSERT INTO Movies (title, trailerURL) VALUES (?, ?)", Statement.RETURN_GENERATED_KEYS);
                movieStmt.setString(1, title);
                movieStmt.setString(2, trailer);
                movieStmt.executeUpdate();

                ResultSet rs = movieStmt.getGeneratedKeys();
                int movieId = 0;
                if (rs.next()) {
                    movieId = rs.getInt(1);
                }
                rs.close();
                movieStmt.close();

                if (movieId > 0 && showtime != null && !showtime.isBlank()) {
                    String datetimeStr = java.time.LocalDate.now() + " " + showtime + ":00";
                    PreparedStatement showtimeStmt = conn.prepareStatement(
                            "INSERT INTO Showtimes (movieID, screenID, startTime, showDate) VALUES (?, ?, ?, ?)");
                    showtimeStmt.setInt(1, movieId);
                    showtimeStmt.setInt(2, Integer.parseInt(screen));
                    showtimeStmt.setTimestamp(3, java.sql.Timestamp.valueOf(datetimeStr));
                    showtimeStmt.setDate(4, java.sql.Date.valueOf(java.time.LocalDate.now()));
                    showtimeStmt.executeUpdate();
                    showtimeStmt.close();
                }
                msg = "Film '" + title + "' added with a showtime.";
            } else if ("clearSeats".equals(action)) {
                Statement stmt = conn.createStatement();
                int rows = stmt.executeUpdate("DELETE FROM reservations");
                stmt.close();
                msg = "Cleared " + rows + " reserved seats.";
            } else if ("deleteMovie".equals(action)) {
                int movieId = Integer.parseInt(request.getParameter("movieId"));
                PreparedStatement delBookings = conn.prepareStatement(
                        "DELETE FROM Bookings WHERE showtimeID IN (SELECT showtimeID FROM Showtimes WHERE movieID = ?)");
                try {
                    delBookings.setInt(1, movieId);
                    delBookings.executeUpdate();
                } catch (SQLException ignored) {
                } finally {
                    delBookings.close();
                }
                PreparedStatement delShows = conn.prepareStatement("DELETE FROM Showtimes WHERE movieID = ?");
                delShows.setInt(1, movieId);
                delShows.executeUpdate();
                delShows.close();
                PreparedStatement ps = conn.prepareStatement("DELETE FROM Movies WHERE movieID = ?");
                ps.setInt(1, movieId);
                ps.executeUpdate();
                ps.close();
                msg = "Film removed.";
            } else if ("deleteUser".equals(action)) {
                PreparedStatement ps = conn.prepareStatement("DELETE FROM Users WHERE email = ?");
                ps.setString(1, request.getParameter("email"));
                ps.executeUpdate();
                ps.close();
                msg = "Customer removed.";
            }
        } catch (Exception e) {
            msg = "Error: " + e.getMessage();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Admin | Vintage Cinema</title>
    <jsp:include page="includes/head.jsp"/>
</head>
<body>
<jsp:include page="includes/header.jsp"/>
<main class="page">
    <p class="kicker">House management</p>
    <h1 class="display">Administrator dashboard</h1>
    <p class="lede">Add titles, assign a screen, and keep the reservation book in order.</p>

    <% if (!msg.isEmpty()) { %>
        <div class="banner <%= msg.startsWith("Error") ? "banner-error" : "banner-ok" %>"><%= msg %></div>
    <% } %>

    <div class="admin-grid">
        <section class="panel">
            <h2>Add a film</h2>
            <form method="post">
                <input type="hidden" name="action" value="addMovie">
                <div class="form-group">
                    <label>Title</label>
                    <input type="text" name="title" required>
                </div>
                <div class="form-group">
                    <label>Poster or trailer URL</label>
                    <input type="text" name="trailer" placeholder="https://...">
                </div>
                <div class="form-group">
                    <label>Showtime</label>
                    <input type="time" name="showtime" required>
                </div>
                <div class="form-group">
                    <label>Screen ID</label>
                    <input type="number" name="screen" min="1" value="1" required>
                </div>
                <button class="btn btn-primary" type="submit">Add film</button>
            </form>
        </section>

        <section class="panel">
            <h2>Remove a film</h2>
            <form method="post">
                <input type="hidden" name="action" value="deleteMovie">
                <div class="form-group">
                    <label>Movie ID</label>
                    <input type="number" name="movieId" min="1" required>
                </div>
                <button class="btn btn-danger" type="submit">Delete film</button>
            </form>

            <h2 style="margin-top:32px;">Remove a customer</h2>
            <form method="post">
                <input type="hidden" name="action" value="deleteUser">
                <div class="form-group">
                    <label>Email</label>
                    <input type="email" name="email" required>
                </div>
                <button class="btn btn-danger" type="submit">Delete user</button>
            </form>

            <h2 style="margin-top:32px;">Reservations</h2>
            <form method="post" onsubmit="return confirm('Clear every reserved seat?');">
                <input type="hidden" name="action" value="clearSeats">
                <button class="btn btn-ghost" type="submit">Clear booked seats</button>
            </form>
        </section>
    </div>
</main>
<jsp:include page="includes/footer.jsp"/>
</body>
</html>
