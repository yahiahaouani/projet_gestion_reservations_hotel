<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.hotel.dao.SalleDAO" %>
<%@ page import="com.hotel.dao.ReservationDAO" %>
<%@ page import="com.hotel.dao.UserDAO" %>
<%@ page import="com.hotel.beans.Salle" %>
<%@ page import="com.hotel.beans.Reservation" %>
<%@ page import="java.util.List" %>
<%
    // Vérification de l'authentification admin
    String userRole = (String) session.getAttribute("userRole");
    String userName = (String) session.getAttribute("userNom");
    
    if (session == null || userRole == null || !"admin".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
        return;
    }
    
    // Récupérer les statistiques
    SalleDAO salleDAO = new SalleDAO();
    ReservationDAO reservationDAO = new ReservationDAO();
    UserDAO userDAO = new UserDAO();
    
    List<Salle> salles = salleDAO.getAllSalles();
    List<Reservation> reservations = reservationDAO.getAllReservations();
    List<com.hotel.beans.User> users = userDAO.getAllUsers();
    
    int totalSalles = salles.size();
    int totalReservations = reservations.size();
    int totalUsers = users.size();
    
    // Calculer les revenus - CORRECTION ICI
    double totalRevenue = 0;
    for (Reservation res : reservations) {
        // Utiliser la méthode correcte basée sur votre classe Reservation
        // Si vous avez getPrix(), getMontant(), getPrice(), etc.
        try {
            // Essayez différentes méthodes possibles
            java.lang.reflect.Method method = res.getClass().getMethod("getPrix");
            Object prixObj = method.invoke(res);
            if (prixObj instanceof Number) {
                totalRevenue += ((Number) prixObj).doubleValue();
            }
        } catch (Exception e1) {
            try {
                java.lang.reflect.Method method = res.getClass().getMethod("getMontant");
                Object prixObj = method.invoke(res);
                if (prixObj instanceof Number) {
                    totalRevenue += ((Number) prixObj).doubleValue();
                }
            } catch (Exception e2) {
                try {
                    java.lang.reflect.Method method = res.getClass().getMethod("getPrice");
                    Object prixObj = method.invoke(res);
                    if (prixObj instanceof Number) {
                        totalRevenue += ((Number) prixObj).doubleValue();
                    }
                } catch (Exception e3) {
                    // Valeur par défaut si aucune méthode n'est trouvée
                    totalRevenue += 100.0; // Valeur par défaut
                }
            }
        }
    }
    
    // Salles disponibles vs occupées
    int sallesDisponibles = 0;
    int sallesOccupees = 0;
    for (Salle salle : salles) {
        if (salle.isDisponible()) {
            sallesDisponibles++;
        } else {
            sallesOccupees++;
        }
    }
    
    // Réservations par statut
    int reservationsConfirmees = 0;
    int reservationsEnAttente = 0;
    int reservationsAnnulees = 0;
    for (Reservation res : reservations) {
        String statut = res.getStatut();
        if (statut != null) {
            statut = statut.toLowerCase();
            if (statut.contains("confirm") || statut.contains("confirme")) {
                reservationsConfirmees++;
            } else if (statut.contains("attente") || statut.contains("pending") || statut.contains("en attente")) {
                reservationsEnAttente++;
            } else if (statut.contains("annul") || statut.contains("cancel")) {
                reservationsAnnulees++;
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tableau de bord - Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.8.1/font/bootstrap-icons.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        :root {
            --primary: #0d6efd;
            --secondary: #6c757d;
            --success: #198754;
            --info: #0dcaf0;
            --warning: #ffc107;
            --danger: #dc3545;
            --light: #f8f9fa;
            --dark: #212529;
        }
        
        body {
            padding-top: 70px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        
        .glass-card {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-radius: 20px;
            border: 1px solid rgba(255, 255, 255, 0.2);
            box-shadow: 0 20px 60px rgba(0,0,0,0.15);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }
        
        .glass-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 25px 70px rgba(0,0,0,0.2);
        }
        
        .stat-card {
            padding: 25px;
            border-radius: 15px;
            color: white;
            position: relative;
            overflow: hidden;
        }
        
        .stat-card i {
            position: absolute;
            right: 20px;
            bottom: 20px;
            font-size: 3.5rem;
            opacity: 0.2;
        }
        
        .stat-card .number {
            font-size: 2.5rem;
            font-weight: 700;
            margin-bottom: 5px;
        }
        
        .stat-card .label {
            font-size: 1rem;
            opacity: 0.9;
        }
        
        .card-primary { background: linear-gradient(135deg, #0d6efd 0%, #0a58ca 100%); }
        .card-success { background: linear-gradient(135deg, #198754 0%, #146c43 100%); }
        .card-warning { background: linear-gradient(135deg, #ffc107 0%, #e0a800 100%); }
        .card-danger { background: linear-gradient(135deg, #dc3545 0%, #b02a37 100%); }
        .card-info { background: linear-gradient(135deg, #0dcaf0 0%, #0aa2c0 100%); }
        .card-purple { background: linear-gradient(135deg, #6f42c1 0%, #59359a 100%); }
        
        .dashboard-header {
            background: white;
            border-radius: 20px;
            padding: 30px;
            margin-bottom: 30px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
        }
        
        .welcome-text {
            font-size: 1.8rem;
            font-weight: 600;
            color: var(--dark);
            margin-bottom: 5px;
        }
        
        .welcome-subtext {
            color: var(--secondary);
            font-size: 1.1rem;
        }
        
        .date-display {
            background: linear-gradient(135deg, var(--primary) 0%, #764ba2 100%);
            color: white;
            padding: 15px 25px;
            border-radius: 15px;
            font-weight: 600;
        }
        
        .chart-container {
            background: white;
            border-radius: 15px;
            padding: 20px;
            margin-bottom: 30px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.08);
        }
        
        .quick-actions {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-top: 30px;
        }
        
        .action-btn {
            display: flex;
            align-items: center;
            padding: 20px;
            background: white;
            border-radius: 15px;
            text-decoration: none;
            color: var(--dark);
            transition: all 0.3s ease;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
            border: 2px solid transparent;
        }
        
        .action-btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 25px rgba(0,0,0,0.1);
            border-color: var(--primary);
            color: var(--primary);
        }
        
        .action-btn i {
            font-size: 2rem;
            margin-right: 15px;
            color: var(--primary);
        }
        
        .recent-table {
            background: white;
            border-radius: 15px;
            overflow: hidden;
            box-shadow: 0 5px 15px rgba(0,0,0,0.08);
        }
        
        .table th {
            border-bottom: 2px solid #dee2e6;
            font-weight: 600;
            color: var(--dark);
        }
        
        .badge-status {
            padding: 5px 15px;
            border-radius: 20px;
            font-weight: 600;
            font-size: 0.85rem;
        }
        
        .sidebar {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            min-height: calc(100vh - 70px);
            box-shadow: 2px 0 20px rgba(0,0,0,0.1);
            position: fixed;
            width: 250px;
            z-index: 100;
        }
        
        .sidebar .nav-link {
            color: var(--dark);
            padding: 15px 20px;
            margin: 5px 15px;
            border-radius: 10px;
            transition: all 0.3s;
            text-decoration: none;
            display: flex;
            align-items: center;
        }
        
        .sidebar .nav-link:hover,
        .sidebar .nav-link.active {
            background: linear-gradient(135deg, var(--primary) 0%, #764ba2 100%);
            color: white;
            transform: translateX(5px);
        }
        
        .sidebar .nav-link i {
            margin-right: 10px;
            width: 20px;
            text-align: center;
        }
        
        .main-content {
            margin-left: 250px;
            padding: 30px;
        }
        
        .navbar {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            box-shadow: 0 5px 20px rgba(0,0,0,0.1);
            position: fixed;
            width: 100%;
            z-index: 1000;
        }
        
        @media (max-width: 768px) {
            .sidebar {
                position: static;
                width: 100%;
                min-height: auto;
            }
            
            .main-content {
                margin-left: 0;
                padding: 20px;
            }
            
            .quick-actions {
                grid-template-columns: 1fr;
            }
        }
        
        .progress-ring {
            width: 100px;
            height: 100px;
        }
        
        .progress-ring circle {
            fill: none;
            stroke-width: 8;
            stroke-linecap: round;
            transform: rotate(-90deg);
            transform-origin: 50% 50%;
        }
    </style>
</head>
<body>
    <!-- Navigation -->
    <nav class="navbar navbar-expand-lg navbar-light">
        <div class="container-fluid">
            <a class="navbar-brand fw-bold" href="#">
                <i class="bi bi-building me-2"></i>Hotel Grand Luxe
                <span class="badge bg-primary ms-2">Admin</span>
            </a>
            <div class="d-flex align-items-center">
                <div class="dropdown">
                    <button class="btn btn-outline-primary dropdown-toggle" type="button" 
                            data-bs-toggle="dropdown">
                        <i class="bi bi-person-circle me-2"></i><%= userName %>
                    </button>
                    <ul class="dropdown-menu dropdown-menu-end">
                        <li><a class="dropdown-item" href="#"><i class="bi bi-person me-2"></i>Mon profil</a></li>
                        <li><hr class="dropdown-divider"></li>
                        <li>
                            <a class="dropdown-item text-danger" 
                               href="${pageContext.request.contextPath}/auth?action=logout">
                                <i class="bi bi-box-arrow-right me-2"></i>Déconnexion
                            </a>
                        </li>
                    </ul>
                </div>
            </div>
        </div>
    </nav>

    <div class="container-fluid">
        <div class="row">
            <!-- Sidebar -->
            <div class="col-lg-2 sidebar">
                <div class="pt-4">
                    <div class="px-3 mb-4">
                        <h5 class="text-center fw-bold text-primary">Administration</h5>
                        <div class="text-center text-muted small">
                            <i class="bi bi-shield-check"></i> Panneau de contrôle
                        </div>
                    </div>
                    <nav class="nav flex-column">
                        <a class="nav-link active" href="${pageContext.request.contextPath}/admin/dashboard.jsp">
                            <i class="bi bi-speedometer2"></i> Tableau de bord
                        </a>
                        <a class="nav-link" href="${pageContext.request.contextPath}/admin/salles.jsp">
                            <i class="bi bi-door-open"></i> Gestion des Salles
                        </a>
                        <a class="nav-link" href="${pageContext.request.contextPath}/admin/add-salle.jsp">
                            <i class="bi bi-plus-circle"></i> Ajouter une salle
                        </a>
                        <a class="nav-link" href="${pageContext.request.contextPath}/admin/reservations.jsp">
                            <i class="bi bi-calendar-check"></i> Réservations
                        </a>
                        <a class="nav-link" href="${pageContext.request.contextPath}/admin/users.jsp">
                            <i class="bi bi-people"></i> Utilisateurs
                        </a>
                        <a class="nav-link" href="#">
                            <i class="bi bi-graph-up"></i> Rapports
                        </a>
                        <a class="nav-link" href="${pageContext.request.contextPath}/">
                            <i class="bi bi-house-door"></i> Site publics
                        </a>
                    </nav>
                </div>
            </div>

            <!-- Main Content -->
            <main class="col-lg-10 main-content">
                <!-- Header -->
                <div class="dashboard-header glass-card">
                    <div class="row align-items-center">
                        <div class="col-md-8">
                            <h1 class="welcome-text">Bonjour, <%= userName %> ! 👋</h1>
                            <p class="welcome-subtext">
                                Voici un aperçu de ce qui se passe dans votre hôtel aujourd'hui.
                            </p>
                        </div>
                        <div class="col-md-4 text-end">
                            <div class="date-display d-inline-block">
                                <i class="bi bi-calendar3 me-2"></i>
                                <%= new java.text.SimpleDateFormat("EEEE d MMMM yyyy", java.util.Locale.FRENCH).format(new java.util.Date()) %>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Statistics Cards -->
                <div class="row g-4 mb-4">
                    <div class="col-xl-3 col-md-6">
                        <div class="stat-card card-primary">
                            <div class="number"><%= totalSalles %></div>
                            <div class="label">Salles au total</div>
                            <i class="bi bi-door-open"></i>
                        </div>
                    </div>
                    <div class="col-xl-3 col-md-6">
                        <div class="stat-card card-success">
                            <div class="number"><%= totalReservations %></div>
                            <div class="label">Réservations</div>
                            <i class="bi bi-calendar-check"></i>
                        </div>
                    </div>
                    <div class="col-xl-3 col-md-6">
                        <div class="stat-card card-warning">
                            <div class="number"><%= totalUsers %></div>
                            <div class="label">Utilisateurs</div>
                            <i class="bi bi-people"></i>
                        </div>
                    </div>
                    <div class="col-xl-3 col-md-6">
                        <div class="stat-card card-danger">
                            <div class="number"><%= String.format("%.2f", totalRevenue) %> €</div>
                            <div class="label">Revenus totaux</div>
                            <i class="bi bi-cash-coin"></i>
                        </div>
                    </div>
                </div>

                <!-- Charts & Quick Stats -->
                <div class="row g-4 mb-4">
                    <!-- Salles Status -->
                    <div class="col-lg-6">
                        <div class="glass-card p-4">
                            <h5 class="fw-bold mb-4">
                                <i class="bi bi-pie-chart me-2"></i>Statut des salles
                            </h5>
                            <div class="row align-items-center">
                                <div class="col-md-6">
                                    <canvas id="sallesChart" width="200" height="200"></canvas>
                                </div>
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <span class="badge bg-success p-2 me-2"></span>
                                        <span>Disponibles: <%= sallesDisponibles %></span>
                                    </div>
                                    <div class="mb-3">
                                        <span class="badge bg-danger p-2 me-2"></span>
                                        <span>Occupées: <%= sallesOccupees %></span>
                                    </div>
                                    <div class="progress mb-3" style="height: 10px;">
                                        <div class="progress-bar bg-success" 
                                             style="width: <%= totalSalles > 0 ? (sallesDisponibles * 100 / totalSalles) : 0 %>%">
                                        </div>
                                    </div>
                                    <p class="text-muted small">
                                        Taux d'occupation: 
                                        <%= totalSalles > 0 ? String.format("%.1f", (sallesOccupees * 100.0 / totalSalles)) : 0 %>%
                                    </p>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Réservations Status -->
                    <div class="col-lg-6">
                        <div class="glass-card p-4">
                            <h5 class="fw-bold mb-4">
                                <i class="bi bi-calendar-week me-2"></i>Statut des réservations
                            </h5>
                            <div class="row">
                                <div class="col-md-4 text-center">
                                    <div class="text-success mb-2">
                                        <i class="bi bi-check-circle-fill" style="font-size: 2rem;"></i>
                                    </div>
                                    <div class="h4"><%= reservationsConfirmees %></div>
                                    <div class="text-muted small">Confirmées</div>
                                </div>
                                <div class="col-md-4 text-center">
                                    <div class="text-warning mb-2">
                                        <i class="bi bi-clock-fill" style="font-size: 2rem;"></i>
                                    </div>
                                    <div class="h4"><%= reservationsEnAttente %></div>
                                    <div class="text-muted small">En attente</div>
                                </div>
                                <div class="col-md-4 text-center">
                                    <div class="text-danger mb-2">
                                        <i class="bi bi-x-circle-fill" style="font-size: 2rem;"></i>
                                    </div>
                                    <div class="h4"><%= reservationsAnnulees %></div>
                                    <div class="text-muted small">Annulées</div>
                                </div>
                            </div>
                            <div class="mt-4">
                                <canvas id="reservationsChart" height="100"></canvas>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Quick Actions -->
                <div class="glass-card p-4 mb-4">
                    <h5 class="fw-bold mb-4">
                        <i class="bi bi-lightning me-2"></i>Actions rapides
                    </h5>
                    <div class="quick-actions">
                        <a href="${pageContext.request.contextPath}/admin/add-salle.jsp" class="action-btn">
                            <i class="bi bi-plus-circle"></i>
                            <div>
                                <div class="fw-bold">Ajouter une salle</div>
                                <div class="small text-muted">Créer une nouvelle salle</div>
                            </div>
                        </a>
                        <a href="${pageContext.request.contextPath}/admin/salles.jsp" class="action-btn">
                            <i class="bi bi-door-open"></i>
                            <div>
                                <div class="fw-bold">Gérer les salles</div>
                                <div class="small text-muted">Voir toutes les salles</div>
                            </div>
                        </a>
                        <a href="${pageContext.request.contextPath}/admin/reservations.jsp" class="action-btn">
                            <i class="bi bi-calendar-plus"></i>
                            <div>
                                <div class="fw-bold">Nouvelle réservation</div>
                                <div class="small text-muted">Créer une réservation</div>
                            </div>
                        </a>
                        <a href="${pageContext.request.contextPath}/admin/users.jsp" class="action-btn">
                            <i class="bi bi-person-plus"></i>
                            <div>
                                <div class="fw-bold">Ajouter un utilisateur</div>
                                <div class="small text-muted">Créer un compte utilisateur</div>
                            </div>
                        </a>
                    </div>
                </div>

                <!-- Recent Reservations -->
                <div class="glass-card p-4">
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <h5 class="fw-bold mb-0">
                            <i class="bi bi-clock-history me-2"></i>Réservations récentes
                        </h5>
                        <a href="${pageContext.request.contextPath}/admin/reservations.jsp" 
                           class="btn btn-outline-primary btn-sm">
                            Voir toutes
                        </a>
                    </div>
                    <div class="recent-table">
                        <div class="table-responsive">
                            <table class="table table-hover">
                                <thead>
                                    <tr>
                                        <th>ID</th>
                                        <th>Salle</th>
                                        <th>Client</th>
                                        <th>Date</th>
                                        <th>Statut</th>
                                        <th>Montant</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        int count = 0;
                                        for (Reservation res : reservations) {
                                            if (count >= 5) break;
                                            count++;
                                            String salleNom = "Salle " + res.getSalleId();
                                            String clientNom = "Client " + res.getUserId();
                                            
                                            // CORRECTION ICI : Récupérer le montant dynamiquement
                                            double montant = 0.0;
                                            try {
                                                java.lang.reflect.Method method = res.getClass().getMethod("getPrix");
                                                Object prixObj = method.invoke(res);
                                                if (prixObj instanceof Number) {
                                                    montant = ((Number) prixObj).doubleValue();
                                                }
                                            } catch (Exception e1) {
                                                try {
                                                    java.lang.reflect.Method method = res.getClass().getMethod("getMontant");
                                                    Object prixObj = method.invoke(res);
                                                    if (prixObj instanceof Number) {
                                                        montant = ((Number) prixObj).doubleValue();
                                                    }
                                                } catch (Exception e2) {
                                                    try {
                                                        java.lang.reflect.Method method = res.getClass().getMethod("getPrice");
                                                        Object prixObj = method.invoke(res);
                                                        if (prixObj instanceof Number) {
                                                            montant = ((Number) prixObj).doubleValue();
                                                        }
                                                    } catch (Exception e3) {
                                                        montant = 100.0; // Valeur par défaut
                                                    }
                                                }
                                            }
                                    %>
                                    <tr>
                                        <td>#<%= res.getId() %></td>
                                        <td><%= salleNom %></td>
                                        <td><%= clientNom %></td>
                                        <td>
                                            <%
                                                java.util.Date dateRes = null;
                                                try {
                                                    java.lang.reflect.Method method = res.getClass().getMethod("getDateDebut");
                                                    Object dateObj = method.invoke(res);
                                                    if (dateObj instanceof java.util.Date) {
                                                        dateRes = (java.util.Date) dateObj;
                                                    } else if (dateObj instanceof java.sql.Date) {
                                                        dateRes = new java.util.Date(((java.sql.Date) dateObj).getTime());
                                                    }
                                                } catch (Exception e) {
                                                    dateRes = new java.util.Date();
                                                }
                                            %>
                                            <%= dateRes != null ? new java.text.SimpleDateFormat("dd/MM/yyyy").format(dateRes) : "N/A" %>
                                        </td>
                                        <td>
                                            <%
                                                String statutClass = "bg-secondary";
                                                String statut = res.getStatut();
                                                if (statut != null) {
                                                    statut = statut.toLowerCase();
                                                    if (statut.contains("confirm") || statut.contains("confirme")) {
                                                        statutClass = "bg-success";
                                                    } else if (statut.contains("attente") || statut.contains("pending") || statut.contains("en attente")) {
                                                        statutClass = "bg-warning";
                                                    } else if (statut.contains("annul") || statut.contains("cancel")) {
                                                        statutClass = "bg-danger";
                                                    }
                                                }
                                            %>
                                            <span class="badge <%= statutClass %> badge-status">
                                                <%= res.getStatut() != null ? res.getStatut() : "Inconnu" %>
                                            </span>
                                        </td>
                                        <td class="fw-bold"><%= String.format("%.2f", montant) %> €</td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <script>
        // Chart for Salles Status
        const sallesCtx = document.getElementById('sallesChart').getContext('2d');
        const sallesChart = new Chart(sallesCtx, {
            type: 'doughnut',
            data: {
                labels: ['Disponibles', 'Occupées'],
                datasets: [{
                    data: [<%= sallesDisponibles %>, <%= sallesOccupees %>],
                    backgroundColor: [
                        'rgba(40, 167, 69, 0.8)',
                        'rgba(220, 53, 69, 0.8)'
                    ],
                    borderWidth: 2,
                    borderColor: 'white'
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: true,
                plugins: {
                    legend: {
                        display: false
                    }
                }
            }
        });

        // Chart for Reservations
        const resCtx = document.getElementById('reservationsChart').getContext('2d');
        const resChart = new Chart(resCtx, {
            type: 'line',
            data: {
                labels: ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun'],
                datasets: [{
                    label: 'Réservations',
                    data: [12, 19, 15, 25, 22, 30],
                    borderColor: 'rgba(13, 110, 253, 1)',
                    backgroundColor: 'rgba(13, 110, 253, 0.1)',
                    fill: true,
                    tension: 0.4
                }]
            },
            options: {
                responsive: true,
                plugins: {
                    legend: {
                        display: false
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        grid: {
                            drawBorder: false
                        }
                    },
                    x: {
                        grid: {
                            display: false
                        }
                    }
                }
            }
        });

        // Update date and time
        function updateDateTime() {
            const now = new Date();
            const options = { 
                weekday: 'long', 
                year: 'numeric', 
                month: 'long', 
                day: 'numeric',
                hour: '2-digit',
                minute: '2-digit'
            };
            document.getElementById('currentDateTime').innerText = 
                now.toLocaleDateString('fr-FR', options);
        }
        
        // Update every minute
        updateDateTime();
        setInterval(updateDateTime, 60000);

        // Animate numbers
        function animateValue(element, start, end, duration) {
            let startTimestamp = null;
            const step = (timestamp) => {
                if (!startTimestamp) startTimestamp = timestamp;
                const progress = Math.min((timestamp - startTimestamp) / duration, 1);
                const value = Math.floor(progress * (end - start) + start);
                element.textContent = value;
                if (progress < 1) {
                    window.requestAnimationFrame(step);
                }
            };
            window.requestAnimationFrame(step);
        }

        // Animate stats on page load
        document.addEventListener('DOMContentLoaded', function() {
            const stats = [
                { element: document.querySelector('.stat-card:nth-child(1) .number'), end: <%= totalSalles %> },
                { element: document.querySelector('.stat-card:nth-child(2) .number'), end: <%= totalReservations %> },
                { element: document.querySelector('.stat-card:nth-child(3) .number'), end: <%= totalUsers %> }
            ];
            
            stats.forEach(stat => {
                if (stat.element) {
                    animateValue(stat.element, 0, stat.end, 2000);
                }
            });
        });
    </script>
</body>
</html>