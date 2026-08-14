<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Coming Soon | Vintage Cinema</title>
    <jsp:include page="includes/head.jsp"/>
</head>
<body>
<jsp:include page="includes/header.jsp"/>
<main class="page">
    <div class="section-title">
        <div>
            <p class="kicker">Preview</p>
            <h2>Coming soon</h2>
        </div>
        <p>Leave your email and we will write when tickets open.</p>
    </div>

    <% if ("1".equals(request.getParameter("notified"))) { %>
        <div class="banner banner-ok">Thank you. We will notify you<%= request.getParameter("movie") != null ? " about " + request.getParameter("movie") : "" %>.</div>
    <% } %>

    <div class="grid">
        <%
            String[][] coming = {
                {"Starfall", "1 August"},
                {"Quantum Drift", "15 August"},
                {"The Silent City", "5 September"},
                {"Chrono Wars", "20 September"},
                {"Whispers in the Dark", "3 October"},
                {"Neon Horizon", "18 October"},
                {"Legends Reborn", "1 November"}
            };
            for (String[] film : coming) {
        %>
        <article class="movie-card">
            <div class="poster-fallback"><%= film[0] %></div>
            <div class="card-body">
                <h3><%= film[0] %></h3>
                <p class="meta">Opens <%= film[1] %></p>
                <button class="btn btn-primary btn-block" type="button" onclick="openModal('<%= film[0].replace("'", "\\'") %>')">Notify me</button>
            </div>
        </article>
        <% } %>
    </div>
</main>

<div id="emailModal" class="modal">
    <div class="modal-content">
        <span class="close" onclick="closeModal()">&times;</span>
        <h2>Notify me for <span id="modalMovieTitle"></span></h2>
        <form action="notify" method="post">
            <input type="hidden" name="movie_title" id="movieTitleInput">
            <div class="form-group">
                <label for="notifyEmail">Email</label>
                <input id="notifyEmail" type="email" name="email" required placeholder="you@example.com">
            </div>
            <button class="btn btn-primary btn-block" type="submit">Send</button>
        </form>
    </div>
</div>

<script>
function openModal(movieTitle) {
    document.getElementById('modalMovieTitle').textContent = movieTitle;
    document.getElementById('movieTitleInput').value = movieTitle;
    document.getElementById('emailModal').classList.add('open');
}
function closeModal() {
    document.getElementById('emailModal').classList.remove('open');
}
window.onclick = function(event) {
    var modal = document.getElementById('emailModal');
    if (event.target === modal) closeModal();
};
</script>
<jsp:include page="includes/footer.jsp"/>
</body>
</html>
