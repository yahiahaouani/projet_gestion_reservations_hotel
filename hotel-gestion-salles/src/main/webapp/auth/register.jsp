<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Inscription - Hotel Grand Luxe</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.8.1/font/bootstrap-icons.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <style>
        .register-container {
            min-height: 100vh;
            display: flex;
            align-items: center;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 2rem 0;
        }
        .register-card {
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            overflow: hidden;
        }
        .register-header {
            background: linear-gradient(135deg, #0d6efd 0%, #0a58ca 100%);
            color: white;
            padding: 2rem;
            text-align: center;
        }
        .register-body {
            padding: 2.5rem;
        }
        .form-control-lg {
            border-radius: 10px;
            padding: 0.75rem 1rem;
        }
        .btn-register {
            background: linear-gradient(135deg, #0d6efd 0%, #0a58ca 100%);
            border: none;
            padding: 0.75rem;
            font-weight: 600;
            border-radius: 10px;
            width: 100%;
        }
    </style>
</head>
<body>
    <div class="register-container">
        <div class="container">
            <div class="row justify-content-center">
                <div class="col-md-8 col-lg-6">
                    <div class="register-card">
                        <div class="register-header">
                            <h2 class="mb-3"><i class="bi bi-building"></i> Hotel Grand Luxe</h2>
                            <p class="mb-0">Création de votre compte</p>
                        </div>
                        <div class="register-body">
                            <%
                                String error = request.getParameter("error");
                                if (error != null) {
                            %>
                            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                                <i class="bi bi-exclamation-triangle me-2"></i> <%= error %>
                                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                            </div>
                            <%
                                }
                            %>
                            
                            <form action="${pageContext.request.contextPath}/auth" method="post">
                                <input type="hidden" name="action" value="register">
                                
                                <div class="row">
                                    <div class="col-md-12 mb-3">
                                        <label for="nom" class="form-label">Nom complet *</label>
                                        <div class="input-group">
                                            <span class="input-group-text"><i class="bi bi-person"></i></span>
                                            <input type="text" class="form-control form-control-lg" 
                                                   id="nom" name="nom" required 
                                                   placeholder="Votre nom complet">
                                        </div>
                                    </div>
                                    
                                    <div class="col-md-12 mb-3">
                                        <label for="email" class="form-label">Adresse Email *</label>
                                        <div class="input-group">
                                            <span class="input-group-text"><i class="bi bi-envelope"></i></span>
                                            <input type="email" class="form-control form-control-lg" 
                                                   id="email" name="email" required 
                                                   placeholder="votre@email.com">
                                        </div>
                                    </div>
                                    
                                    <div class="col-md-6 mb-3">
                                        <label for="password" class="form-label">Mot de passe *</label>
                                        <div class="input-group">
                                            <span class="input-group-text"><i class="bi bi-lock"></i></span>
                                            <input type="password" class="form-control form-control-lg" 
                                                   id="password" name="password" required
                                                   placeholder="Minimum 6 caractères">
                                        </div>
                                    </div>
                                    
                                    <div class="col-md-6 mb-4">
                                        <label for="confirm_password" class="form-label">Confirmation *</label>
                                        <div class="input-group">
                                            <span class="input-group-text"><i class="bi bi-lock-fill"></i></span>
                                            <input type="password" class="form-control form-control-lg" 
                                                   id="confirm_password" name="confirm_password" required
                                                   placeholder="Retapez votre mot de passe">
                                        </div>
                                    </div>
                                </div>
                                
                                <div class="mb-4 form-check">
                                    <input type="checkbox" class="form-check-input" id="terms" required>
                                    <label class="form-check-label" for="terms">
                                        J'accepte les <a href="#" class="text-decoration-none">conditions d'utilisation</a>
                                    </label>
                                </div>
                                
                                <button type="submit" class="btn btn-register btn-lg mb-4">
                                    <i class="bi bi-person-plus me-2"></i>Créer mon compte
                                </button>
                                
                                <div class="text-center">
                                    <p class="mb-2">Vous avez déjà un compte ?</p>
                                    <a href="${pageContext.request.contextPath}/auth/login.jsp" 
                                       class="btn btn-outline-primary">
                                        <i class="bi bi-box-arrow-in-right me-1"></i>Se connecter
                                    </a>
                                    <p class="mt-3">
                                        <a href="${pageContext.request.contextPath}/" class="text-decoration-none">
                                            <i class="bi bi-arrow-left me-1"></i>Retour à l'accueil
                                        </a>
                                    </p>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Validation des mots de passe
        document.querySelector('form').addEventListener('submit', function(e) {
            const password = document.getElementById('password').value;
            const confirmPassword = document.getElementById('confirm_password').value;
            
            if (password !== confirmPassword) {
                e.preventDefault();
                alert('Les mots de passe ne correspondent pas!');
                return false;
            }
            
            if (password.length < 6) {
                e.preventDefault();
                alert('Le mot de passe doit contenir au moins 6 caractères!');
                return false;
            }
            
            return true;
        });
    </script>
</body>
</html>