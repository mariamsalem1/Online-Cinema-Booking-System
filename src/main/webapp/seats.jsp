<%@ page import="java.sql.*, classes.ReservationDAO, classes.DBConnection" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    if (session.getAttribute("username") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String movie = request.getParameter("movie");
    String screen = request.getParameter("screen");
    String time = request.getParameter("time");
    String date = request.getParameter("date");

    int screenId = -1;
    try {
        screenId = Integer.parseInt(screen);
    } catch (Exception ignored) {
    }

    if (movie == null || movie.isBlank() || time == null || date == null || screenId < 1) {
        response.sendRedirect("Movie.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Select seats | Vintage Cinema</title>
    <jsp:include page="includes/head.jsp"/>
</head>
<body>
<jsp:include page="includes/header.jsp"/>
<main class="page">
    <p class="kicker"><%= movie %></p>
    <h1 class="display">Choose your seats</h1>
    <p class="lede">Screen <%= screenId %> · <%= date %> · <%= time %></p>

    <form class="theater" action="chooseBundles.jsp" method="post" onsubmit="return ensureSeats();">
        <div class="screen-bar"></div>
        <div class="screen-label">SCREEN</div>
        <input type="hidden" name="movieTitle" value="<%= movie %>">
        <input type="hidden" name="screen" value="<%= screenId %>">
        <input type="hidden" name="show_time" value="<%= time %>">
        <input type="hidden" name="show_date" value="<%= date %>">

        <div class="seats-grid">
        <%
            try (Connection conn = DBConnection.getConnection()) {
                ReservationDAO dao = new ReservationDAO(conn);
                String[] rows = {"A", "B", "C", "D", "E"};
                for (String row : rows) {
                    for (int num = 1; num <= 8; num++) {
                        String seatId = row + num;
                        boolean reserved = dao.isReserved(movie, screenId, seatId, date, time);
        %>
            <div class="seat-wrap">
                <input type="checkbox" id="<%= seatId %>" name="seats" value="<%= seatId %>"
                       class="seat-checkbox" <%= reserved ? "disabled" : "" %> />
                <label for="<%= seatId %>" class="seat-label"><%= seatId %></label>
            </div>
        <%
                    }
                }
            } catch (Exception e) {
                out.println("<p class='banner banner-error'>Could not load seats: " + e.getMessage() + "</p>");
            }
        %>
        </div>
        <div class="legend">
            <span><i class="swatch" style="background:#2f6b4f;"></i> Available</span>
            <span><i class="swatch" style="background:#c9a227;"></i> Selected</span>
            <span><i class="swatch" style="background:#3a3a46;"></i> Taken</span>
        </div>
        <p id="seatError" class="banner banner-error" style="display:none;">Select at least one seat to continue.</p>
        <button class="btn btn-primary btn-block" type="submit">Continue to concessions</button>
    </form>
</main>
<script>
function ensureSeats() {
    var checked = document.querySelectorAll('input[name="seats"]:checked').length;
    var err = document.getElementById('seatError');
    if (checked === 0) {
        err.style.display = 'block';
        return false;
    }
    return true;
}
</script>
<jsp:include page="includes/footer.jsp"/>
</body>
</html>
