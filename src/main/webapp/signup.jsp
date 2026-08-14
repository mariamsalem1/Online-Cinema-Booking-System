<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Join | Vintage Cinema</title>
    <jsp:include page="includes/head.jsp"/>
</head>
<body>
<jsp:include page="includes/header.jsp"/>
<div class="auth-wrap">
    <div class="auth-card">
        <p class="kicker">Membership</p>
        <h1>Create an account</h1>
        <p class="meta">A new profile starts with 500 EGP credit for tickets and snacks.</p>

        <% if ("1".equals(error)) { %>
            <div class="banner banner-error">Please complete every field and try again.</div>
        <% } else if ("exists".equals(error)) { %>
            <div class="banner banner-error">That username or email is already registered.</div>
        <% } %>

        <form action="SignupServlet" method="post">
            <div class="form-group">
                <label for="username">Username</label>
                <input id="username" type="text" name="username" required>
            </div>
            <div class="form-group">
                <label for="email">Email</label>
                <input id="email" type="email" name="email" required>
            </div>
            <div class="form-group">
                <label for="password">Password</label>
                <input id="password" type="password" name="password" required>
            </div>
            <button class="btn btn-primary btn-block" type="submit">Create account</button>
        </form>
        <p class="meta" style="margin-top:18px; text-align:center;">
            Already a member? <a href="login.jsp">Sign in</a>
        </p>
    </div>
</div>
<jsp:include page="includes/footer.jsp"/>
</body>
</html>
