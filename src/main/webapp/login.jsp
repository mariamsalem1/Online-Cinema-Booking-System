<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String savedUsername = "";
    Cookie[] cookies = request.getCookies();
    if (cookies != null) {
        for (Cookie cookie : cookies) {
            if ("username".equals(cookie.getName()) && cookie.getValue() != null) {
                savedUsername = cookie.getValue();
                break;
            }
        }
    }
    String userType = request.getParameter("userType");
    boolean adminSelected = "admin".equalsIgnoreCase(userType);
    String error = request.getParameter("error");
    String signup = request.getParameter("signup");
    String adminCreated = request.getParameter("adminCreated");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Sign in | Vintage Cinema</title>
    <jsp:include page="includes/head.jsp"/>
</head>
<body>
<jsp:include page="includes/header.jsp"/>
<div class="auth-wrap">
    <div class="auth-card">
        <p class="kicker">Account</p>
        <h1>Sign in</h1>
        <p class="meta">Use your customer profile to book, or an admin account to manage the house.</p>

        <% if ("1".equals(error)) { %>
            <div class="banner banner-error">Those details did not match. Please try again.</div>
        <% } else if ("admin".equals(error)) { %>
            <div class="banner banner-error">Administrator access is required for that page.</div>
        <% } %>
        <% if ("1".equals(signup)) { %>
            <div class="banner banner-ok">Account created. You can sign in now. New accounts start with 500 EGP.</div>
        <% } %>
        <% if ("1".equals(adminCreated)) { %>
            <div class="banner banner-ok">Administrator account created. Sign in with Admin selected.</div>
        <% } %>

        <form action="LoginServlet" method="post">
            <div class="role-toggle">
                <label>
                    <input type="radio" name="userType" value="customer" <%= adminSelected ? "" : "checked" %>>
                    <span>Customer</span>
                </label>
                <label>
                    <input type="radio" name="userType" value="admin" <%= adminSelected ? "checked" : "" %>>
                    <span>Admin</span>
                </label>
            </div>
            <div class="form-group">
                <label for="username">Username</label>
                <input id="username" type="text" name="username" value="<%= savedUsername.replace("\"", "&quot;") %>" required>
            </div>
            <div class="form-group">
                <label for="password">Password</label>
                <input id="password" type="password" name="password" required>
            </div>
            <label class="check" style="margin-bottom:18px;">
                <input type="checkbox" name="rememberMe" value="true"> Remember username
            </label>
            <button class="btn btn-primary btn-block" type="submit">Continue</button>
        </form>
        <p class="meta" style="margin-top:18px; text-align:center;">
            New here? <a href="signup.jsp">Create an account</a>
        </p>
    </div>
</div>
<jsp:include page="includes/footer.jsp"/>
</body>
</html>
