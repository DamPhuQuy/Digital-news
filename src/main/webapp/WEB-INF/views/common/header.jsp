<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${param.title != null ? param.title : 'FlashEnglish - Học từ vựng tiếng Anh qua Flashcard'}</title>
  <!-- Liên kết file CSS chính với cache-buster để tránh trình duyệt giữ cache cũ -->
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css?v=1.0.1">
</head>
<body>
<jsp:include page="/WEB-INF/views/common/navbar.jsp" />
<main class="main-content">
  <div class="container">
