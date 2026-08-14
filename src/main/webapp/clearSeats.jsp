<%@ page import="java.sql.*, classes.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    Boolean isAdmin = (Boolean) session.getAttribute("isAdmin");
    if (isAdmin == null || !isAdmin) {
        response.sendRedirect("login.jsp?error=admin");
        return;
    }
    String msg;
    try (Connection conn = DBConnection.getConnection();
         Statement stmt = conn.createStatement()) {
        int rows = stmt.executeUpdate("DELETE FROM reservations");
        msg = "Cleared " + rows + " reserved seats.";
    } catch (Exception e) {
        msg = "Error: " + e.getMessage();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Clear seats | Vintage Cinema</title>
    <jsp:include page="includes/head.jsp"/>
</head>
<body>
<jsp:include page="includes/header.jsp"/>
<main class="page">
    <div class="receipt">
        <h2><%= msg %></h2>
        <a class="btn btn-primary" href="admin.jsp">Back to dashboard</a>
    </div>
</main>
<jsp:include page="includes/footer.jsp"/>
</body>
</html>
