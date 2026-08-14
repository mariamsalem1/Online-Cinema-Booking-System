<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Offers | Vintage Cinema</title>
    <jsp:include page="includes/head.jsp"/>
</head>
<body>
<jsp:include page="includes/header.jsp"/>
<main class="page">
    <p class="kicker">Concessions</p>
    <h1 class="display">This week’s offers</h1>
    <p class="lede">Pair your seats with a tray from the counter. Prices are deducted from your account balance at checkout.</p>

    <div class="grid" style="margin-top:28px;">
        <article class="offer-card">
            <div class="card-body">
                <h3>Matinee seats</h3>
                <p class="meta">Standard ticket 50 EGP</p>
                <p>Every reserved seat is 50 EGP, including weekday afternoons.</p>
            </div>
        </article>
        <article class="offer-card">
            <div class="card-body">
                <h3>Popcorn</h3>
                <p class="meta">40 EGP</p>
                <p>Warm salted popcorn, sized for sharing in the stalls.</p>
            </div>
        </article>
        <article class="offer-card">
            <div class="card-body">
                <h3>Soft drink</h3>
                <p class="meta">25 EGP</p>
                <p>A large fountain drink with your feature.</p>
            </div>
        </article>
        <article class="offer-card">
            <div class="card-body">
                <h3>Combo meal</h3>
                <p class="meta">70 EGP</p>
                <p>Popcorn and a drink together, a little less than buying each apart.</p>
            </div>
        </article>
    </div>
    <div class="actions">
        <a class="btn btn-primary" href="Movie.jsp">Book a film</a>
    </div>
</main>
<jsp:include page="includes/footer.jsp"/>
</body>
</html>
