<%@ page import="java.sql.*, classes.DBConnection, java.net.URLEncoder, java.nio.charset.StandardCharsets" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Now Showing | Vintage Cinema</title>
    <jsp:include page="includes/head.jsp"/>
</head>
<body>
<jsp:include page="includes/header.jsp"/>
<main class="page">
    <div class="section-title">
        <div>
            <p class="kicker">Programme</p>
            <h2>Now showing</h2>
        </div>
        <p>Select a title to view available times.</p>
    </div>
    <div class="grid">
        <%
            boolean any = false;
            try (Connection conn = DBConnection.getConnection();
                 Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(
                         "SELECT M.movieID, M.title, M.trailerURL, M.duration, M.rating, MIN(S.screenID) AS screenID " +
                         "FROM Movies M LEFT JOIN Showtimes S ON M.movieID = S.movieID " +
                         "GROUP BY M.movieID, M.title, M.trailerURL, M.duration, M.rating")) {
                while (rs.next()) {
                    any = true;
                    String title = rs.getString("title");
                    String image = rs.getString("trailerURL");
                    int duration = rs.getInt("duration");
                    double rating = rs.getDouble("rating");
                    boolean hasImage = image != null && !image.trim().isEmpty();
                    String encoded = URLEncoder.encode(title, StandardCharsets.UTF_8);
        %>
        <article class="movie-card">
            <% if (hasImage) { %>
                <img class="poster" src="<%= image %>" alt="<%= title %>">
            <% } else { %>
                <div class="poster-fallback"><%= title %></div>
            <% } %>
            <div class="card-body">
                <h3><%= title %></h3>
                <p class="meta">
                    <%= duration > 0 ? duration + " min" : "Feature" %>
                    <%= rating > 0 ? " · " + rating + "/10" : "" %>
                </p>
                <a class="btn btn-primary btn-block" href="Showtime.jsp?movie=<%= encoded %>">Showtimes</a>
            </div>
        </article>
        <%
                }
            } catch (Exception e) {
                out.println("<p class='banner banner-error'>Could not load films: " + e.getMessage() + "</p>");
            }
            if (!any) {
        %>
        <p class="empty">No films are listed yet. An administrator can add titles from the dashboard.</p>
        <% } %>
    </div>
</main>
<jsp:include page="includes/footer.jsp"/>
</body>
</html>
