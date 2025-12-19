<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.hotel.dao.SalleDAO" %>
<%@ page import="com.hotel.beans.Salle" %>
<%@ page import="java.util.List" %>
<%
    // Vérification admin
    String userRole = (String) session.getAttribute("userRole");
    String userName = (String) session.getAttribute("userNom");
    
    if (session == null || userRole == null || !"admin".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
        return;
    }
    
    SalleDAO salleDAO = new SalleDAO();
    List<Salle> salles = salleDAO.getAllSalles();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gestion des Salles - Admin</title>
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
        
        .btn-add {
            background: linear-gradient(135deg, #0d6efd 0%, #0a58ca 100%);
            border: none;
            padding: 10px 20px;
            border-radius: 8px;
            color: white;
            font-weight: 600;
        }
        
        .badge-statut {
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 0.85rem;
        }
        
        .badge-disponible { background-color: #d1e7dd; color: #0f5132; }
        .badge-reservee { background-color: #fff3cd; color: #664d03; }
        .badge-maintenance { background-color: #f8d7da; color: #842029; }
        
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
    <!-- Navigation -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-dark fixed-top">
        <div class="container">
            <a class="navbar-brand" href="${pageContext.request.contextPath}/admin/dashboard.jsp">
                <i class="bi bi-building"></i> Hotel Grand Luxe <span class="badge bg-warning">Admin</span>
            </a>
            <div class="navbar-nav ms-auto">
                <span class="nav-link">Bonjour, <%= userName != null ? userName : "Admin" %></span>
                <a class="nav-link" href="${pageContext.request.contextPath}/auth?action=logout">
                    <i class="bi bi-box-arrow-right"></i> Déconnexion
                </a>
            </div>
        </div>
    </nav>

    <div class="container-fluid">
        <div class="row">
            <!-- Sidebar -->
            <div class="col-md-3 col-lg-2 sidebar">
                <div class="position-sticky pt-3">
                    <ul class="nav flex-column">
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/admin/dashboard.jsp">
                                <i class="bi bi-speedometer2"></i> Tableau de bord
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link active" href="${pageContext.request.contextPath}/admin/salles.jsp">
                                <i class="bi bi-door-open"></i> Gestion des Salles
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/admin/add-salle.jsp">
                                <i class="bi bi-plus-circle"></i> Ajouter une Salle
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/admin/reservations.jsp">
                                <i class="bi bi-calendar-check"></i> Réservations
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/admin/users.jsp">
                                <i class="bi bi-people"></i> Utilisateurs
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/">
                                <i class="bi bi-house"></i> Site public
                            </a>
                        </li>
                    </ul>
                </div>
            </div>

            <!-- Main content -->
            <main class="col-md-9 ms-sm-auto col-lg-10 px-md-4 main-content">
                <!-- En-tête -->
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h1 class="h2">
                        <i class="bi bi-door-open me-2"></i>Gestion des Salles
                    </h1>
                    <a href="${pageContext.request.contextPath}/admin/add-salle.jsp" 
                       class="btn btn-add">
                        <i class="bi bi-plus-circle me-1"></i> Ajouter une salle
                    </a>
                </div>

                <!-- Messages -->
                <% 
                    String success = request.getParameter("success");
                    String error = request.getParameter("error");
                    
                    if (success != null) {
                %>
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <i class="bi bi-check-circle me-2"></i> 
                    <%= success %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
                <% } %>
                
                <% if (error != null) { %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <i class="bi bi-exclamation-triangle me-2"></i> 
                    <%= error %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
                <% } %>

                <!-- Table des salles -->
                <div class="card">
                    <div class="card-header">
                        <h5 class="mb-0"><i class="bi bi-list me-2"></i>Liste des salles (<%= salles.size() %>)</h5>
                    </div>
                    <div class="card-body">
                        <% if (salles.isEmpty()) { %>
                        <div class="text-center py-4">
                            <i class="bi bi-door-closed display-4 text-muted"></i>
                            <h5 class="mt-3">Aucune salle disponible</h5>
                            <p class="text-muted">Commencez par ajouter votre première salle</p>
                            <a href="${pageContext.request.contextPath}/admin/add-salle.jsp" 
                               class="btn btn-primary">
                                <i class="bi bi-plus-circle me-1"></i> Ajouter une salle
                            </a>
                        </div>
                        <% } else { %>
                        <div class="table-responsive">
                            <table class="table table-hover">
                                <thead>
                                    <tr>
                                        <th>ID</th>
                                        <th>Nom</th>
                                        <th>Type</th>
                                        <th>Capacité</th>
                                        <th>Prix/heure</th>
                                        <th>Statut</th>
                                        <th>Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Salle salle : salles) { %>
                                    <tr>
                                        <td><%= salle.getId() %></td>
                                        <td>
                                            <strong><%= salle.getNom() %></strong>
                                            <% if (salle.getImageUrl() != null && !salle.getImageUrl().isEmpty()) { %>
                                            <br><small class="text-muted">Image disponible</small>
                                            <% } %>
                                        </td>
                                        <td>
                                            <% 
                                                String type = salle.getType();
                                                String typeLabel = "Autre";
                                                if ("conference".equals(type)) typeLabel = "Conférence";
                                                else if ("reunion".equals(type)) typeLabel = "Réunion";
                                                else if ("formation".equals(type)) typeLabel = "Formation";
                                                else if ("evenement".equals(type)) typeLabel = "Événement";
                                            %>
                                            <%= typeLabel %>
                                        </td>
                                        <td><%= salle.getCapacite() %> personnes</td>
                                        <td><%= String.format("%.2f", salle.getPrixHeure()) %> €</td>
                                        <td>
                                            <% 
                                                String statut = salle.getStatut();
                                                String badgeClass = "badge-disponible";
                                                if ("reservee".equals(statut)) badgeClass = "badge-reservee";
                                                else if ("maintenance".equals(statut)) badgeClass = "badge-maintenance";
                                            %>
                                            <span class="badge-statut <%= badgeClass %>">
                                                <% if ("disponible".equals(statut)) { %>
                                                <i class="bi bi-check-circle me-1"></i>Disponible
                                                <% } else if ("reservee".equals(statut)) { %>
                                                <i class="bi bi-clock me-1"></i>Réservée
                                                <% } else { %>
                                                <i class="bi bi-tools me-1"></i>Maintenance
                                                <% } %>
                                            </span>
                                        </td>
                                        <td>
                                            <div class="btn-group" role="group">
                                                <a href="${pageContext.request.contextPath}/admin/add-salle.jsp?edit=true&id=<%= salle.getId() %>" 
                                                   class="btn btn-sm btn-outline-warning">
                                                    <i class="bi bi-pencil"></i>
                                                </a>
                                                <form action="${pageContext.request.contextPath}/salle" method="post" 
                                                      style="display:inline;" onsubmit="return confirm('Supprimer cette salle ?')">
                                                    <input type="hidden" name="action" value="delete">
                                                    <input type="hidden" name="id" value="<%= salle.getId() %>">
                                                    <button type="submit" class="btn btn-sm btn-outline-danger">
                                                        <i class="bi bi-trash"></i>
                                                    </button>
                                                </form>
                                            </div>
                                        </td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                        <% } %>
                    </div>
                </div>
                
                <!-- Statistiques -->
                <div class="row mt-4">
                    <div class="col-md-4">
                        <div class="card">
                            <div class="card-body text-center">
                                <h6 class="text-muted">Salles disponibles</h6>
                                <h3>
                                    <%= salles.stream().filter(s -> "disponible".equals(s.getStatut())).count() %>
                                </h3>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card">
                            <div class="card-body text-center">
                                <h6 class="text-muted">Capacité totale</h6>
                                <h3>
                                    <%= salles.stream().mapToInt(Salle::getCapacite).sum() %> personnes
                                </h3>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card">
                            <div class="card-body text-center">
                                <h6 class="text-muted">Salles en maintenance</h6>
                                <h3>
                                    <%= salles.stream().filter(s -> "maintenance".equals(s.getStatut())).count() %>
                                </h3>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Confirmation de suppression
        document.addEventListener('DOMContentLoaded', function() {
            const deleteForms = document.querySelectorAll('form[action*="salle"]');
            deleteForms.forEach(form => {
                form.addEventListener('submit', function(e) {
                    if (!confirm('Êtes-vous sûr de vouloir supprimer cette salle ?')) {
                        e.preventDefault();
                    }
                });
            });
        });
    </script>
</body>
</html>