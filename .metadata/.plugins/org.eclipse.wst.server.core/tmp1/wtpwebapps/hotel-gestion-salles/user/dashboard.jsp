<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.hotel.dao.ReservationDAO" %>
<%@ page import="com.hotel.dao.SalleDAO" %>
<%@ page import="com.hotel.beans.Reservation" %>
<%@ page import="com.hotel.beans.Salle" %>
<%@ page import="com.hotel.beans.User" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%
    // Vérification de l'authentification
    User user = (User) session.getAttribute("user");
    if (session == null || user == null) {
        response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
        return;
    }
    
    String userName = user.getNom() != null ? user.getNom() : "Utilisateur";
    
    // Récupérer les données depuis la base
    ReservationDAO reservationDAO = new ReservationDAO();
    SalleDAO salleDAO = new SalleDAO();
    
    // Récupérer les réservations de l'utilisateur
    List<Reservation> userReservations = reservationDAO.getUserReservations(user.getId());
    // Calculer les statistiques
    int reservationsActives = 0;
    int reservationsPassees = 0;
    String prochaineReservation = "Aucune";
    java.util.Date prochaineDate = null;
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy HH:mm");
    SimpleDateFormat dateOnlyFormat = new SimpleDateFormat("dd/MM/yyyy");
    java.util.Date maintenant = new java.util.Date();
    
    for (Reservation res : userReservations) {
        java.util.Date dateRes = java.sql.Timestamp.valueOf(res.getDateDebut());
        String statut = res.getStatut();
        
        if ("confirmée".equalsIgnoreCase(statut)) {
            if (dateRes.after(maintenant)) {
                reservationsActives++;
                if (prochaineDate == null || dateRes.before(prochaineDate)) {
                    prochaineDate = dateRes;
                    prochaineReservation = dateOnlyFormat.format(dateRes);
                }
            } else {
                reservationsPassees++;
            }
        }
    }
    
    // Récupérer les prochaines réservations (limité à 5)
    List<Reservation> prochainesReservations = userReservations.stream()
        .filter(r -> "confirmée".equalsIgnoreCase(r.getStatut()))
        .filter(r -> java.sql.Timestamp.valueOf(r.getDateDebut()).after(maintenant))
        .sorted((r1, r2) -> r1.getDateDebut().compareTo(r2.getDateDebut()))
        .limit(5)
        .collect(java.util.stream.Collectors.toList());
    
    // Récupérer les salles disponibles
    List<Salle> sallesDisponibles = salleDAO.getAllSalles().stream()
        .filter(Salle::isDisponible)
        .limit(3)
        .collect(java.util.stream.Collectors.toList());
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tableau de bord - Hotel Grand Luxe</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.8.1/font/bootstrap-icons.css">
    <style>
        body {
            padding-top: 70px;
            background-color: #f8f9fa;
        }
        
        .sidebar {
            background-color: #343a40;
            color: white;
            min-height: calc(100vh - 70px);
            padding: 0;
            box-shadow: 2px 0 5px rgba(0,0,0,0.1);
        }
        
        .sidebar .nav-link {
            color: #adb5bd;
            padding: 15px 20px;
            border-left: 4px solid transparent;
            transition: all 0.3s;
            text-decoration: none;
        }
        
        .sidebar .nav-link:hover,
        .sidebar .nav-link.active {
            color: white;
            background-color: #495057;
            border-left-color: #0d6efd;
        }
        
        .sidebar .nav-link i {
            margin-right: 10px;
            width: 20px;
            text-align: center;
        }
        
        .main-content {
            padding: 20px;
            background-color: white;
            min-height: calc(100vh - 70px);
        }
        
        .stats-card {
            background: white;
            border-radius: 10px;
            padding: 20px;
            box-shadow: 0 3px 10px rgba(0,0,0,0.1);
            transition: transform 0.3s;
            height: 100%;
        }
        
        .stats-card:hover {
            transform: translateY(-5px);
        }
        
        .stats-icon {
            width: 50px;
            height: 50px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
        }
        
        .salle-card {
            transition: transform 0.3s;
            height: 100%;
        }
        
        .salle-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }
        
        .salle-image {
            height: 200px;
            object-fit: cover;
        }
        
        .badge-statut {
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
        }
        
        .badge-confirmee {
            background-color: #28a745;
            color: white;
        }
        
        .badge-attente {
            background-color: #ffc107;
            color: #212529;
        }
        
        .badge-annulee {
            background-color: #dc3545;
            color: white;
        }
        
        @media (max-width: 768px) {
            .sidebar {
                min-height: auto;
                position: static;
            }
            
            .main-content {
                padding-top: 0;
            }
        }
    </style>
</head>
<body>
    <nav class="navbar navbar-expand-lg navbar-dark bg-dark fixed-top">
        <div class="container">
            <a class="navbar-brand" href="${pageContext.request.contextPath}/user/dashboard.jsp">
                <i class="bi bi-building"></i> Hotel Grand Luxe
            </a>
            <div class="navbar-nav ms-auto">
                <span class="nav-link">Bonjour, <%= userName %></span>
                <a class="nav-link" href="${pageContext.request.contextPath}/auth?action=logout">
                    <i class="bi bi-box-arrow-right"></i> Déconnexion
                </a>
            </div>
        </div>
    </nav>

    <div class="container-fluid">
        <div class="row">
            <div class="col-md-3 col-lg-2 sidebar">
                <div class="position-sticky pt-3">
                    <ul class="nav flex-column">
                        <li class="nav-item">
                            <a class="nav-link active" href="${pageContext.request.contextPath}/user/dashboard.jsp">
                                <i class="bi bi-speedometer2"></i> Tableau de bord
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/user/mes-reservations.jsp">
                                <i class="bi bi-calendar-check"></i> Mes réservations
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/user/new-reservation.jsp">
                                <i class="bi bi-plus-circle"></i> Nouvelle réservation
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/index.jsp">
                                <i class="bi bi-house"></i> Retour au site
                            </a>
                        </li>
                    </ul>
                </div>
            </div>

            <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content">
                <!-- Messages d'alerte -->
                <% 
                    String success = request.getParameter("success");
                    String error = request.getParameter("error");
                    if (success != null) {
                %>
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <i class="bi bi-check-circle me-2"></i> <%= success %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
                <%
                    }
                    if (error != null) {
                %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <i class="bi bi-exclamation-triangle me-2"></i> <%= error %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
                <%
                    }
                %>
                
                <div class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-3 border-bottom">
                    <h1 class="h2">Tableau de bord Utilisateur</h1>
                    <div class="btn-toolbar mb-2 mb-md-0">
                        <a href="${pageContext.request.contextPath}/user/new-reservation.jsp" 
                           class="btn btn-primary">
                            <i class="bi bi-plus-circle me-1"></i>Nouvelle réservation
                        </a>
                    </div>
                </div>

                <!-- Bienvenue -->
                <div class="row mb-4">
                    <div class="col-12">
                        <div class="card bg-primary text-white">
                            <div class="card-body">
                                <div class="row align-items-center">
                                    <div class="col-md-8">
                                        <h3 class="mb-3">Bienvenue, <%= userName %> !</h3>
                                        <p class="mb-0">Gérez facilement vos réservations de salles dans l'hôtel Grand Luxe.</p>
                                    </div>
                                    <div class="col-md-4 text-end">
                                        <i class="bi bi-building display-4 opacity-50"></i>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Stats -->
                <div class="row mb-4">
                    <div class="col-md-4">
                        <div class="stats-card">
                            <div class="card-body">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <h6 class="text-muted mb-1">Réservations actives</h6>
                                        <h3 class="mb-0"><%= reservationsActives %></h3>
                                    </div>
                                    <div class="stats-icon bg-primary text-white">
                                        <i class="bi bi-calendar-check"></i>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    
                    <div class="col-md-4">
                        <div class="stats-card">
                            <div class="card-body">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <h6 class="text-muted mb-1">Réservations passées</h6>
                                        <h3 class="mb-0"><%= reservationsPassees %></h3>
                                    </div>
                                    <div class="stats-icon bg-success text-white">
                                        <i class="bi bi-clock-history"></i>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    
                    <div class="col-md-4">
                        <div class="stats-card">
                            <div class="card-body">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <h6 class="text-muted mb-1">Prochaine réservation</h6>
                                        <h5 class="mb-0"><%= prochaineReservation %></h5>
                                    </div>
                                    <div class="stats-icon bg-warning text-white">
                                        <i class="bi bi-alarm"></i>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Prochaines réservations -->
                <div class="row mb-4">
                    <div class="col-12">
                        <div class="card">
                            <div class="card-header bg-white d-flex justify-content-between align-items-center">
                                <h5 class="mb-0"><i class="bi bi-calendar3 me-2"></i>Vos prochaines réservations</h5>
                                <a href="${pageContext.request.contextPath}/user/mes-reservations.jsp" 
                                   class="btn btn-sm btn-outline-primary">
                                    Voir toutes
                                </a>
                            </div>
                            <div class="card-body">
                                <% if (prochainesReservations.isEmpty()) { %>
                                <div class="text-center py-5">
                                    <i class="bi bi-calendar-x display-4 text-muted mb-3"></i>
                                    <h5 class="text-muted">Aucune réservation à venir</h5>
                                    <p class="text-muted mb-4">Créez votre première réservation !</p>
                                    <a href="${pageContext.request.contextPath}/user/new-reservation.jsp" 
                                       class="btn btn-primary">
                                        <i class="bi bi-plus-circle me-1"></i>Créer une réservation
                                    </a>
                                </div>
                                <% } else { %>
                                <div class="table-responsive">
                                    <table class="table table-hover">
                                        <thead>
                                            <tr>
                                                <th>Salle</th>
                                                <th>Date et heure</th>
                                                <th>Durée</th>
                                                <th>Montant estimé</th>
                                                <th>Statut</th>
                                                <th>Actions</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <% 
                                                for (Reservation res : prochainesReservations) {
                                                    String statut = res.getStatut();
                                                    String badgeClass = "";
                                                    
                                                    if (statut != null) {
                                                        if (statut.equalsIgnoreCase("confirmée")) {
                                                            badgeClass = "badge-confirmee";
                                                        } else if (statut.equalsIgnoreCase("en attente")) {
                                                            badgeClass = "badge-attente";
                                                        } else if (statut.equalsIgnoreCase("annulée")) {
                                                            badgeClass = "badge-annulee";
                                                        }
                                                    }
                                                    
                                                    // Calculer la durée et le montant
                                                    long heures = java.time.Duration.between(res.getDateDebut(), res.getDateFin()).toHours();
                                                    double montant = heures * 50; // 50€ par heure par défaut
                                            %>
                                            <tr>
                                                <td>
                                                    <strong><%= res.getNom() != null ? res.getNom() : "Salle #" + res.getSalleId() %></strong>
                                                </td>
                                                <td>
                                                    <strong><%= dateFormat.format(java.sql.Timestamp.valueOf(res.getDateDebut())) %></strong><br>
                                                    <small class="text-muted">
                                                        <%= dateFormat.format(java.sql.Timestamp.valueOf(res.getDateFin())) %>
                                                    </small>
                                                </td>
                                                <td><%= heures %> heure(s)</td>
                                                <td><strong><%= String.format("%.2f", montant) %> €</strong></td>
                                                <td>
                                                    <span class="badge-statut <%= badgeClass %>">
                                                        <%= statut != null ? statut : "Inconnu" %>
                                                    </span>
                                                </td>
                                                <td>
                                                    <a href="${pageContext.request.contextPath}/reservation?action=details&id=<%= res.getId() %>" 
                                                       class="btn btn-sm btn-outline-primary">
                                                        <i class="bi bi-eye"></i>
                                                    </a>
                                                    <% if (!"annulée".equalsIgnoreCase(statut)) { %>
                                                    <button class="btn btn-sm btn-outline-danger"
                                                            onclick="confirmCancel(<%= res.getId() %>)">
                                                        <i class="bi bi-x-circle"></i>
                                                    </button>
                                                    <% } %>
                                                </td>
                                            </tr>
                                            <% } %>
                                        </tbody>
                                    </table>
                                </div>
                                <% } %>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Salles disponibles -->
                <div class="row">
                    <div class="col-12">
                        <div class="card">
                            <div class="card-header bg-white d-flex justify-content-between align-items-center">
                                <h5 class="mb-0"><i class="bi bi-door-open me-2"></i>Salles disponibles</h5>
                                <a href="${pageContext.request.contextPath}/user/new-reservation.jsp" 
                                   class="btn btn-sm btn-outline-primary">
                                    Voir toutes les salles
                                </a>
                            </div>
                            <div class="card-body">
                                <% if (sallesDisponibles.isEmpty()) { %>
                                <div class="text-center py-5">
                                    <i class="bi bi-door-closed display-4 text-muted mb-3"></i>
                                    <h5 class="text-muted">Aucune salle disponible pour le moment</h5>
                                    <p class="text-muted">Revenez plus tard pour voir les nouvelles disponibilités.</p>
                                </div>
                                <% } else { %>
                                <div class="row">
                                    <% 
                                        for (Salle salle : sallesDisponibles) {
                                            String imageUrl = salle.getImageUrl();
                                            if (imageUrl == null || imageUrl.isEmpty()) {
                                                imageUrl = "https://via.placeholder.com/300x200?text=" + salle.getNom();
                                            } else if (!imageUrl.startsWith("http")) {
                                                imageUrl = request.getContextPath() + "/" + imageUrl;
                                            }
                                    %>
                                    <div class="col-md-4 mb-3">
                                        <div class="card h-100 salle-card">
                                            <img src="<%= imageUrl %>" 
                                                 class="card-img-top salle-image" 
                                                 alt="<%= salle.getNom() %>"
                                                 onerror="this.src='https://via.placeholder.com/300x200?text=<%= java.net.URLEncoder.encode(salle.getNom(), "UTF-8") %>'">
                                            <div class="card-body">
                                                <h5 class="card-title"><%= salle.getNom() %></h5>
                                                <p class="card-text text-muted">
                                                    <i class="bi bi-people me-1"></i>Capacité: <%= salle.getCapacite() %> personnes
                                                </p>
                                                <p class="card-text">
                                                    <i class="bi bi-currency-euro me-1"></i>
                                                    <%= String.format("%.2f", salle.getPrixHeure()) %> €/heure
                                                </p>
                                                <div class="mb-2">
                                                    <% if (salle.getEquipements() != null && !salle.getEquipements().isEmpty()) { %>
                                                    <small class="text-muted">
                                                        <i class="bi bi-tools me-1"></i>
                                                        <%= salle.getEquipements().length() > 50 ? 
                                                            salle.getEquipements().substring(0, 50) + "..." : 
                                                            salle.getEquipements() %>
                                                    </small>
                                                    <% } %>
                                                </div>
                                                <a href="${pageContext.request.contextPath}/user/new-reservation.jsp?salle_id=<%= salle.getId() %>" 
                                                   class="btn btn-primary btn-sm w-100">
                                                    <i class="bi bi-calendar-plus me-1"></i>Réserver cette salle
                                                </a>
                                            </div>
                                        </div>
                                    </div>
                                    <% } %>
                                </div>
                                <% } %>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Annuler une réservation
        function confirmCancel(id) {
            if (confirm('Êtes-vous sûr de vouloir annuler cette réservation ?')) {
                window.location.href = '${pageContext.request.contextPath}/reservation?action=cancel&id=' + id;
            }
        }
        
        // Mettre à jour l'heure actuelle
        function updateCurrentTime() {
            const now = new Date();
            const options = { 
                weekday: 'long', 
                year: 'numeric', 
                month: 'long', 
                day: 'numeric',
                hour: '2-digit',
                minute: '2-digit'
            };
            const dateStr = now.toLocaleDateString('fr-FR', options);
            
            // Mettre à jour un élément si vous voulez afficher l'heure
            const timeElement = document.getElementById('currentTime');
            if (timeElement) {
                timeElement.textContent = dateStr;
            }
        }
        
        // Mettre à jour toutes les minutes
        updateCurrentTime();
        setInterval(updateCurrentTime, 60000);
        
        // Animation des cartes de stats
        document.addEventListener('DOMContentLoaded', function() {
            const statsCards = document.querySelectorAll('.stats-card');
            statsCards.forEach((card, index) => {
                card.style.opacity = '0';
                card.style.transform = 'translateY(20px)';
                
                setTimeout(() => {
                    card.style.transition = 'opacity 0.5s ease, transform 0.5s ease';
                    card.style.opacity = '1';
                    card.style.transform = 'translateY(0)';
                }, index * 200);
            });
            
            console.log('Tableau de bord utilisateur chargé avec succès');
        });
    </script>
</body>
</html>