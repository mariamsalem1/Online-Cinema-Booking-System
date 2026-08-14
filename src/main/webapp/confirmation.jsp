<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (session.getAttribute("username") != null) {
        response.sendRedirect("homee.jsp");
    } else {
        response.sendRedirect("index.jsp");
    }
%>
