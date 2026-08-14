<%@ page import="java.sql.*, java.util.*, classes.DBConnection" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    if (session.getAttribute("username") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String movie = request.getParameter("movieTitle");
    String screen = request.getParameter("screen");
    String date = request.getParameter("show_date");
    String time = request.getParameter("show_time");
    String[] seats = request.getParameterValues("seats");

    if (seats == null || seats.length == 0 || movie == null || screen == null || date == null || time == null) {
        response.sendRedirect("Movie.jsp");
        return;
    }

    List<Map<String, String>> bundles = new ArrayList<>();
    try (Connection conn = DBConnection.getConnection();
         Statement stmt = conn.createStatement();
         ResultSet rs = stmt.executeQuery("SELECT bundleID, name, price FROM Bundles ORDER BY price")) {
        while (rs.next()) {
            Map<String, String> bundle = new HashMap<>();
            bundle.put("id", rs.getString("bundleID"));
            bundle.put("name", rs.getString("name"));
            bundle.put("price", rs.getString("price"));
            bundles.add(bundle);
        }
    } catch (Exception e) {
        request.setAttribute("bundleError", e.getMessage());
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Concessions | Vintage Cinema</title>
    <jsp:include page="includes/head.jsp"/>
</head>
<body>
<jsp:include page="includes/header.jsp"/>
<main class="page">
    <p class="kicker"><%= movie %></p>
    <h1 class="display">Add something from the concession</h1>
    <p class="lede">Seats <%= String.join(", ", seats) %> · Screen <%= screen %> · <%= date %> <%= time %>. Bundles are optional.</p>

    <% if (request.getAttribute("bundleError") != null) { %>
        <div class="banner banner-error">Could not load snacks: <%= request.getAttribute("bundleError") %></div>
    <% } %>

    <form action="payment.jsp" method="post" style="max-width:640px;">
        <input type="hidden" name="movieTitle" value="<%= movie %>">
        <input type="hidden" name="screen" value="<%= screen %>">
        <input type="hidden" name="show_date" value="<%= date %>">
        <input type="hidden" name="show_time" value="<%= time %>">
        <% for (String seat : seats) { %>
            <input type="hidden" name="seats" value="<%= seat %>">
        <% } %>

        <div class="bundle-list">
            <% if (bundles.isEmpty()) { %>
                <p class="meta">No concession packages are listed. You can still confirm seats.</p>
            <% } %>
            <% for (Map<String, String> bundle : bundles) { %>
                <label class="bundle-card">
                    <span>
                        <strong><%= bundle.get("name") %></strong><br>
                        <span class="meta">EGP <%= bundle.get("price") %></span>
                    </span>
                    <input type="checkbox" name="bundles" value="<%= bundle.get("name") %>">
                </label>
            <% } %>
        </div>
        <div class="actions">
            <button class="btn btn-primary" type="submit">Confirm booking</button>
            <a class="btn btn-ghost" href="Movie.jsp">Cancel</a>
        </div>
    </form>
</main>
<jsp:include page="includes/footer.jsp"/>
</body>
</html>
