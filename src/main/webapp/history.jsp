<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, classes.DBConnection" %>
<%
    String username = (String) session.getAttribute("username");
    if (username == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>History | Vintage Cinema</title>
    <jsp:include page="includes/head.jsp"/>
</head>
<body>
<jsp:include page="includes/header.jsp"/>
<main class="page">
    <p class="kicker">Account</p>
    <h1 class="display">Booking history</h1>
    <p class="lede">Tickets and concessions reserved as <%= username %>.</p>

    <h2>Tickets</h2>
    <table class="data-table">
        <tr>
            <th>Film</th>
            <th>Screen</th>
            <th>Seat</th>
            <th>Date</th>
            <th>Time</th>
        </tr>
<%
    boolean anyTickets = false;
    boolean anyBundles = false;
    try (Connection conn = DBConnection.getConnection()) {
        PreparedStatement stmt = conn.prepareStatement(
                "SELECT movie, screen, seat, show_date, show_time FROM reservations WHERE username = ? ORDER BY show_date DESC, show_time DESC");
        stmt.setString(1, username);
        ResultSet rs = stmt.executeQuery();
        while (rs.next()) {
            anyTickets = true;
%>
        <tr>
            <td><%= rs.getString("movie") %></td>
            <td><%= rs.getInt("screen") %></td>
            <td><%= rs.getString("seat") %></td>
            <td><%= rs.getDate("show_date") %></td>
            <td><%= rs.getTime("show_time") %></td>
        </tr>
<%
        }
        rs.close();
        stmt.close();
%>
    </table>
    <% if (!anyTickets) { %>
        <p class="empty">No tickets yet.</p>
    <% } %>

    <h2 style="margin-top:36px;">Concessions</h2>
    <table class="data-table">
        <tr>
            <th>Film</th>
            <th>Bundle</th>
            <th>Price</th>
            <th>Time</th>
        </tr>
<%
        PreparedStatement bundleStmt = conn.prepareStatement(
                "SELECT movieTitle, bundleName, price, bookingTime FROM BundleBookings WHERE username = ? ORDER BY bookingTime DESC");
        bundleStmt.setString(1, username);
        ResultSet brs = bundleStmt.executeQuery();
        while (brs.next()) {
            anyBundles = true;
%>
        <tr>
            <td><%= brs.getString("movieTitle") %></td>
            <td><%= brs.getString("bundleName") %></td>
            <td><%= brs.getDouble("price") %> EGP</td>
            <td><%= brs.getTimestamp("bookingTime") %></td>
        </tr>
<%
        }
        brs.close();
        bundleStmt.close();
    } catch (Exception e) {
        out.println("<p class='banner banner-error'>Could not load history: " + e.getMessage() + "</p>");
    }
%>
    </table>
    <% if (!anyBundles) { %>
        <p class="empty">No concession purchases yet.</p>
    <% } %>
</main>
<jsp:include page="includes/footer.jsp"/>
</body>
</html>
