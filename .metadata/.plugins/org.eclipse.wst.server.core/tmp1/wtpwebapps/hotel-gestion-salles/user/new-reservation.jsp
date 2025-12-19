<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.hotel.beans.User" %>
<%@ page import="com.hotel.dao.SalleDAO" %>
<%@ page import="com.hotel.beans.Salle" %>
<%@ page import="com.hotel.dao.ReservationDAO" %>
<%@ page import="com.hotel.beans.Reservation" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
        return;
    }

    SalleDAO salleDAO = new SalleDAO();
    List<Salle> sallesDisponibles = salleDAO.getAllSalles().stream()
        .filter(Salle::isDisponible)
        .collect(java.util.stream.Collectors.toList());

    String salleIdParam = request.getParameter("salle_id");
    Salle sallePreselectionnee = null;
    if (salleIdParam != null && !salleIdParam.isEmpty()) {
        try {
            int id = Integer.parseInt(salleIdParam);
            sallePreselectionnee = salleDAO.getSalleById(id);
            if (sallePreselectionnee != null && !sallePreselectionnee.isDisponible()) {
                sallePreselectionnee = null;
            }
        } catch (NumberFormatException e) {
            sallePreselectionnee = null;
        }
    }

    ReservationDAO reservationDAO = new ReservationDAO();
    List<Reservation> toutesReservations = reservationDAO.getAllReservations();
    StringBuilder calendarEvents = new StringBuilder("[");
    SimpleDateFormat isoFormat = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss");
    for (Reservation res : toutesReservations) {
        if ("annulée".equalsIgnoreCase(res.getStatut())) continue;
        java.util.Date debut = java.sql.Timestamp.valueOf(res.getDateDebut());
        java.util.Date fin = java.sql.Timestamp.valueOf(res.getDateFin());
        calendarEvents.append("{");
        calendarEvents.append("title: '").append(res.getSalleName() != null ? 
            res.getSalleName().replace("'", "\\'") : "Salle " + res.getSalleId()).append("', ");
        calendarEvents.append("start: '").append(isoFormat.format(debut)).append("', ");
        calendarEvents.append("end: '").append(isoFormat.format(fin)).append("', ");
        calendarEvents.append("backgroundColor: '#dc3545', ");
        calendarEvents.append("borderColor: '#dc3545', ");
        calendarEvents.append("textColor: 'white'");
        calendarEvents.append("},");
    }
    if (calendarEvents.length() > 1) calendarEvents.deleteCharAt(calendarEvents.length() - 1);
    calendarEvents.append("]");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nouvelle Réservation - Hotel Grand Luxe</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.8.1/font/bootstrap-icons.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/fullcalendar@5.11.3/main.min.css">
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
        
        .salle-card {
            transition: all 0.3s;
            cursor: pointer;
            border: 2px solid transparent;
            height: 100%;
        }
        .salle-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 20px rgba(0,0,0,0.15);
        }
        .salle-card.selected {
            border-color: #0d6efd;
            background-color: rgba(13, 110, 253, 0.05);
        }
        .calendar-container {
            background: white;
            border-radius: 10px;
            padding: 20px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.08);
        }
        .salle-image {
            height: 200px;
            object-fit: cover;
        }
        .badge-disponible {
            background-color: #28a745;
        }
        .badge-indisponible {
            background-color: #dc3545;
        }
        .equipement-list {
            font-size: 0.85rem;
            color: #6c757d;
        }
        .equipement-list i {
            width: 16px;
            text-align: center;
        }
        #calendar {
            max-height: 500px;
        }
        .fc-event {
            cursor: pointer;
        }
        .modal-lg-custom {
            max-width: 800px;
        }
        .detail-image {
            max-height: 300px;
            object-fit: cover;
            border-radius: 8px;
        }
        .card-header {
            background-color: #0d6efd;
            color: white;
            font-weight: 600;
        }
        .form-label {
            font-weight: 500;
            margin-bottom: 0.5rem;
        }
        .table-primary {
            background-color: #e7f1ff;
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
                            <a class="nav-link" href="${pageContext.request.contextPath}/user/mes-reservations.jsp">
                                <i class="bi bi-calendar-check"></i> Mes réservations
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link active" href="${pageContext.request.contextPath}/user/new-reservation.jsp">
                                <i class="bi bi-plus-circle"></i> Nouvelle réservation
                            </a>
                        </li>
                    </ul>
                </div>
            </div>

            <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content">
                <div class="d-flex justify-content-between flex-wrap flex-md-nowrap align-items-center pt-3 pb-2 mb-3 border-bottom">
                    <h1 class="h2"><i class="bi bi-plus-circle me-2"></i>Nouvelle Réservation</h1>
                    <div class="btn-toolbar mb-2 mb-md-0">
                        <a href="${pageContext.request.contextPath}/user/mes-reservations.jsp" 
                           class="btn btn-outline-secondary">
                            <i class="bi bi-arrow-left me-1"></i>Retour
                        </a>
                    </div>
                </div>

                <!-- Cartes des salles -->
                <div class="card mb-4">
                    <div class="card-header">
                        <h5 class="mb-0"><i class="bi bi-door-open me-2"></i>Choisissez une salle</h5>
                    </div>
                    <div class="card-body">
                        <% if (sallesDisponibles.isEmpty()) { %>
                        <div class="text-center py-5">
                            <i class="bi bi-door-closed display-4 text-muted mb-3"></i>
                            <h5 class="text-muted">Aucune salle disponible pour le moment</h5>
                        </div>
                        <% } else { %>
                        <div class="row" id="sallesList">
                            <% 
                                for (Salle salle : sallesDisponibles) { 
                                    // GESTION DES IMAGES - VERSION CORRIGÉE
                                    String imageUrl = salle.getImageUrl();
                                    
                                    // Si pas d'URL d'image, utiliser un placeholder
                                    if (imageUrl == null || imageUrl.isEmpty()) {
                                        imageUrl = "https://via.placeholder.com/300x200?text=" + 
                                            java.net.URLEncoder.encode(salle.getNom(), "UTF-8");
                                    } 
                                    // Si c'est une URL relative (locale)
                                    else if (!imageUrl.startsWith("http")) {
                                        // Supprimer le slash de début s'il existe
                                        if (imageUrl.startsWith("/")) {
                                            imageUrl = imageUrl.substring(1);
                                        }
                                        // Construire l'URL complète
                                        imageUrl = request.getContextPath() + "/" + imageUrl;
                                    }
                                    
                                    boolean isPreselected = sallePreselectionnee != null && 
                                        sallePreselectionnee.getId() == salle.getId();
                            %>
                            <div class="col-md-4 mb-3">
                                <div class="card salle-card h-100 <%= isPreselected ? "selected" : "" %>" 
                                    onclick="selectSalle(<%= salle.getId() %>, <%= salle.getPrixHeure() %>, '<%= salle.getNom().replace("'", "\\'") %>', this)"
                                    id="salle-<%= salle.getId() %>">
                                    <img src="<%= imageUrl %>" 
                                         class="card-img-top salle-image" 
                                         alt="<%= salle.getNom() %>"
                                         onerror="this.onerror=null; this.src='https://via.placeholder.com/300x200?text=<%= java.net.URLEncoder.encode(salle.getNom(), "UTF-8") %>'">
                                    <div class="card-body">
                                        <h5 class="card-title"><%= salle.getNom() %></h5>
                                        <p class="card-text text-muted">
                                            <i class="bi bi-people me-1"></i>Capacité: <%= salle.getCapacite() %> personnes<br>
                                            <i class="bi bi-tag me-1"></i>Type: <%= salle.getType() != null ? salle.getType() : "Standard" %>
                                        </p>
                                        <% if (salle.getEquipements() != null && !salle.getEquipements().isEmpty()) { %>
                                        <div class="equipement-list mb-2">
                                            <i class="bi bi-tools me-1"></i>
                                            <%= salle.getEquipements().length() > 50 ? 
                                                salle.getEquipements().substring(0, 50) + "..." : 
                                                salle.getEquipements() %>
                                        </div>
                                        <% } %>
                                        <p class="card-text">
                                            <strong><%= String.format("%.2f", salle.getPrixHeure()) %> €/heure</strong>
                                        </p>
                                        <div class="d-flex justify-content-between align-items-center">
                                            <span class="badge <%= salle.isDisponible() ? "bg-success" : "bg-danger" %>">
                                                <%= salle.isDisponible() ? "Disponible" : "Indisponible" %>
                                            </span>
                                            <button type="button" 
                                                    class="btn btn-sm btn-outline-info"
                                                    onclick="showSalleDetails(<%= salle.getId() %>); event.stopPropagation();">
                                                <i class="bi bi-info-circle"></i> Détails
                                            </button>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <% } %>
                        </div>
                        <% } %>
                    </div>
                </div>

                <!-- Formulaire de réservation -->
                <form action="${pageContext.request.contextPath}/reservation" method="post" id="reservationForm">
                    <input type="hidden" name="action" value="create">
                    <input type="hidden" id="selectedSalleId" name="salle_id" 
                           value="<%= sallePreselectionnee != null ? sallePreselectionnee.getId() : "" %>" required>
                    
                    <div class="row">
                        <!-- Dates et motif -->
                        <div class="col-md-6 mb-4">
                            <div class="card h-100">
                                <div class="card-header">
                                    <h5 class="mb-0"><i class="bi bi-calendar me-2"></i>Date et heure</h5>
                                </div>
                                <div class="card-body">
                                    <div class="mb-3">
                                        <label for="date_debut" class="form-label">Date et heure de début *</label>
                                        <input type="datetime-local" class="form-control" id="date_debut" 
                                               name="date_debut" required>
                                    </div>
                                    
                                    <div class="mb-3">
                                        <label for="date_fin" class="form-label">Date et heure de fin *</label>
                                        <input type="datetime-local" class="form-control" id="date_fin" 
                                               name="date_fin" required>
                                    </div>
                                    
                                    <div class="mb-3">
                                        <label for="motif" class="form-label">Motif de la réservation *</label>
                                        <textarea class="form-control" id="motif" name="motif" 
                                                  rows="4" required 
                                                  placeholder="Décrivez l'objectif de votre réservation..."></textarea>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Récapitulatif et conditions -->
                        <div class="col-md-6 mb-4">
                            <div class="card h-100">
                                <div class="card-header">
                                    <h5 class="mb-0"><i class="bi bi-calculator me-2"></i>Récapitulatif</h5>
                                </div>
                                <div class="card-body">
                                    <div class="card bg-light mb-3">
                                        <div class="card-body">
                                            <h6>Détails du coût</h6>
                                            <table class="table table-sm">
                                                <tbody>
                                                    <tr>
                                                        <td>Salle sélectionnée:</td>
                                                        <td id="salleName">Aucune</td>
                                                    </tr>
                                                    <tr>
                                                        <td>Prix horaire:</td>
                                                        <td id="hourlyPrice">0 €</td>
                                                    </tr>
                                                    <tr>
                                                        <td>Durée:</td>
                                                        <td id="durationDisplay">0 heures</td>
                                                    </tr>
                                                    <tr class="table-primary">
                                                        <td><strong>Total estimé:</strong></td>
                                                        <td><strong id="totalCost">0 €</strong></td>
                                                    </tr>
                                                </tbody>
                                            </table>
                                        </div>
                                    </div>
                                    
                                    <div class="form-check mb-3">
                                        <input class="form-check-input" type="checkbox" id="conditions" required>
                                        <label class="form-check-label" for="conditions">
                                            J'accepte les conditions générales de réservation
                                        </label>
                                    </div>
                                    
                                    <div class="text-center">
                                        <button type="submit" class="btn btn-primary btn-lg px-5" id="submitBtn" disabled>
                                            <i class="bi bi-check-circle me-2"></i>Confirmer la réservation
                                        </button>
                                        <a href="${pageContext.request.contextPath}/user/dashboard.jsp" 
                                           class="btn btn-secondary btn-lg ms-2">
                                            Annuler
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </form>

                <!-- Calendrier de disponibilité -->
                <div class="row mt-4">
                    <div class="col-12">
                        <div class="card">
                            <div class="card-header">
                                <h5 class="mb-0"><i class="bi bi-calendar3 me-2"></i>Disponibilité des salles</h5>
                                <small class="text-muted">Les périodes en rouge indiquent les salles réservées</small>
                            </div>
                            <div class="card-body">
                                <div id="calendar"></div>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <!-- Scripts -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/fullcalendar@5.11.3/main.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/fullcalendar@5.11.3/locales/fr.js"></script>
    
    <script>
        let selectedSalleId = null;
        let selectedSallePrice = 0;
        let selectedSalleName = '';

        function selectSalle(id, price, name, element) {
            console.log('Sélection de la salle:', id, price, name);
            
            selectedSalleId = id;
            selectedSallePrice = price;
            selectedSalleName = name;
            
            document.getElementById('selectedSalleId').value = id;
            
            document.querySelectorAll('.salle-card').forEach(c => c.classList.remove('selected'));
            element.classList.add('selected');
            
            updateCost();
            checkForm();
        }

        function setupDefaultDates() {
            const now = new Date();
            const start = new Date(now.getFullYear(), now.getMonth(), now.getDate(), Math.max(now.getHours(), 8), 0);
            const end = new Date(start); 
            end.setHours(start.getHours() + 2);
            
            const format = d => d.toISOString().slice(0, 16);
            document.getElementById('date_debut').value = format(start);
            document.getElementById('date_fin').value = format(end);
            
            updateCost();
        }

        function updateCost() {
            const start = new Date(document.getElementById('date_debut').value);
            const end = new Date(document.getElementById('date_fin').value);
            let duration = (end - start) / 1000 / 3600;
            if (duration < 0) duration = 0;
            
            document.getElementById('durationDisplay').textContent = duration.toFixed(1) + ' heures';
            document.getElementById('salleName').textContent = selectedSalleName || 'Aucune';
            document.getElementById('hourlyPrice').textContent = selectedSallePrice.toFixed(2) + ' €';
            document.getElementById('totalCost').textContent = (duration * selectedSallePrice).toFixed(2) + ' €';
        }

        function checkForm() {
            const motif = document.getElementById('motif').value.trim();
            const cond = document.getElementById('conditions').checked;
            const start = new Date(document.getElementById('date_debut').value);
            const end = new Date(document.getElementById('date_fin').value);
            const valid = selectedSalleId && start < end && motif && cond;
            
            document.getElementById('submitBtn').disabled = !valid;
        }

        function showSalleDetails(salleId) {
            alert('Détails de la salle ' + salleId + ' - Fonctionnalité à implémenter');
        }

        document.addEventListener('DOMContentLoaded', () => {
            setupDefaultDates();
            
            document.getElementById('date_debut').addEventListener('change', () => {
                updateCost();
                checkForm();
            });
            
            document.getElementById('date_fin').addEventListener('change', () => {
                updateCost();
                checkForm();
            });
            
            document.getElementById('motif').addEventListener('input', checkForm);
            document.getElementById('conditions').addEventListener('change', checkForm);
            
            // Si une salle est présélectionnée, initialiser les variables
            <% if (sallePreselectionnee != null) { %>
            selectedSalleId = <%= sallePreselectionnee.getId() %>;
            selectedSallePrice = <%= sallePreselectionnee.getPrixHeure() %>;
            selectedSalleName = '<%= sallePreselectionnee.getNom().replace("'", "\\'") %>';
            
            // Mettre à jour l'affichage
            document.getElementById('salleName').textContent = '<%= sallePreselectionnee.getNom() %>';
            document.getElementById('hourlyPrice').textContent = '<%= String.format("%.2f", sallePreselectionnee.getPrixHeure()) %> €';
            updateCost();
            <% } %>
            
            // Initialiser le calendrier
            try {
                const calendarEl = document.getElementById('calendar');
                if (calendarEl) {
                    const calendar = new FullCalendar.Calendar(calendarEl, {
                        initialView: 'timeGridWeek',
                        headerToolbar: {
                            left: 'prev,next today',
                            center: 'title',
                            right: 'dayGridMonth,timeGridWeek,timeGridDay'
                        },
                        events: <%= calendarEvents.toString() %>,
                        locale: 'fr',
                        slotMinTime: '08:00:00',
                        slotMaxTime: '20:00:00',
                        allDaySlot: false,
                        eventClick: function(info) {
                            alert('Salle réservée: ' + info.event.title + 
                                  '\nDe: ' + info.event.start.toLocaleString('fr-FR') +
                                  '\nÀ: ' + info.event.end.toLocaleString('fr-FR'));
                        }
                    });
                    calendar.render();
                }
            } catch (error) {
                console.error('Erreur calendrier:', error);
            }
        });
    </script>
</body>
</html>