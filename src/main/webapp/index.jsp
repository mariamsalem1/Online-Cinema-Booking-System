<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Vintage Cinema</title>
    <jsp:include page="includes/head.jsp"/>
</head>
<body>
<jsp:include page="includes/header.jsp"/>
<main class="page">
    <section class="hero">
        <div>
            <p class="kicker">Online reservations</p>
            <h1 class="display">An evening at the cinema, reserved in minutes.</h1>
            <p class="lede">Choose a film, pick a screen time, select seats, and confirm with your account balance. Quiet halls, gold-lit marquees, and a seat that is actually yours.</p>
            <div class="hero-actions">
                <a class="btn btn-primary" href="Movie.jsp">Browse films</a>
                <a class="btn btn-ghost" href="login.jsp">Sign in</a>
            </div>
        </div>
        <aside class="hero-card">
            <p class="kicker">This week</p>
            <h2>Now showing &amp; coming soon</h2>
            <p class="meta">Customers book seats and snacks. Administrators manage titles, showtimes, and reservations.</p>
            <div class="actions">
                <a class="btn btn-primary" href="login.jsp">Customer login</a>
                <a class="btn btn-ghost" href="login.jsp?userType=admin">Admin login</a>
            </div>
        </aside>
    </section>
</main>
<jsp:include page="includes/footer.jsp"/>
</body>
</html>
