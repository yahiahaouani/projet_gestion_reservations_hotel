<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hotel Grand Luxe - Gestion des Salles</title>
    
    <!-- Meta tags SEO -->
    <meta name="description" content="Système de gestion des salles d'événements de l'Hôtel Grand Luxe. Réservez vos salles de conférence, réunions et événements en ligne.">
    <meta name="keywords" content="hôtel, salles, réservation, événements, conférence, réunion">
    
    <!-- Bootstrap 5 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700&family=Playfair+Display:wght@400;500;600&display=swap" rel="stylesheet">
    
    <!-- CSS Personnalisé -->
    <style>
        :root {
            --primary-color: #0d6efd;
            --secondary-color: #6f42c1;
            --dark-color: #212529;
            --light-color: #f8f9fa;
        }
        
        body {
            font-family: 'Montserrat', sans-serif;
            padding-top: 76px; /* Hauteur navbar */
        }
        
        h1, h2, h3, h4 {
            font-family: 'Playfair Display', serif;
            font-weight: 600;
        }
        
        /* Navigation */
        .navbar {
            background-color: rgba(33, 37, 41, 0.95) !important;
            backdrop-filter: blur(10px);
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            transition: all 0.3s ease;
        }
        
        .navbar-brand {
            font-weight: 700;
            font-size: 1.8rem;
            color: white !important;
        }
        
        /* Hero Section */
        .hero-section {
            position: relative;
            min-height: 100vh;
            display: flex;
            align-items: center;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            overflow: hidden;
        }
        
        .hero-section::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: url('https://images.unsplash.com/photo-1566073771259-6a8506099945?ixlib=rb-4.0.3&auto=format&fit=crop&w=1920&q=80&blur=50') center/cover;
            opacity: 0.3;
            z-index: 1;
        }
        
        .hero-content {
            position: relative;
            z-index: 2;
            color: white;
        }
        
        .hero-title {
            font-size: 3.5rem;
            font-weight: 700;
            margin-bottom: 1.5rem;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
        }
        
        .hero-subtitle {
            font-size: 1.25rem;
            margin-bottom: 2rem;
            opacity: 0.9;
        }
        
        @media (max-width: 768px) {
            .hero-title {
                font-size: 2.5rem;
            }
            .hero-subtitle {
                font-size: 1.1rem;
            }
        }
        
        /* Feature Cards */
        .feature-card {
            border: none;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
            transition: all 0.3s ease;
            height: 100%;
            background: white;
            overflow: hidden;
        }
        
        .feature-card:hover {
            transform: translateY(-10px);
            box-shadow: 0 20px 40px rgba(0,0,0,0.15);
        }
        
        .feature-icon {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 1.5rem;
            font-size: 2rem;
            color: white;
        }
        
        .feature-1 .feature-icon { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); }
        .feature-2 .feature-icon { background: linear-gradient(135deg, #20c997 0%, #0d6efd 100%); }
        .feature-3 .feature-icon { background: linear-gradient(135deg, #fd7e14 0%, #dc3545 100%); }
        
        /* Sections */
        section {
            padding: 5rem 0;
        }
        
        .section-title {
            position: relative;
            margin-bottom: 3rem;
            padding-bottom: 1rem;
        }
        
        .section-title::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 50%;
            transform: translateX(-50%);
            width: 80px;
            height: 4px;
            background: linear-gradient(to right, var(--primary-color), var(--secondary-color));
            border-radius: 2px;
        }
        
        /* Statistics */
        .stat-card {
            background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
            color: white;
            border-radius: 15px;
            padding: 2rem;
            text-align: center;
        }
        
        .stat-number {
            font-size: 3rem;
            font-weight: 700;
            margin-bottom: 0.5rem;
        }
        
        /* Footer */
        .footer {
            background: var(--dark-color);
            color: white;
            padding: 4rem 0 2rem;
        }
        
        .footer a {
            color: #adb5bd;
            text-decoration: none;
            transition: color 0.3s;
        }
        
        .footer a:hover {
            color: white;
        }
        
        /* Buttons */
        .btn-primary {
            background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
            border: none;
            padding: 0.75rem 2rem;
            font-weight: 600;
            border-radius: 10px;
            transition: all 0.3s;
        }
        
        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(13, 110, 253, 0.3);
        }
        
        /* Animation */
        @keyframes fadeInUp {
            from {
                opacity: 0;
                transform: translateY(30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .animate-fade-in-up {
            animation: fadeInUp 0.8s ease-out;
        }
        
        /* Scroll Progress */
        .scroll-progress {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 4px;
            background: linear-gradient(to right, var(--primary-color), var(--secondary-color));
            transform-origin: 0%;
            z-index: 9999;
        }
    </style>
</head>
<body>
    <!-- Navigation -->
    <nav class="navbar navbar-expand-lg navbar-dark fixed-top">
        <div class="container">
            <a class="navbar-brand" href="${pageContext.request.contextPath}/">
                <i class="bi bi-building me-2"></i>Hotel Grand Luxe
            </a>
            
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" 
                    data-bs-target="#navbarMain" aria-controls="navbarMain">
                <span class="navbar-toggler-icon"></span>
            </button>
            
            <div class="collapse navbar-collapse" id="navbarMain">
                <ul class="navbar-nav ms-auto">
                    <li class="nav-item">
                        <a class="nav-link" href="#features">Fonctionnalités</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="#salles">Salles</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="#tarifs">Tarifs</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="#contact">Contact</a>
                    </li>
                    <li class="nav-item ms-2">
                        <a class="nav-link btn btn-outline-light" 
                           href="${pageContext.request.contextPath}/auth/login.jsp">
                            <i class="bi bi-box-arrow-in-right"></i> Connexion
                        </a>
                    </li>
                    <li class="nav-item ms-2">
                        <a class="nav-link btn btn-primary" 
                           href="${pageContext.request.contextPath}/auth/register.jsp">
                            <i class="bi bi-person-plus"></i> Inscription
                        </a>
                    </li>
                </ul>
            </div>
        </div>
    </nav>

    <!-- Hero Section -->
    <section class="hero-section">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-lg-7">
                    <div class="hero-content animate-fade-in-up">
                        <h1 class="hero-title">
                            Gestion Intelligente<br>de Vos Salles d'Événements
                        </h1>
                        <p class="hero-subtitle">
                            Réservez facilement les salles de conférence, de réunion et d'événements 
                            de l'hôtel Grand Luxe. Système de gestion en temps réel avec interface moderne.
                        </p>
                        <div class="d-flex flex-wrap gap-3">
                            <a href="${pageContext.request.contextPath}/auth/register.jsp" 
                               class="btn btn-primary btn-lg px-4 py-3">
                                <i class="bi bi-person-plus me-2"></i>Créer un compte gratuit
                            </a>
                            <a href="#features" 
                               class="btn btn-outline-light btn-lg px-4 py-3">
                                <i class="bi bi-play-circle me-2"></i>Voir la démo
                            </a>
                        </div>
                        <div class="mt-4">
                            <small class="text-light opacity-75">
                                <i class="bi bi-shield-check me-1"></i>100% sécurisé • 
                                <i class="bi bi-clock me-1 ms-2"></i>Disponible 24h/24 • 
                                <i class="bi bi-people me-1 ms-2"></i>+500 clients satisfaits
                            </small>
                        </div>
                    </div>
                </div>
                <div class="col-lg-5 d-none d-lg-block">
                    <!-- Illustration ou image -->
                </div>
            </div>
        </div>
    </section>

    <!-- Features Section -->
    <section id="features" class="py-5">
        <div class="container">
            <div class="text-center mb-5">
                <h2 class="section-title display-4 fw-bold">Fonctionnalités Principales</h2>
                <p class="text-muted fs-5">Découvrez notre système de gestion complet</p>
            </div>
            
            <div class="row g-4">
                <div class="col-lg-4 col-md-6">
                    <div class="card feature-card feature-1 h-100">
                        <div class="card-body p-4">
                            <div class="feature-icon mb-4">
                                <i class="bi bi-calendar-check"></i>
                            </div>
                            <h3 class="card-title h4 mb-3">Réservation en Ligne</h3>
                            <p class="card-text text-muted">
                                Réservez vos salles en quelques clics. Interface intuitive 
                                et calendrier en temps réel. Recevez une confirmation instantanée.
                            </p>
                            <ul class="list-unstyled mt-3">
                                <li><i class="bi bi-check-circle text-success me-2"></i>Calendrier interactif</li>
                                <li><i class="bi bi-check-circle text-success me-2"></i>Disponibilité en temps réel</li>
                                <li><i class="bi bi-check-circle text-success me-2"></i>Confirmation immédiate</li>
                            </ul>
                        </div>
                    </div>
                </div>
                
                <div class="col-lg-4 col-md-6">
                    <div class="card feature-card feature-2 h-100">
                        <div class="card-body p-4">
                            <div class="feature-icon mb-4">
                                <i class="bi bi-graph-up"></i>
                            </div>
                            <h3 class="card-title h4 mb-3">Gestion Optimisée</h3>
                            <p class="card-text text-muted">
                                Suivez vos réservations, générez des rapports et gérez vos 
                                événements depuis un tableau de bord unique.
                            </p>
                            <ul class="list-unstyled mt-3">
                                <li><i class="bi bi-check-circle text-success me-2"></i>Tableau de bord personnalisé</li>
                                <li><i class="bi bi-check-circle text-success me-2"></i>Rapports détaillés</li>
                                <li><i class="bi bi-check-circle text-success me-2"></i>Notifications automatiques</li>
                            </ul>
                        </div>
                    </div>
                </div>
                
                <div class="col-lg-4 col-md-6">
                    <div class="card feature-card feature-3 h-100">
                        <div class="card-body p-4">
                            <div class="feature-icon mb-4">
                                <i class="bi bi-shield-check"></i>
                            </div>
                            <h3 class="card-title h4 mb-3">Sécurité Maximale</h3>
                            <p class="card-text text-muted">
                                Système sécurisé avec chiffrement SSL, authentification 
                                à deux facteurs et sauvegarde automatique des données.
                            </p>
                            <ul class="list-unstyled mt-3">
                                <li><i class="bi bi-check-circle text-success me-2"></i>Chiffrement SSL 256-bit</li>
                                <li><i class="bi bi-check-circle text-success me-2"></i>Authentification 2FA</li>
                                <li><i class="bi bi-check-circle text-success me-2"></i>Sauvegarde quotidienne</li>
                            </ul>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Statistics Section -->
    <section class="py-5 bg-dark text-white">
        <div class="container">
            <div class="row text-center g-4">
                <div class="col-md-3 col-6">
                    <div class="stat-card">
                        <div class="stat-number">50+</div>
                        <div class="stat-label">Salles Disponibles</div>
                    </div>
                </div>
                <div class="col-md-3 col-6">
                    <div class="stat-card">
                        <div class="stat-number">1000+</div>
                        <div class="stat-label">Événements Organisés</div>
                    </div>
                </div>
                <div class="col-md-3 col-6">
                    <div class="stat-card">
                        <div class="stat-number">500+</div>
                        <div class="stat-label">Clients Satisfaits</div>
                    </div>
                </div>
                <div class="col-md-3 col-6">
                    <div class="stat-card">
                        <div class="stat-number">24/7</div>
                        <div class="stat-label">Support Disponible</div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Call to Action -->
    <section class="py-5" style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);">
        <div class="container text-center text-white">
            <h2 class="display-4 fw-bold mb-4">Prêt à révolutionner votre gestion d'événements ?</h2>
            <p class="fs-5 mb-5 opacity-90">Rejoignez des centaines d'entreprises qui nous font confiance</p>
            <a href="${pageContext.request.contextPath}/auth/register.jsp" 
               class="btn btn-light btn-lg px-5 py-3 fw-bold">
                <i class="bi bi-rocket-takeoff me-2"></i>Commencer gratuitement
            </a>
            <p class="mt-3 small opacity-75">Essai de 30 jours • Aucune carte requise</p>
        </div>
    </section>

    <!-- Footer -->
    <footer class="footer">
        <div class="container">
            <div class="row">
                <div class="col-lg-4 mb-4">
                    <h3 class="h4 mb-3">
                        <i class="bi bi-building me-2"></i>Hotel Grand Luxe
                    </h3>
                    <p class="text-muted">
                        Système de gestion des salles d'événements. 
                        Simplifiez l'organisation de vos réunions et conférences.
                    </p>
                </div>
                <div class="col-lg-2 col-md-4 mb-4">
                    <h5 class="h6 mb-3">Navigation</h5>
                    <ul class="list-unstyled">
                        <li class="mb-2"><a href="${pageContext.request.contextPath}/">Accueil</a></li>
                        <li class="mb-2"><a href="#features">Fonctionnalités</a></li>
                        <li class="mb-2"><a href="#salles">Salles</a></li>
                        <li class="mb-2"><a href="#tarifs">Tarifs</a></li>
                    </ul>
                </div>
                <div class="col-lg-2 col-md-4 mb-4">
                    <h5 class="h6 mb-3">Compte</h5>
                    <ul class="list-unstyled">
                        <li class="mb-2"><a href="${pageContext.request.contextPath}/auth/login.jsp">Connexion</a></li>
                        <li class="mb-2"><a href="${pageContext.request.contextPath}/auth/register.jsp">Inscription</a></li>
                        <li class="mb-2"><a href="#">Mot de passe oublié</a></li>
                    </ul>
                </div>
                <div class="col-lg-4 col-md-4 mb-4">
                    <h5 class="h6 mb-3">Contact</h5>
                    <ul class="list-unstyled">
                        <li class="mb-2">
                            <i class="bi bi-geo-alt me-2"></i>123 Avenue des Champs-Élysées, 75008 Paris
                        </li>
                        <li class="mb-2">
                            <i class="bi bi-telephone me-2"></i>+33 1 23 45 67 89
                        </li>
                        <li class="mb-2">
                            <i class="bi bi-envelope me-2"></i>contact@hotelgrandluxe.fr
                        </li>
                    </ul>
                </div>
            </div>
            <hr class="my-4" style="border-color: #495057;">
            <div class="row">
                <div class="col-md-6">
                    <p class="text-muted small">
                        &copy; 2024 Hotel Grand Luxe. Tous droits réservés.
                    </p>
                </div>
                <div class="col-md-6 text-md-end">
                    <a href="#" class="text-muted me-3 small">Mentions légales</a>
                    <a href="#" class="text-muted me-3 small">Politique de confidentialité</a>
                    <a href="#" class="text-muted small">Conditions d'utilisation</a>
                </div>
            </div>
        </div>
    </footer>

    <!-- Scripts -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Animation au scroll
        document.addEventListener('DOMContentLoaded', function() {
            // Smooth scroll
            document.querySelectorAll('a[href^="#"]').forEach(anchor => {
                anchor.addEventListener('click', function (e) {
                    e.preventDefault();
                    const target = document.querySelector(this.getAttribute('href'));
                    if (target) {
                        target.scrollIntoView({
                            behavior: 'smooth',
                            block: 'start'
                        });
                    }
                });
            });
            
            // Navbar scroll effect
            window.addEventListener('scroll', function() {
                const navbar = document.querySelector('.navbar');
                if (window.scrollY > 100) {
                    navbar.style.backgroundColor = 'rgba(33, 37, 41, 0.98)';
                    navbar.style.padding = '0.5rem 0';
                } else {
                    navbar.style.backgroundColor = 'rgba(33, 37, 41, 0.95)';
                    navbar.style.padding = '1rem 0';
                }
            });
            
            // Animation des éléments au scroll
            const observerOptions = {
                threshold: 0.1,
                rootMargin: '0px 0px -50px 0px'
            };
            
            const observer = new IntersectionObserver((entries) => {
                entries.forEach(entry => {
                    if (entry.isIntersecting) {
                        entry.target.classList.add('animate-fade-in-up');
                    }
                });
            }, observerOptions);
            
            // Observer les cartes de features
            document.querySelectorAll('.feature-card').forEach(card => {
                observer.observe(card);
            });
        });
    </script>
</body>
</html>