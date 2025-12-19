<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.hotel.beans.User" %>
<%@ page import="com.hotel.dao.ReservationDAO" %>
<%@ page import="com.hotel.beans.Reservation" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%
    // Vérification de l'authentification
    User user = (User) session.getAttribute("user");
    if ( user == null) {
        response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
        return;
    }
    
    // Récupérer les réservations de l'utilisateur
    ReservationDAO reservationDAO = new ReservationDAO();
    List<Reservation> userReservations = reservationDAO.getUserReservations(user.getId());
    
    // Calculer les statistiques
    int reservationsActives = 0;
    int reservationsPassees = 0;
    int reservationsAnnulees = 0;
    int reservationsEnAttente = 0;
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy HH:mm");
    SimpleDateFormat dateOnlyFormat = new SimpleDateFormat("dd/MM/yyyy");
    SimpleDateFormat timeFormat = new SimpleDateFormat("HH:mm");
    Date maintenant = new Date();
    
    for (Reservation res : userReservations) {
        String statut = res.getStatut();
        if (statut != null) {
            if (statut.equalsIgnoreCase("confirmée")) {
                Date dateRes = java.sql.Timestamp.valueOf(res.getDateDebut());
                if (dateRes.after(maintenant)) {
                    reservationsActives++;
                } else {
                    reservationsPassees++;
                }
            } else if (statut.equalsIgnoreCase("annulée")) {
                reservationsAnnulees++;
            } else if (statut.equalsIgnoreCase("en attente")) {
                reservationsEnAttente++;
            }
        }
    }
    
    // Trier les réservations par date (les plus récentes en premier)
    userReservations.sort((r1, r2) -> r2.getDateDebut().compareTo(r1.getDateDebut()));
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mes Réservations - Hotel Grand Luxe</title>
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
        
        .reservation-card {
            border-left: 4px solid #0d6efd;
            transition: all 0.3s;
            margin-bottom: 15px;
        }
        
        .reservation-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }
        
        .reservation-card.cancelled {
            border-left-color: #dc3545;
            opacity: 0.8;
        }
        
        .reservation-card.past {
            border-left-color: #6c757d;
        }
        
        .reservation-card.pending {
            border-left-color: #ffc107;
        }
        
        .badge-statut {
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 0.85rem;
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
        
        .badge-terminee {
            background-color: #6c757d;
            color: white;
        }
        
        .stats-card {
            background: white;
            border-radius: 10px;
            padding: 15px;
            box-shadow: 0 3px 10px rgba(0,0,0,0.08);
            text-align: center;
        }
        
        .stats-card .number {
            font-size: 1.8rem;
            font-weight: 700;
            margin-bottom: 5px;
        }
        
        .stats-card .label {
            font-size: 0.9rem;
            color: #6c757d;
        }
        
        .btn-action {
            padding: 3px 8px;
            font-size: 0.85rem;
            margin-right: 5px;
        }
        
        .no-reservations {
            text-align: center;
            padding: 60px 20px;
        }
        
        .no-reservations i {
            font-size: 4rem;
            color: #dee2e6;
            margin-bottom: 20px;
        }
        
        @media (max-width: 768px) {
            .sidebar {
                min-height: auto;
                position: static;
            }
            
            .main-content {
                padding-top: 0;
            }
            
            .reservation-card .col-md-2,
            .reservation-card .col-md-3 {
                margin-bottom: 10px;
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
                <a class="nav-link" href="${pageContext.request.contextPath}/user/dashboard.jsp">
                    <i class="bi bi-speedometer2 me-1"></i>Tableau de bord
                </a>
                <a class="nav-link" href="${pageContext.request.contextPath}/auth?action=logout">
                    <i class="bi bi-box-arrow-right me-1"></i>Déconnexion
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
                            <a class="nav-link" href="${pageContext.request.contextPath}/user/dashboard.jsp">
                                <i class="bi bi-speedometer2"></i> Tableau de bord
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link active" href="${pageContext.request.contextPath}/user/mes-reservations.jsp">
                                <i class="bi bi-calendar-check"></i> Mes réservations
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/user/new-reservation.jsp">
                                <i class="bi bi-plus-circle"></i> Nouvelle réservation
                            </a>
                        </li>
                    </ul>
                </div>
            </div>

            <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content">
                <div class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-3 border-bottom">
                    <h1 class="h2"><i class="bi bi-calendar-check me-2"></i>Mes Réservations</h1>
                    <div class="btn-toolbar mb-2 mb-md-0">
                        <a href="${pageContext.request.contextPath}/user/new-reservation.jsp" 
                           class="btn btn-primary">
                            <i class="bi bi-plus-circle me-1"></i>Nouvelle réservation
                        </a>
                    </div>
                </div>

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

                <!-- Statistiques -->
                <div class="row mb-4">
                    <div class="col-md-3 col-sm-6 mb-3">
                        <div class="stats-card">
                            <div class="number text-primary"><%= reservationsActives %></div>
                            <div class="label">Actives</div>
                        </div>
                    </div>
                    <div class="col-md-3 col-sm-6 mb-3">
                        <div class="stats-card">
                            <div class="number text-success"><%= reservationsPassees %></div>
                            <div class="label">Passées</div>
                        </div>
                    </div>
                    <div class="col-md-3 col-sm-6 mb-3">
                        <div class="stats-card">
                            <div class="number text-warning"><%= reservationsEnAttente %></div>
                            <div class="label">En attente</div>
                        </div>
                    </div>
                    <div class="col-md-3 col-sm-6 mb-3">
                        <div class="stats-card">
                            <div class="number text-danger"><%= reservationsAnnulees %></div>
                            <div class="label">Annulées</div>
                        </div>
                    </div>
                </div>

                <!-- Filtres -->
                <div class="row mb-4">
                    <div class="col-12">
                        <div class="card">
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-md-3 mb-2">
                                        <select class="form-select" id="filterStatus">
                                            <option value="all">Tous les statuts</option>
                                            <option value="active">Actives</option>
                                            <option value="past">Passées</option>
                                            <option value="cancelled">Annulées</option>
                                            <option value="pending">En attente</option>
                                        </select>
                                    </div>
                                    <div class="col-md-3 mb-2">
                                        <input type="date" class="form-control" id="filterDate" placeholder="Filtrer par date">
                                    </div>
                                    <div class="col-md-3 mb-2">
                                        <input type="text" class="form-control" id="filterSalle" placeholder="Filtrer par salle">
                                    </div>
                                    <div class="col-md-3 mb-2">
                                        <button class="btn btn-outline-secondary w-100" id="resetFilters">
                                            <i class="bi bi-arrow-counterclockwise"></i> Réinitialiser
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Réservations -->
                <div class="row">
                    <div class="col-12">
                        <% if (userReservations.isEmpty()) { %>
                        <div class="no-reservations">
                            <i class="bi bi-calendar-x"></i>
                            <h4 class="text-muted mb-3">Aucune réservation trouvée</h4>
                            <p class="text-muted mb-4">Vous n'avez pas encore effectué de réservation.</p>
                            <a href="${pageContext.request.contextPath}/user/new-reservation.jsp" 
                               class="btn btn-primary">
                                <i class="bi bi-plus-circle me-1"></i>Créer ma première réservation
                            </a>
                        </div>
                        <% } else { %>
                            <% 
                                for (Reservation reservation : userReservations) {
                                    String statut = reservation.getStatut();
                                    String cardClass = "reservation-card";
                                    String badgeClass = "";
                                    String badgeText = "";
                                    
                                    Date dateDebut = java.sql.Timestamp.valueOf(reservation.getDateDebut());
                                    Date dateFin = java.sql.Timestamp.valueOf(reservation.getDateFin());
                                    boolean isPast = dateDebut.before(maintenant);
                                    boolean isFuture = dateDebut.after(maintenant);
                                    
                                    // Déterminer la classe CSS
                                    if (statut != null) {
                                        if (statut.equalsIgnoreCase("confirmée")) {
                                            if (isPast) {
                                                cardClass += " past";
                                                badgeClass = "badge-terminee";
                                                badgeText = "Terminée";
                                            } else {
                                                badgeClass = "badge-confirmee";
                                                badgeText = "Confirmée";
                                            }
                                        } else if (statut.equalsIgnoreCase("annulée")) {
                                            cardClass += " cancelled";
                                            badgeClass = "badge-annulee";
                                            badgeText = "Annulée";
                                        } else if (statut.equalsIgnoreCase("en attente")) {
                                            cardClass += " pending";
                                            badgeClass = "badge-attente";
                                            badgeText = "En attente";
                                        }
                                    }
                                    
                                    // Calculer la durée et le montant
                                    long heures = java.time.Duration.between(reservation.getDateDebut(), reservation.getDateFin()).toHours();
                                    double montant = heures * 50; // 50€ par heure par défaut
                            %>
                            <div class="card mb-3 <%= cardClass %>" 
                                 data-statut="<%= statut != null ? statut.toLowerCase() : "" %>"
                                 data-date="<%= dateOnlyFormat.format(dateDebut) %>"
                                 data-salle="<%= reservation.getSalleName() != null ? reservation.getSalleName().toLowerCase() : "" %>">
                                <div class="card-body">
                                    <div class="row align-items-center">
                                        <div class="col-md-3">
                                            <h5 class="card-title mb-1">
                                                <%= reservation.getSalleName() != null ? reservation.getSalleName() : "Salle #" + reservation.getSalleId() %>
                                            </h5>
                                            <p class="text-muted mb-0">
                                                <i class="bi bi-people me-1"></i>
                                                <% 
                                                    // Récupérer la capacité depuis la salle (à implémenter)
                                                    // Pour l'instant, on utilise une valeur par défaut
                                                    int capacite = 50; // Valeur par défaut
                                                %>
                                                Capacité: <%= capacite %> personnes
                                            </p>
                                        </div>
                                        <div class="col-md-3">
                                            <p class="mb-1"><strong>Date:</strong> <%= dateOnlyFormat.format(dateDebut) %></p>
                                            <p class="mb-0"><strong>Heure:</strong> <%= timeFormat.format(dateDebut) %> - <%= timeFormat.format(dateFin) %></p>
                                        </div>
                                        <div class="col-md-2">
                                            <p class="mb-1"><strong>Durée:</strong> <%= heures %> heure(s)</p>
                                            <p class="mb-0"><strong>Montant:</strong> <%= String.format("%.2f", montant) %> €</p>
                                        </div>
                                        <div class="col-md-2">
                                            <span class="badge-statut <%= badgeClass %>">
                                                <%= badgeText %>
                                            </span>
                                        </div>
                                        <div class="col-md-2 text-end">
                                            <button class="btn btn-sm btn-outline-primary btn-action" 
                                                    data-bs-toggle="modal" 
                                                    data-bs-target="#detailModal"
                                                    onclick="showReservationDetails(<%= reservation.getId() %>)">
                                                <i class="bi bi-eye"></i>
                                            </button>
                                            
                                            <% if (statut != null && statut.equalsIgnoreCase("confirmée") && isFuture) { %>
                                            <button class="btn btn-sm btn-outline-danger btn-action"
                                                    onclick="confirmCancel(<%= reservation.getId() %>, '<%= reservation.getSalleName() %>', '<%= dateOnlyFormat.format(dateDebut) %>')">
                                                <i class="bi bi-x-circle"></i>
                                            </button>
                                            <% } else if (statut != null && statut.equalsIgnoreCase("en attente")) { %>
                                            <button class="btn btn-sm btn-outline-secondary btn-action"
                                                    onclick="showEditReservation(<%= reservation.getId() %>)">
                                                <i class="bi bi-pencil"></i>
                                            </button>
                                            <% } %>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <% } %>
                        <% } %>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <!-- Modal Détails Réservation -->
    <div class="modal fade" id="detailModal" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header bg-primary text-white">
                    <h5 class="modal-title">Détails de la réservation</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body" id="reservationDetails">
                    <!-- Contenu chargé dynamiquement -->
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Fermer</button>
                    <button type="button" class="btn btn-primary" onclick="printReservation()">
                        <i class="bi bi-printer me-1"></i>Imprimer
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- Modal Confirmation Annulation -->
    <div class="modal fade" id="cancelModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header bg-warning text-white">
                    <h5 class="modal-title">Confirmer l'annulation</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <p id="cancelMessage"></p>
                    <p class="text-danger"><strong>Attention:</strong> Les annulations doivent être effectuées au moins 24 heures avant l'heure de début.</p>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Non, garder</button>
                    <button type="button" class="btn btn-danger" id="confirmCancelBtn">Oui, annuler</button>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Variables globales
        let reservationToCancel = null;
        
        // Filtres
        document.getElementById('filterStatus').addEventListener('change', filterReservations);
        document.getElementById('filterDate').addEventListener('change', filterReservations);
        document.getElementById('filterSalle').addEventListener('input', filterReservations);
        document.getElementById('resetFilters').addEventListener('click', resetFilters);
        
        function filterReservations() {
            const status = document.getElementById('filterStatus').value;
            const date = document.getElementById('filterDate').value;
            const salle = document.getElementById('filterSalle').value.toLowerCase().trim();
            
            const cards = document.querySelectorAll('.reservation-card');
            
            cards.forEach(card => {
                let show = true;
                
                // Filtre par statut
                if (status !== 'all') {
                    const cardStatus = card.getAttribute('data-statut');
                    const isPast = card.classList.contains('past');
                    
                    if (status === 'active' && (cardStatus !== 'confirmée' || isPast)) {
                        show = false;
                    }
                    if (status === 'past' && !card.classList.contains('past')) {
                        show = false;
                    }
                    if (status === 'cancelled' && cardStatus !== 'annulée') {
                        show = false;
                    }
                    if (status === 'pending' && cardStatus !== 'en attente') {
                        show = false;
                    }
                }
                
                // Filtre par date
                if (date) {
                    const cardDate = card.getAttribute('data-date');
                    if (cardDate !== date) {
                        show = false;
                    }
                }
                
                // Filtre par salle
                if (salle) {
                    const cardSalle = card.getAttribute('data-salle');
                    if (!cardSalle.includes(salle)) {
                        show = false;
                    }
                }
                
                card.style.display = show ? 'block' : 'none';
            });
        }
        
        function resetFilters() {
            document.getElementById('filterStatus').value = 'all';
            document.getElementById('filterDate').value = '';
            document.getElementById('filterSalle').value = '';
            
            const cards = document.querySelectorAll('.reservation-card');
            cards.forEach(card => {
                card.style.display = 'block';
            });
        }
        
        // Afficher les détails d'une réservation
        function showReservationDetails(reservationId) {
            document.getElementById('reservationDetails').innerHTML = 
                '<div class="text-center">' +
                '   <div class="spinner-border text-primary" role="status">' +
                '       <span class="visually-hidden">Chargement...</span>' +
                '   </div>' +
                '   <p class="mt-2">Chargement des détails...</p>' +
                '</div>';
            
            // Simuler un chargement asynchrone (remplacer par un appel AJAX réel)
            setTimeout(() => {
                // Exemple de données (à remplacer par un appel AJAX)
                const content = 
                    '<div class="row">' +
                    '   <div class="col-md-6">' +
                    '       <h6>Informations salle</h6>' +
                    '       <p><strong>ID Réservation :</strong> #' + reservationId + '</p>' +
                    '       <p><strong>Salle :</strong> Salle ' + (reservationId % 5 + 1) + '</p>' +
                    '       <p><strong>Capacité :</strong> 50 personnes</p>' +
                    '       <p><strong>Prix/heure :</strong> 150 €</p>' +
                    '   </div>' +
                    '   <div class="col-md-6">' +
                    '       <h6>Informations réservation</h6>' +
                    '       <p><strong>Date :</strong> ' + new Date().toLocaleDateString('fr-FR') + '</p>' +
                    '       <p><strong>Heure :</strong> 14:00 - 16:00 (2 heures)</p>' +
                    '       <p><strong>Montant total :</strong> 300 €</p>' +
                    '       <p><strong>Statut :</strong> <span class="badge bg-success">Confirmée</span></p>' +
                    '       <p><strong>Date de création :</strong> ' + new Date().toLocaleDateString('fr-FR') + ' 15:30</p>' +
                    '   </div>' +
                    '</div>' +
                    '<div class="mt-3">' +
                    '   <h6>Motif de la réservation</h6>' +
                    '   <div class="card bg-light">' +
                    '       <div class="card-body">' +
                    '           Réunion d\'équipe trimestrielle pour revue des objectifs et planification du prochain trimestre.' +
                    '       </div>' +
                    '   </div>' +
                    '</div>';
                
                document.getElementById('reservationDetails').innerHTML = content;
            }, 500);
        }
        
        // Confirmer l'annulation d'une réservation
        function confirmCancel(reservationId, salleName, date) {
            reservationToCancel = reservationId;
            
            document.getElementById('cancelMessage').textContent = 
                'Êtes-vous sûr de vouloir annuler la réservation de la salle "' + salleName + 
                '" du ' + date + ' ?';
            
            const modal = new bootstrap.Modal(document.getElementById('cancelModal'));
            modal.show();
        }
        
        // Gérer la confirmation d'annulation
        document.getElementById('confirmCancelBtn').addEventListener('click', function() {
            if (reservationToCancel) {
                window.location.href = '${pageContext.request.contextPath}/reservation?action=cancel&id=' + reservationToCancel;
            }
        });
        
        // Afficher la page d'édition d'une réservation
        function showEditReservation(reservationId) {
            window.location.href = '${pageContext.request.contextPath}/reservation?action=edit&id=' + reservationId;
        }
        
        // Imprimer la réservation
        function printReservation() {
            window.print();
        }
        
        // Initialisation
        document.addEventListener('DOMContentLoaded', function() {
            console.log('Page "Mes réservations" chargée avec ' + <%= userReservations.size() %> + ' réservation(s)');
            
            // Activer le tooltip pour les boutons
            const tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
            tooltipTriggerList.map(function (tooltipTriggerEl) {
                return new bootstrap.Tooltip(tooltipTriggerEl);
            });
        });
    </script>
</body>
</html>