<%@ page import="java.sql.*, java.time.*, java.time.format.DateTimeFormatter, classes.DBConnection, java.net.URLEncoder, java.nio.charset.StandardCharsets" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String movieParam = request.getParameter("movie");
    if (movieParam == null || movieParam.trim().isEmpty()) {
        response.sendRedirect("Movie.jsp");
        return;
    }

    DateTimeFormatter timeFormat = DateTimeFormatter.ofPattern("h:mm a");
    DateTimeFormatter sqlTimeFormat = DateTimeFormatter.ofPattern("HH:mm:ss");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Showtimes | Vintage Cinema</title>
    <jsp:include page="includes/head.jsp"/>
</head>
<body>
<jsp:include page="includes/header.jsp"/>
<main class="page">
<%
    String movieTitle = movieParam;
    boolean hasShowtimes = false;
    try (Connection conn = DBConnection.getConnection()) {
        PreparedStatement movieStmt = conn.prepareStatement("SELECT movieID, title FROM Movies WHERE title = ?");
        movieStmt.setString(1, movieParam);
        ResultSet movieRs = movieStmt.executeQuery();

        int movieId = -1;
        if (movieRs.next()) {
            movieId = movieRs.getInt("movieID");
            movieTitle = movieRs.getString("title");
        } else {
%>
    <h1>Film not found</h1>
    <p class="meta">That title is not in the current programme.</p>
    <a class="btn btn-ghost" href="Movie.jsp">Back to films</a>
<%
            return;
        }

        PreparedStatement stmt = conn.prepareStatement(
                "SELECT showDate, startTime, screenID FROM Showtimes WHERE movieID = ? ORDER BY showDate, startTime");
        stmt.setInt(1, movieId);
        ResultSet rs = stmt.executeQuery();
%>
    <p class="kicker"><a href="Movie.jsp">Now showing</a></p>
    <h1 class="display"><%= movieTitle %></h1>
    <p class="lede">Choose a screen time to continue to seating.</p>
    <div class="showtime-grid">
<%
        while (rs.next()) {
            hasShowtimes = true;
            java.sql.Date showDate = rs.getDate("showDate");
            Timestamp startTs = rs.getTimestamp("startTime");
            if (startTs == null) {
                continue;
            }
            int screenID = rs.getInt("screenID");
            LocalDateTime start = startTs.toLocalDateTime();
            String formattedTime = start.toLocalTime().format(timeFormat);
            String sqlTime = start.toLocalTime().format(sqlTimeFormat);
            String dateStr = showDate.toString();
            String encodedTitle = URLEncoder.encode(movieTitle, StandardCharsets.UTF_8);
%>
        <button class="time-chip" type="button"
            onclick="window.location.href='seats.jsp?movie=<%= encodedTitle %>&screen=<%= screenID %>&time=<%= sqlTime %>&date=<%= dateStr %>'">
            <%= formattedTime %><br>
            <span class="meta"><%= dateStr %> · Screen <%= screenID %></span>
        </button>
<%
        }
        if (!hasShowtimes) {
%>
        <p class="empty">No showtimes are scheduled for this title yet.</p>
<%
        }
    } catch (Exception e) {
        out.println("<p class='banner banner-error'>Could not load showtimes: " + e.getMessage() + "</p>");
    }
%>
    </div>
</main>
<jsp:include page="includes/footer.jsp"/>
</body>
</html>
