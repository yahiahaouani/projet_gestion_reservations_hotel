<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (session == null || session.getAttribute("user") == null 
        || !"admin".equals(session.getAttribute("userRole"))) {
        response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
        return;
    }
    String id = request.getParameter("id");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Modifier Salle - Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.8.1/font/bootstrap-icons.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
    <nav class="navbar navbar-expand-lg navbar-dark bg-dark fixed-top">
        <div class="container">
            <a class="navbar-brand" href="${pageContext.request.contextPath}/admin/dashboard.jsp">
                <i class="bi bi-building"></i> Hotel Grand Luxe <span class="badge bg-warning">Admin</span>
            </a>
            <div class="navbar-nav ms-auto">
                <a class="nav-link" href="${pageContext.request.contextPath}/admin/salles.jsp">
                    <i class="bi bi-arrow-left me-1"></i>Retour
                </a>
            </div>
        </div>
    </nav>

    <div class="container mt-5 pt-5">
        <div class="row justify-content-center">
            <div class="col-md-8">
                <div class="card">
                    <div class="card-header bg-primary text-white">
                        <h4 class="mb-0"><i class="bi bi-pencil me-2"></i>Modifier la salle</h4>
                    </div>
                    <div class="card-body">
                        <form action="${pageContext.request.contextPath}/salle" method="post" enctype="multipart/form-data">
                            <input type="hidden" name="action" value="update">
                            <input type="hidden" name="id" value="<%= id %>">
                            
                            <div class="row">
                                <div class="col-md-6 mb-3">
                                    <label for="nom" class="form-label">Nom de la salle *</label>
                                    <input type="text" class="form-control" id="nom" name="nom" 
                                           value="Salle Émeraude" required>
                                </div>
                                
                                <div class="col-md-6 mb-3">
                                    <label for="capacite" class="form-label">Capacité (personnes) *</label>
                                    <input type="number" class="form-control" id="capacite" name="capacite" 
                                           value="50" required min="1">
                                </div>
                                
                                <div class="col-md-6 mb-3">
                                    <label for="prix_heure" class="form-label">Prix par heure (€) *</label>
                                    <input type="number" step="0.01" class="form-control" id="prix_heure" name="prix_heure" 
                                           value="150.00" required>
                                </div>
                                
                                <div class="col-md-6 mb-3">
                                    <label for="image" class="form-label">Image de la salle</label>
                                    <input type="file" class="form-control" id="image" name="image" accept="image/*">
                                    <small class="text-muted">Laissez vide pour garder l'image actuelle</small>
                                </div>
                                
                                <div class="col-12 mb-3">
                                    <label for="equipements" class="form-label">Équipements disponibles</label>
                                    <textarea class="form-control" id="equipements" name="equipements" rows="2">
Projecteur, Wi-Fi, Tableau blanc, Climatisation
                                    </textarea>
                                </div>
                                
                                <div class="col-12 mb-3">
                                    <label for="description" class="form-label">Description *</label>
                                    <textarea class="form-control" id="description" name="description" rows="4" required>
Salle de réunion élégante pour conférences et réunions d'affaires. Équipée des dernières technologies.
                                    </textarea>
                                </div>
                                
                                <div class="col-12 mb-4">
                                    <div class="form-check">
                                        <input class="form-check-input" type="checkbox" id="disponible" name="disponible" checked>
                                        <label class="form-check-label" for="disponible">
                                            Salle disponible pour réservation
                                        </label>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="d-flex justify-content-between">
                                <a href="${pageContext.request.contextPath}/admin/salles.jsp" 
                                   class="btn btn-secondary">Annuler</a>
                                <button type="submit" class="btn btn-primary">
                                    <i class="bi bi-check-circle me-1"></i>Enregistrer les modifications
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>