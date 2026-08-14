<%@ page import="java.util.*, java.sql.*, classes.DBConnection, classes.GmailSender, classes.ReservationDAO" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String username = (String) session.getAttribute("username");
    if (username == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    Double balanceObj = (Double) session.getAttribute("balance");
    if (balanceObj == null) {
        Cookie[] cookies = request.getCookies();
        if (cookies != null) {
            for (Cookie cookie : cookies) {
                if ("userBalance".equals(cookie.getName())) {
                    try { balanceObj = Double.parseDouble(cookie.getValue()); } catch (NumberFormatException ignored) {}
                    break;
                }
            }
        }
    }
    if (balanceObj == null) {
        balanceObj = 0.0;
    }

    String[] selectedSeats = request.getParameterValues("seats");
    String[] selectedBundles = request.getParameterValues("bundles");
    String movieTitle = request.getParameter("movieTitle");
    String screen = request.getParameter("screen");
    String date = request.getParameter("show_date");
    String time = request.getParameter("show_time");
    String userEmail = (String) session.getAttribute("userEmail");
    Integer userId = (Integer) session.getAttribute("userID");

    String pageError = null;
    int seatPrice = 50;
    int seatCost = 0;
    int bundleCost = 0;
    int totalCost = 0;
    double balance = balanceObj;

    if (selectedSeats == null || selectedSeats.length == 0 || movieTitle == null || screen == null || date == null || time == null) {
        pageError = "Booking details were incomplete. Please choose seats again.";
    } else {
        int screenId;
        try {
            screenId = Integer.parseInt(screen);
        } catch (NumberFormatException e) {
            pageError = "The screen number was invalid.";
            screenId = -1;
        }

        if (pageError == null) {
            seatCost = selectedSeats.length * seatPrice;
            try (Connection conn = DBConnection.getConnection()) {
                if (selectedBundles != null) {
                    PreparedStatement ps = conn.prepareStatement("SELECT price FROM Bundles WHERE name = ?");
                    for (String bundle : selectedBundles) {
                        ps.setString(1, bundle);
                        ResultSet rs = ps.executeQuery();
                        if (rs.next()) {
                            bundleCost += rs.getInt("price");
                        }
                        rs.close();
                    }
                    ps.close();
                }

                totalCost = seatCost + bundleCost;
                if (balance < totalCost) {
                    pageError = "There is not enough balance for this booking. Tickets are 50 EGP each.";
                } else {
                    java.sql.Time sqlTime = ReservationDAO.parseSqlTime(time);
                    java.sql.Date sqlDate = java.sql.Date.valueOf(date);

                    String insertSql = "INSERT INTO reservations (username, movie, screen, seat, show_date, show_time) VALUES (?, ?, ?, ?, ?, ?)";
                    PreparedStatement insertStmt = conn.prepareStatement(insertSql);
                    for (String seat : selectedSeats) {
                        try {
                            insertStmt.setString(1, username);
                            insertStmt.setString(2, movieTitle);
                            insertStmt.setInt(3, screenId);
                            insertStmt.setString(4, seat);
                            insertStmt.setDate(5, sqlDate);
                            insertStmt.setTime(6, sqlTime);
                            insertStmt.executeUpdate();
                        } catch (SQLIntegrityConstraintViolationException ignored) {
                            // Seat already taken; skip duplicate.
                        }
                    }
                    insertStmt.close();

                    if (selectedBundles != null) {
                        PreparedStatement bundleStmt = conn.prepareStatement(
                                "INSERT INTO BundleBookings (username, movieTitle, bundleName, price, bookingTime) VALUES (?, ?, ?, ?, NOW())");
                        PreparedStatement priceStmt = conn.prepareStatement("SELECT price FROM Bundles WHERE name = ?");
                        for (String bundle : selectedBundles) {
                            double price = 0;
                            priceStmt.setString(1, bundle);
                            ResultSet prs = priceStmt.executeQuery();
                            if (prs.next()) price = prs.getDouble("price");
                            prs.close();
                            bundleStmt.setString(1, username);
                            bundleStmt.setString(2, movieTitle);
                            bundleStmt.setString(3, bundle);
                            bundleStmt.setDouble(4, price);
                            bundleStmt.executeUpdate();
                        }
                        bundleStmt.close();
                        priceStmt.close();
                    }

                    if (userId != null) {
                        PreparedStatement showStmt = conn.prepareStatement(
                                "SELECT s.showtimeID FROM Showtimes s JOIN Movies m ON s.movieID = m.movieID " +
                                "WHERE m.title = ? AND s.screenID = ? AND s.showDate = ? LIMIT 1");
                        showStmt.setString(1, movieTitle);
                        showStmt.setInt(2, screenId);
                        showStmt.setDate(3, sqlDate);
                        ResultSet srs = showStmt.executeQuery();
                        if (srs.next()) {
                            int showtimeId = srs.getInt("showtimeID");
                            PreparedStatement bookStmt = conn.prepareStatement(
                                    "INSERT INTO Bookings (userID, showtimeID, totalPrice) VALUES (?, ?, ?)");
                            bookStmt.setInt(1, userId);
                            bookStmt.setInt(2, showtimeId);
                            bookStmt.setDouble(3, totalCost);
                            bookStmt.executeUpdate();
                            bookStmt.close();
                        }
                        srs.close();
                        showStmt.close();
                    }

                    balance -= totalCost;
                    PreparedStatement balStmt = conn.prepareStatement("UPDATE Users SET balance = ? WHERE name = ?");
                    balStmt.setDouble(1, balance);
                    balStmt.setString(2, username);
                    balStmt.executeUpdate();
                    balStmt.close();

                    session.setAttribute("balance", balance);
                    Cookie balanceCookie = new Cookie("userBalance", String.valueOf(balance));
                    balanceCookie.setMaxAge(60 * 60 * 24);
                    response.addCookie(balanceCookie);

                    if (userEmail != null && !userEmail.isBlank()) {
                        String bundleText = selectedBundles != null ? String.join(", ", selectedBundles) : "None";
                        String content = "Hello " + username + ",\n\n"
                                + "Your booking at Vintage Cinema is confirmed.\n\n"
                                + "Movie: " + movieTitle + "\n"
                                + "Screen: " + screen + "\n"
                                + "Date: " + date + "\n"
                                + "Time: " + time + "\n"
                                + "Seats: " + String.join(", ", selectedSeats) + "\n"
                                + "Bundles: " + bundleText + "\n"
                                + "Total: " + totalCost + " EGP\n\n"
                                + "We look forward to seeing you.";
                        try {
                            GmailSender.send(userEmail, "Vintage Cinema booking confirmation", content);
                        } catch (Exception ignored) {
                        }
                    }
                }
            } catch (Exception e) {
                pageError = "Could not complete the booking: " + e.getMessage();
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Confirmation | Vintage Cinema</title>
    <jsp:include page="includes/head.jsp"/>
</head>
<body>
<jsp:include page="includes/header.jsp"/>
<main class="page">
    <div class="receipt">
        <% if (pageError != null) { %>
            <h2>Booking not completed</h2>
            <p><%= pageError %></p>
            <a class="btn btn-primary" href="Movie.jsp">Return to films</a>
        <% } else { %>
            <p class="kicker">Receipt</p>
            <h2>Booking confirmed</h2>
            <p><strong>Film:</strong> <%= movieTitle %></p>
            <p><strong>Screen:</strong> <%= screen %></p>
            <p><strong>Date:</strong> <%= date %></p>
            <p><strong>Time:</strong> <%= time %></p>
            <p><strong>Seats:</strong> <%= String.join(", ", selectedSeats) %></p>
            <p><strong>Concessions:</strong> <%= selectedBundles != null ? String.join(", ", selectedBundles) : "None" %></p>
            <p><strong>Seats:</strong> <%= seatCost %> EGP</p>
            <p><strong>Snacks:</strong> <%= bundleCost %> EGP</p>
            <p class="total"><strong>Total <%= totalCost %> EGP</strong><br>
                Remaining balance: <%= String.format("%.0f", balance) %> EGP</p>
            <div class="actions">
                <a class="btn btn-primary" href="homee.jsp">Back to home</a>
                <a class="btn btn-ghost" href="history.jsp">View history</a>
            </div>
        <% } %>
    </div>
</main>
<jsp:include page="includes/footer.jsp"/>
</body>
</html>
