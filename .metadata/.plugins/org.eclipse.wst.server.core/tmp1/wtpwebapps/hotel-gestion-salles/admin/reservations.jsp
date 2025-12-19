<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.hotel.dao.ReservationDAO" %>
<%@ page import="com.hotel.beans.Reservation" %>
<%@ page import="com.hotel.dao.SalleDAO" %>
<%@ page import="com.hotel.beans.Salle" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.time.LocalDateTime" %>
<%@ page import="com.hotel.dao.UserDAO" %>
<%@ page import="com.hotel.beans.User" %>
<%
    // Vérification de l'authentification admin
    if (session == null || session.getAttribute("user") == null 
        || !"admin".equals(session.getAttribute("userRole"))) {
        response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
        return;
    }
    
    // Récupérer les réservations
    ReservationDAO reservationDAO = new ReservationDAO();
    SalleDAO salleDAO = new SalleDAO();
    UserDAO userDAO = new UserDAO();
    
    List<Reservation> toutesReservations = reservationDAO.getAllReservations();
    List<Reservation> reservationsEnAttente = reservationDAO.getReservationsByStatus("en_attente");
    List<Reservation> reservationsConfirmees = reservationDAO.getReservationsByStatus("confirmée");
    List<Reservation> reservationsAnnulees = reservationDAO.getReservationsByStatus("annulée");
    
    int totalEnAttente = reservationsEnAttente.size();
    int urgentes = 0;
    
    LocalDateTime maintenant = LocalDateTime.now();
    for (Reservation res : reservationsEnAttente) {
        if (res.getDateDebut().isBefore(maintenant.plusHours(24))) {
            urgentes++;
        }
    }
    
    List<Salle> toutesSalles = salleDAO.getAllSalles();
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy HH:mm");
    SimpleDateFormat dateOnlyFormat = new SimpleDateFormat("dd/MM/yyyy");
    SimpleDateFormat timeFormat = new SimpleDateFormat("HH:mm");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Validation des Réservations - Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.8.1/font/bootstrap-icons.css">
    <style>
        :root {
            --primary-color: #4361ee;
            --success-color: #4cc9f0;
            --warning-color: #f72585;
            --danger-color: #7209b7;
        }
        
        body {
            padding-top: 70px;
            background: #f8f9fa;
        }
        
        .sidebar {
            background: #343a40;
            color: white;
            min-height: calc(100vh - 70px);
        }
        
        .main-content {
            background: white;
            min-height: calc(100vh - 70px);
        }
        
        .stats-card {
            background: white;
            border-radius: 10px;
            padding: 20px;
            box-shadow: 0 3px 10px rgba(0,0,0,0.1);
            transition: transform 0.3s;
        }
        
        .stats-card:hover {
            transform: translateY(-5px);
        }
        
        .reservation-card {
            background: white;
            border-radius: 10px;
            padding: 20px;
            margin-bottom: 20px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
            border: 2px solid transparent;
            transition: all 0.3s;
            position: relative;
        }
        
        .reservation-card:hover {
            border-color: var(--primary-color);
        }
        
        .reservation-card.urgent {
            border-left: 5px solid var(--warning-color);
        }
        
        .user-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary-color), var(--success-color));
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
        }
        
        .filter-btn {
            background: white;
            border: 2px solid #e9ecef;
            border-radius: 25px;
            padding: 8px 20px;
            margin: 0 5px;
            transition: all 0.3s;
        }
        
        .filter-btn.active {
            background: var(--primary-color);
            color: white;
            border-color: var(--primary-color);
        }
    </style>
</head>
<body>
<nav class="navbar navbar-expand-lg navbar-dark bg-dark fixed-top">
    <div class="container">
        <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/admin/dashboard.jsp">
            <i class="bi bi-building me-2"></i>Hotel Grand Luxe 
            <span class="badge bg-warning ms-2">Admin</span>
        </a>
        <div class="d-flex align-items-center">
            <div class="dropdown">
                <button class="btn btn-outline-light dropdown-toggle d-flex align-items-center" 
                        type="button" data-bs-toggle="dropdown">
                    <div class="user-avatar me-2">
                        <%= session.getAttribute("userNom") != null ? 
                            ((String)session.getAttribute("userNom")).charAt(0) : "A" %>
                    </div>
                    <span><%= session.getAttribute("userNom") != null ? 
                          session.getAttribute("userNom") : "Admin" %></span>
                </button>
                <ul class="dropdown-menu dropdown-menu-end">
                    <li><a class="dropdown-item" href="${pageContext.request.contextPath}/admin/dashboard.jsp">
                        <i class="bi bi-speedometer2 me-2"></i>Tableau de bord</a></li>
                    <li><hr class="dropdown-divider"></li>
                    <li><a class="dropdown-item text-danger" 
                           href="${pageContext.request.contextPath}/auth?action=logout">
                        <i class="bi bi-box-arrow-right me-2"></i>Déconnexion</a></li>
                </ul>
            </div>
        </div>
    </div>
</nav>

<div class="container-fluid">
    <div class="row">
        <!-- Sidebar -->
        <div class="col-md-3 col-lg-2 sidebar d-none d-md-block">
            <div class="position-sticky pt-5">
                <ul class="nav flex-column">
                    <li class="nav-item mb-2">
                        <a class="nav-link" href="${pageContext.request.contextPath}/admin/dashboard.jsp">
                            <i class="bi bi-speedometer2 me-2"></i>Tableau de bord
                        </a>
                    </li>
                    <li class="nav-item mb-2">
                        <a class="nav-link" href="${pageContext.request.contextPath}/admin/salles.jsp">
                            <i class="bi bi-door-open me-2"></i>Gestion des Salles
                        </a>
                    </li>
                    <li class="nav-item mb-2">
                        <a class="nav-link active" href="${pageContext.request.contextPath}/admin/reservations.jsp">
                            <i class="bi bi-calendar-check me-2"></i>Réservations
                            <% if (totalEnAttente > 0) { %>
                            <span class="badge bg-warning rounded-pill ms-1"><%= totalEnAttente %></span>
                            <% } %>
                        </a>
                    </li>
                    <li class="nav-item mb-2">
                        <a class="nav-link" href="${pageContext.request.contextPath}/admin/users.jsp">
                            <i class="bi bi-people me-2"></i>Utilisateurs
                        </a>
                    </li>
                </ul>
            </div>
        </div>

        <!-- Main Content -->
        <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content pt-4">
            <!-- Header -->
            <div class="d-flex justify-content-between align-items-center mb-4">
                <div>
                    <h1 class="h3 mb-0">
                        <i class="bi bi-clipboard-check me-2"></i>Validation des Réservations
                    </h1>
                    <p class="text-muted mb-0">Gérez les réservations en attente</p>
                </div>
            </div>

            <!-- Stats Cards -->
            <div class="row mb-4">
                <div class="col-md-3">
                    <div class="stats-card">
                        <div class="d-flex align-items-center">
                            <div class="me-3">
                                <div class="rounded-circle bg-primary bg-opacity-10 p-3">
                                    <i class="bi bi-clock-history text-primary" style="font-size: 1.5rem;"></i>
                                </div>
                            </div>
                            <div>
                                <h6 class="text-muted mb-1">En attente</h6>
                                <h2 class="mb-0 text-warning"><%= totalEnAttente %></h2>
                                <small class="text-muted"><%= urgentes %> urgentes</small>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="col-md-3">
                    <div class="stats-card">
                        <div class="d-flex align-items-center">
                            <div class="me-3">
                                <div class="rounded-circle bg-success bg-opacity-10 p-3">
                                    <i class="bi bi-check-circle text-success" style="font-size: 1.5rem;"></i>
                                </div>
                            </div>
                            <div>
                                <h6 class="text-muted mb-1">Confirmées</h6>
                                <h2 class="mb-0 text-success"><%= reservationsConfirmees.size() %></h2>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="col-md-3">
                    <div class="stats-card">
                        <div class="d-flex align-items-center">
                            <div class="me-3">
                                <div class="rounded-circle bg-danger bg-opacity-10 p-3">
                                    <i class="bi bi-x-circle text-danger" style="font-size: 1.5rem;"></i>
                                </div>
                            </div>
                            <div>
                                <h6 class="text-muted mb-1">Annulées</h6>
                                <h2 class="mb-0 text-danger"><%= reservationsAnnulees.size() %></h2>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="col-md-3">
                    <div class="stats-card">
                        <div class="d-flex align-items-center">
                            <div class="me-3">
                                <div class="rounded-circle bg-info bg-opacity-10 p-3">
                                    <i class="bi bi-calendar-week text-info" style="font-size: 1.5rem;"></i>
                                </div>
                            </div>
                            <div>
                                <h6 class="text-muted mb-1">Total</h6>
                                <h2 class="mb-0 text-info"><%= toutesReservations.size() %></h2>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Filtres -->
            <div class="row mb-4">
                <div class="col-12">
                    <div class="card">
                        <div class="card-body">
                            <div class="d-flex flex-wrap align-items-center">
                                <span class="me-3 fw-bold">Filtrer:</span>
                                <div class="d-flex flex-wrap">
                                    <button class="filter-btn active mb-2" onclick="filterBy('all')">
                                        Toutes (<%= totalEnAttente %>)
                                    </button>
                                    <button class="filter-btn mb-2" onclick="filterBy('urgent')">
                                        <i class="bi bi-alarm me-1"></i>Urgentes (<%= urgentes %>)
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Réservations en attente -->
            <div class="row">
                <div class="col-12">
                    <% if (reservationsEnAttente.isEmpty()) { %>
                        <div class="text-center py-5">
                            <div class="mb-3">
                                <i class="bi bi-check-circle-fill text-success" style="font-size: 4rem;"></i>
                            </div>
                            <h4 class="text-muted">Aucune réservation en attente</h4>
                            <p class="text-muted">Toutes les réservations sont traitées.</p>
                        </div>
                    <% } else { %>
                        <div class="row" id="reservationsContainer">
                            <% for (Reservation reservation : reservationsEnAttente) {
                                boolean isUrgent = reservation.getDateDebut().isBefore(LocalDateTime.now().plusHours(24));
                                long heures = java.time.Duration.between(reservation.getDateDebut(), reservation.getDateFin()).toHours();
                                double montant = heures * 50;
                                
                                User user = userDAO.getUserById(reservation.getUserId());
                                String nomClient = user != null ? user.getNom() : "Client #" + reservation.getUserId();
                                String initiale = nomClient != null && !nomClient.isEmpty() ? nomClient.substring(0, 1) : "C";
                                
                                Salle salle = salleDAO.getSalleById(reservation.getSalleId());
                                String nomSalle = salle != null ? salle.getNom() : "Salle #" + reservation.getSalleId();
                            %>
                            <div class="col-md-6 col-lg-4 mb-3 reservation-item" data-id="<%= reservation.getId() %>" data-urgent="<%= isUrgent %>">
                                <div class="reservation-card <%= isUrgent ? "urgent" : "" %>">
                                    <div class="d-flex justify-content-between align-items-start mb-3">
                                        <div>
                                            <h6 class="mb-1">Réservation #<%= reservation.getId() %></h6>
                                            <small class="text-muted">
                                                <%= dateFormat.format(java.sql.Timestamp.valueOf(reservation.getCreatedAt())) %>
                                            </small>
                                        </div>
                                        <div class="form-check">
                                            <input class="form-check-input reservation-check" type="checkbox" value="<%= reservation.getId() %>">
                                        </div>
                                    </div>
                                    <div class="d-flex align-items-center mb-3">
                                        <div class="user-avatar me-3">
                                            <%= initiale %>
                                        </div>
                                        <div>
                                            <h6 class="mb-0"><%= nomClient %></h6>
                                            <small class="text-muted">ID: <%= reservation.getUserId() %></small>
                                        </div>
                                    </div>
                                    <div class="mb-3">
                                        <div class="d-flex justify-content-between mb-2">
                                            <span><i class="bi bi-door-open me-2"></i>Salle:</span>
                                            <strong><%= nomSalle %></strong>
                                        </div>
                                        <div class="d-flex justify-content-between mb-2">
                                            <span><i class="bi bi-calendar me-2"></i>Date:</span>
                                            <strong><%= dateOnlyFormat.format(java.sql.Timestamp.valueOf(reservation.getDateDebut())) %></strong>
                                        </div>
                                        <div class="d-flex justify-content-between mb-2">
                                            <span><i class="bi bi-clock me-2"></i>Horaire:</span>
                                            <strong><%= timeFormat.format(java.sql.Timestamp.valueOf(reservation.getDateDebut())) %> - 
                                                   <%= timeFormat.format(java.sql.Timestamp.valueOf(reservation.getDateFin())) %></strong>
                                        </div>
                                        <div class="d-flex justify-content-between">
                                            <span><i class="bi bi-cash-coin me-2"></i>Montant estimé:</span>
                                            <strong class="text-primary"><%= String.format("%.2f", montant) %> €</strong>
                                        </div>
                                    </div>
                                    <% if (reservation.getMotif() != null && !reservation.getMotif().isEmpty()) { %>
                                    <div class="mb-3">
                                        <small class="text-muted d-block mb-1">Motif:</small>
                                        <p class="mb-0" style="font-size: 0.9rem;">
                                            <%= reservation.getMotif().length() > 80 ? reservation.getMotif().substring(0, 80) + "..." : reservation.getMotif() %>
                                        </p>
                                    </div>
                                    <% } %>

                                    <!-- Actions -->
                                    <div class="d-flex justify-content-between pt-3 border-top">
                                        <div>
                                            <form method="get" action="${pageContext.request.contextPath}/reservation">
                                                <input type="hidden" name="action" value="details">
                                                <input type="hidden" name="id" value="<%= reservation.getId() %>">
                                                <button type="submit" class="btn btn-sm btn-outline-info">
                                                    <i class="bi bi-eye me-1"></i>Détails
                                                </button>
                                            </form>
                                        </div>
                                        <div class="d-flex">
                                            <form method="post" action="${pageContext.request.contextPath}/reservation" class="me-2">
                                                <input type="hidden" name="action" value="cancel">
                                                <input type="hidden" name="id" value="<%= reservation.getId() %>">
                                                <button type="submit" class="btn btn-sm btn-outline-danger">
                                                    <i class="bi bi-x-circle"></i> Refuser
                                                </button>
                                            </form>
                                            <form method="post" action="${pageContext.request.contextPath}/reservation">
                                                <input type="hidden" name="action" value="confirm">
                                                <input type="hidden" name="id" value="<%= reservation.getId() %>">
                                                <button type="submit" class="btn btn-sm btn-outline-success">
                                                    <i class="bi bi-check-circle"></i> Valider
                                                </button>
                                            </form>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <% } %>
                        </div>
                    <% } %>
                </div>
            </div>
        </main>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function filterBy(type) {
        const buttons = document.querySelectorAll('.filter-btn');
        buttons.forEach(b => b.classList.remove('active'));
        
        if (type === 'all') {
            document.querySelector('.filter-btn:nth-child(1)').classList.add('active');
            document.querySelectorAll('.reservation-item').forEach(r => r.style.display = 'block');
        } else if (type === 'urgent') {
            document.querySelector('.filter-btn:nth-child(2)').classList.add('active');
            document.querySelectorAll('.reservation-item').forEach(r => {
                r.style.display = r.dataset.urgent === 'true' ? 'block' : 'none';
            });
        }
    }
</script>
</body>
</html>
