<%@ page pageEncoding="UTF-8" %>
<%
    String navUser = (String) session.getAttribute("username");
    Boolean navAdmin = (Boolean) session.getAttribute("isAdmin");
    if (navAdmin == null) navAdmin = Boolean.FALSE;
    String path = request.getServletPath();
    String homeLink = navUser == null ? "index.jsp" : (navAdmin ? "admin.jsp" : "homee.jsp");
%>
<header class="site-header">
    <a class="logo" href="<%= homeLink %>">Vintage <span>Cinema</span></a>
    <nav class="nav-links">
        <% if (navAdmin) { %>
            <a class="<%= path.contains("admin") ? "active" : "" %>" href="admin.jsp">Dashboard</a>
            <a href="Movie.jsp">Movies</a>
            <span class="nav-user"><%= navUser %></span>
            <a href="LogoutServlet">Sign out</a>
        <% } else { %>
            <a class="<%= path.contains("Movie") || path.contains("Showtime") || path.contains("seats") ? "active" : "" %>" href="Movie.jsp">Now Showing</a>
            <a class="<%= path.contains("commingsoon") ? "active" : "" %>" href="commingsoonjsp.jsp">Coming Soon</a>
            <a class="<%= path.contains("offers") ? "active" : "" %>" href="offers.jsp">Offers</a>
            <% if (navUser != null) { %>
                <a class="<%= path.contains("history") ? "active" : "" %>" href="history.jsp">History</a>
                <span class="nav-user"><%= navUser %></span>
                <a href="LogoutServlet">Sign out</a>
            <% } else { %>
                <a href="login.jsp">Sign in</a>
                <a href="signup.jsp">Join</a>
            <% } %>
        <% } %>
    </nav>
</header>
