<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.hotel.dao.SalleDAO" %>
<%@ page import="com.hotel.beans.Salle" %>
<%
    // Vérification de l'authentification admin
    String userRole = (String) session.getAttribute("userRole");
    String userName = (String) session.getAttribute("userNom");
    
    if (session == null || userRole == null || !"admin".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
        return;
    }
    
    // Vérifier si c'est une édition
    String editMode = request.getParameter("edit");
    Salle salleToEdit = null;
    
    if ("true".equals(editMode)) {
        String idParam = request.getParameter("id");
        if (idParam != null && !idParam.isEmpty()) {
            try {
                int salleId = Integer.parseInt(idParam);
                SalleDAO salleDAO = new SalleDAO();
                salleToEdit = salleDAO.getSalleById(salleId);
            } catch (NumberFormatException e) {
                // ID invalide
            }
        }
    }
    
    boolean isEditMode = salleToEdit != null;
    String pageTitle = isEditMode ? "Modifier une Salle" : "Ajouter une nouvelle salle";
    String buttonText = isEditMode ? "Modifier la salle" : "Ajouter la salle";
    String formAction = isEditMode ? "update" : "add";
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= pageTitle %> - Admin</title>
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
        
        .form-container {
            max-width: 800px;
            margin: 0 auto;
            padding: 30px;
            background: white;
            border-radius: 10px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }
        
        .form-label {
            font-weight: 600;
            color: #333;
            margin-bottom: 8px;
        }
        
        .form-control, .form-select {
            border-radius: 8px;
            border: 1px solid #ddd;
            padding: 10px 15px;
            transition: all 0.3s;
        }
        
        .form-control:focus, .form-select:focus {
            border-color: #0d6efd;
            box-shadow: 0 0 0 0.2rem rgba(13, 110, 253, 0.25);
        }
        
        .btn-submit {
            background: linear-gradient(135deg, #0d6efd 0%, #0a58ca 100%);
            border: none;
            padding: 12px 30px;
            font-weight: 600;
            border-radius: 8px;
            color: white;
            transition: all 0.3s;
            width: 100%;
        }
        
        .btn-edit {
            background: linear-gradient(135deg, #ffc107 0%, #e0a800 100%);
            border: none;
            padding: 12px 30px;
            font-weight: 600;
            border-radius: 8px;
            color: white;
            transition: all 0.3s;
            width: 100%;
        }
        
        .btn-submit:hover, .btn-edit:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(13, 110, 253, 0.3);
        }
        
        .equipement-checkbox {
            margin-bottom: 8px;
        }
        
        .preview-image {
            max-width: 200px;
            max-height: 150px;
            border-radius: 8px;
            margin-top: 10px;
            border: 2px solid #dee2e6;
        }
        
        .current-image {
            max-width: 150px;
            border-radius: 8px;
            margin-top: 10px;
            border: 2px solid #0d6efd;
        }
        
        @media (max-width: 768px) {
            .sidebar {
                min-height: auto;
                position: static;
            }
            
            .main-content {
                padding-top: 0;
            }
            
            .form-container {
                padding: 20px;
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
                            <a class="nav-link" href="${pageContext.request.contextPath}/admin/salles.jsp">
                                <i class="bi bi-door-open"></i> Gestion des Salles
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link active" href="${pageContext.request.contextPath}/admin/add-salle.jsp">
                                <i class="bi bi-plus-circle"></i> <%= isEditMode ? "Modifier Salle" : "Ajouter Salle" %>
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
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h1 class="h2">
                        <i class="bi bi-plus-circle me-2"></i><%= pageTitle %>
                    </h1>
                    <a href="${pageContext.request.contextPath}/admin/salles.jsp" 
                       class="btn btn-outline-secondary">
                        <i class="bi bi-arrow-left me-1"></i> Retour à la liste
                    </a>
                </div>

                <!-- Messages d'alerte -->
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

                <!-- Formulaire -->
                <div class="form-container">
                    <form action="${pageContext.request.contextPath}/salle" method="post" 
                          id="salleForm" enctype="multipart/form-data">
                        <input type="hidden" name="action" value="<%= formAction %>">
                        <% if (isEditMode) { %>
                        <input type="hidden" name="id" value="<%= salleToEdit.getId() %>">
                        <% } %>
                        
                        <!-- Nom et Type -->
                        <div class="row mb-3">
                            <div class="col-md-6">
                                <label for="nom" class="form-label">Nom de la salle *</label>
                                <input type="text" class="form-control" id="nom" name="nom" 
                                       required placeholder="Ex: Suite Présidentielle"
                                       value="<%= isEditMode && salleToEdit.getNom() != null ? salleToEdit.getNom() : "" %>">
                            </div>
                            <div class="col-md-6">
                                <label for="type" class="form-label">Type de salle *</label>
                                <select class="form-select" id="type" name="type" required>
                                    <option value="">Sélectionner un type</option>
                                    <option value="suite" <%= isEditMode && "suite".equals(salleToEdit.getType()) ? "selected" : "" %>>Suite</option>
                                    <option value="chambre" <%= isEditMode && "chambre".equals(salleToEdit.getType()) ? "selected" : "" %>>Chambre</option>
                                    <option value="conference" <%= isEditMode && "conference".equals(salleToEdit.getType()) ? "selected" : "" %>>Salle de conférence</option>
                                    <option value="reception" <%= isEditMode && "reception".equals(salleToEdit.getType()) ? "selected" : "" %>>Salle de réception</option>
                                    <option value="restaurant" <%= isEditMode && "restaurant".equals(salleToEdit.getType()) ? "selected" : "" %>>Restaurant</option>
                                    <option value="spa" <%= isEditMode && "spa".equals(salleToEdit.getType()) ? "selected" : "" %>>Spa/Salon de beauté</option>
                                    <option value="autre" <%= isEditMode && "autre".equals(salleToEdit.getType()) ? "selected" : "" %>>Autre</option>
                                </select>
                            </div>
                        </div>

                        <!-- Capacité et Prix -->
                        <div class="row mb-3">
                            <div class="col-md-6">
                                <label for="capacite" class="form-label">Capacité (personnes) *</label>
                                <input type="number" class="form-control" id="capacite" 
                                       name="capacite" required min="1" max="1000" 
                                       value="<%= isEditMode ? salleToEdit.getCapacite() : "2" %>">
                            </div>
                            <div class="col-md-6">
                                <label for="prix_heure" class="form-label">Prix par nuit (€) *</label>
                                <div class="input-group">
                                    <input type="number" class="form-control" id="prix_heure" 
                                           name="prix_heure" required min="0" step="0.01" 
                                           value="<%= isEditMode ? salleToEdit.getPrixHeure() : "100.00" %>">
                                    <span class="input-group-text">€</span>
                                </div>
                            </div>
                        </div>

                        <!-- Statut -->
                        <div class="mb-3">
                            <label for="statut" class="form-label">Statut *</label>
                            <select class="form-select" id="statut" name="statut" required>
                                <option value="disponible" <%= isEditMode && "disponible".equals(salleToEdit.getStatut()) ? "selected" : "" %>>Disponible</option>
                                <option value="reservee" <%= isEditMode && "reservee".equals(salleToEdit.getStatut()) ? "selected" : "" %>>Réservée</option>
                                <option value="maintenance" <%= isEditMode && "maintenance".equals(salleToEdit.getStatut()) ? "selected" : "" %>>En maintenance</option>
                                <option value="nettoyage" <%= isEditMode && "nettoyage".equals(salleToEdit.getStatut()) ? "selected" : "" %>>En nettoyage</option>
                            </select>
                        </div>

                        <!-- Description -->
                        <div class="mb-3">
                            <label for="description" class="form-label">Description *</label>
                            <textarea class="form-control" id="description" name="description" 
                                      rows="3" required 
                                      placeholder="Description détaillée de la salle..."><%= isEditMode && salleToEdit.getDescription() != null ? salleToEdit.getDescription() : "" %></textarea>
                        </div>

                        <!-- Équipements -->
                        <div class="mb-3">
                            <label class="form-label">Équipements disponibles</label>
                            <div class="row">
                                <% 
                                    String equipements = isEditMode ? salleToEdit.getEquipements() : "";
                                    String[] equipArray = equipements != null ? equipements.split(",") : new String[0];
                                    java.util.List<String> equipList = new java.util.ArrayList<>();
                                    for (String eq : equipArray) {
                                        equipList.add(eq.trim().toLowerCase());
                                    }
                                %>
                                <div class="col-md-4 equipement-checkbox">
                                    <div class="form-check">
                                        <input class="form-check-input" type="checkbox" 
                                               name="equipements" value="wifi" id="wifi"
                                               <%= equipList.contains("wifi") ? "checked" : "" %>>
                                        <label class="form-check-label" for="wifi">
                                            <i class="bi bi-wifi me-1"></i> WiFi gratuit
                                        </label>
                                    </div>
                                </div>
                                <div class="col-md-4 equipement-checkbox">
                                    <div class="form-check">
                                        <input class="form-check-input" type="checkbox" 
                                               name="equipements" value="climatisation" id="climatisation"
                                               <%= equipList.contains("climatisation") ? "checked" : "" %>>
                                        <label class="form-check-label" for="climatisation">
                                            <i class="bi bi-thermometer-snow me-1"></i> Climatisation
                                        </label>
                                    </div>
                                </div>
                                <div class="col-md-4 equipement-checkbox">
                                    <div class="form-check">
                                        <input class="form-check-input" type="checkbox" 
                                               name="equipements" value="tv" id="tv"
                                               <%= equipList.contains("tv") ? "checked" : "" %>>
                                        <label class="form-check-label" for="tv">
                                            <i class="bi bi-tv me-1"></i> TV écran plat
                                        </label>
                                    </div>
                                </div>
                                <div class="col-md-4 equipement-checkbox">
                                    <div class="form-check">
                                        <input class="form-check-input" type="checkbox" 
                                               name="equipements" value="minibar" id="minibar"
                                               <%= equipList.contains("minibar") ? "checked" : "" %>>
                                        <label class="form-check-label" for="minibar">
                                            <i class="bi bi-cup-straw me-1"></i> Minibar
                                        </label>
                                    </div>
                                </div>
                                <div class="col-md-4 equipement-checkbox">
                                    <div class="form-check">
                                        <input class="form-check-input" type="checkbox" 
                                               name="equipements" value="coffre" id="coffre"
                                               <%= equipList.contains("coffre") ? "checked" : "" %>>
                                        <label class="form-check-label" for="coffre">
                                            <i class="bi bi-safe me-1"></i> Coffre-fort
                                        </label>
                                    </div>
                                </div>
                                <div class="col-md-4 equipement-checkbox">
                                    <div class="form-check">
                                        <input class="form-check-input" type="checkbox" 
                                               name="equipements" value="sdb" id="sdb"
                                               <%= equipList.contains("sdb") || equipList.contains("salle de bain") ? "checked" : "" %>>
                                        <label class="form-check-label" for="sdb">
                                            <i class="bi bi-droplet me-1"></i> Salle de bain privée
                                        </label>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Autres équipements -->
                        <div class="mb-3">
                            <label for="equipement_perso" class="form-label">Autres équipements (séparés par des virgules)</label>
                            <input type="text" class="form-control" id="equipement_perso" 
                                   name="equipement_perso" 
                                   placeholder="Ex: Jacuzzi, bureau, fer à repasser, etc."
                                   value="<%= isEditMode && equipements != null ? equipements : "" %>">
                        </div>

                        <!-- Image -->
                        <div class="mb-4">
                            <label for="image" class="form-label">Image de la salle</label>
                            
                            <% if (isEditMode && salleToEdit.getImageUrl() != null && !salleToEdit.getImageUrl().isEmpty()) { %>
                            <div class="mb-2">
                                <p class="mb-1">Image actuelle :</p>
                                <img src="${pageContext.request.contextPath}/<%= salleToEdit.getImageUrl() %>" 
                                     class="current-image" alt="Image actuelle">
                                <input type="hidden" name="current_image" value="<%= salleToEdit.getImageUrl() %>">
                            </div>
                            <% } %>
                            
                            <input type="file" class="form-control" id="image" name="image" 
                                   accept="image/*" onchange="previewImage(event)">
                            <small class="text-muted">Formats acceptés: JPG, PNG, GIF. Max: 10MB</small>
                            <img id="imagePreview" class="preview-image" alt="Aperçu de l'image" style="display: none;">
                        </div>

                        <!-- Boutons -->
                        <div class="d-flex justify-content-between mt-4">
                            <a href="${pageContext.request.contextPath}/admin/salles.jsp" 
                               class="btn btn-outline-secondary">
                                <i class="bi bi-x-circle me-1"></i> Annuler
                            </a>
                            <button type="submit" class="<%= isEditMode ? "btn-edit" : "btn-submit" %>">
                                <i class="bi bi-<%= isEditMode ? "check-circle" : "plus-circle" %> me-1"></i> <%= buttonText %>
                            </button>
                        </div>
                    </form>
                </div>
            </main>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Prévisualisation de l'image
        function previewImage(event) {
            const input = event.target;
            const preview = document.getElementById('imagePreview');
            const file = input.files[0];
            
            if (file) {
                // Vérifier la taille
                if (file.size > 10 * 1024 * 1024) {
                    alert('L\'image est trop volumineuse (max 10MB)');
                    input.value = '';
                    preview.style.display = 'none';
                    return;
                }
                
                // Vérifier le type
                const validTypes = ['image/jpeg', 'image/png', 'image/gif', 'image/webp'];
                if (!validTypes.includes(file.type)) {
                    alert('Format d\'image non supporté. Utilisez JPG, PNG, GIF ou WebP');
                    input.value = '';
                    preview.style.display = 'none';
                    return;
                }
                
                // Afficher l'aperçu
                const reader = new FileReader();
                reader.onload = function(e) {
                    preview.src = e.target.result;
                    preview.style.display = 'block';
                };
                reader.readAsDataURL(file);
            } else {
                preview.style.display = 'none';
            }
        }
        
        // Validation du formulaire
        document.getElementById('salleForm').addEventListener('submit', function(e) {
            const nom = document.getElementById('nom').value.trim();
            const capacite = document.getElementById('capacite').value;
            const prixHeure = document.getElementById('prix_heure').value;
            const description = document.getElementById('description').value.trim();
            
            // Validation du nom
            if (!nom) {
                e.preventDefault();
                alert('Veuillez saisir un nom pour la salle');
                document.getElementById('nom').focus();
                return;
            }
            
            // Validation de la capacité
            if (capacite < 1 || capacite > 1000) {
                e.preventDefault();
                alert('La capacité doit être entre 1 et 1000 personnes');
                document.getElementById('capacite').focus();
                return;
            }
            
            // Validation du prix
            if (prixHeure <= 0) {
                e.preventDefault();
                alert('Le prix doit être supérieur à 0');
                document.getElementById('prix_heure').focus();
                return;
            }
            
            // Validation de la description
            if (!description) {
                e.preventDefault();
                alert('Veuillez saisir une description');
                document.getElementById('description').focus();
                return;
            }
            
            // Si tout est valide, on peut afficher un message de confirmation
            const action = "<%= isEditMode ? "modifier" : "ajouter" %>";
            if (confirm('Confirmez-vous ' + action + ' cette salle ?')) {
                // Le formulaire sera soumis
                return true;
            } else {
                e.preventDefault();
                return false;
            }
        });
        
        // Auto-sélectionner la capacité et prix selon le type
        document.getElementById('type').addEventListener('change', function() {
            const type = this.value;
            const capaciteInput = document.getElementById('capacite');
            const prixInput = document.getElementById('prix_heure');
            
            // Ne changer que si ce n'est pas en mode édition
            <% if (!isEditMode) { %>
            // Définir des valeurs par défaut selon le type
            switch(type) {
                case 'suite':
                    capaciteInput.value = '2';
                    prixInput.value = '250.00';
                    break;
                case 'chambre':
                    capaciteInput.value = '2';
                    prixInput.value = '120.00';
                    break;
                case 'conference':
                    capaciteInput.value = '50';
                    prixInput.value = '500.00';
                    break;
                case 'reception':
                    capaciteInput.value = '200';
                    prixInput.value = '1000.00';
                    break;
                case 'restaurant':
                    capaciteInput.value = '100';
                    prixInput.value = '0.00';
                    break;
                case 'spa':
                    capaciteInput.value = '10';
                    prixInput.value = '150.00';
                    break;
                default:
                    capaciteInput.value = '2';
                    prixInput.value = '100.00';
            }
            <% } %>
        });
        
        // Au chargement de la page, pour le mode édition
        <% if (isEditMode) { %>
        document.addEventListener('DOMContentLoaded', function() {
            console.log('Mode édition activé pour la salle: <%= salleToEdit.getNom() %>');
        });
        <% } %>
    </script>
</body>
</html>