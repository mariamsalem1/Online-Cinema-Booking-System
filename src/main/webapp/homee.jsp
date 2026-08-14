<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.Date" %>
<%
    String username = (String) session.getAttribute("username");
    if (username == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    Boolean isAdmin = (Boolean) session.getAttribute("isAdmin");
    if (Boolean.TRUE.equals(isAdmin)) {
        response.sendRedirect("admin.jsp");
        return;
    }
    Double balance = (Double) session.getAttribute("balance");
    if (balance == null) balance = 0.0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Home | Vintage Cinema</title>
    <jsp:include page="includes/head.jsp"/>
</head>
<body>
<jsp:include page="includes/header.jsp"/>
<main class="page">
    <p class="kicker">Welcome back</p>
    <h1 class="display">Good evening, <%= username %>.</h1>
    <p class="lede">Your current balance is <strong><%= String.format("%.0f", balance) %> EGP</strong>. Today is <%= new java.text.SimpleDateFormat("EEEE, d MMMM yyyy").format(new Date()) %>.</p>

    <div class="shortcut-grid" style="margin-top:32px;">
        <a class="shortcut" href="Movie.jsp">
            <h3>Now showing</h3>
            <p>Reserve seats for tonight’s programme.</p>
        </a>
        <a class="shortcut" href="commingsoonjsp.jsp">
            <h3>Coming soon</h3>
            <p>Ask to be notified when a title opens.</p>
        </a>
        <a class="shortcut" href="offers.jsp">
            <h3>Offers</h3>
            <p>Combos and midweek prices at the concession.</p>
        </a>
        <a class="shortcut" href="history.jsp">
            <h3>History</h3>
            <p>Review tickets and snacks you have booked.</p>
        </a>
    </div>
</main>
<jsp:include page="includes/footer.jsp"/>
</body>
</html>
