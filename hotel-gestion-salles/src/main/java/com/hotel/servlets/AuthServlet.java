package com.hotel.servlets;

import com.hotel.beans.User;
import com.hotel.dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/auth")
public class AuthServlet extends HttpServlet {
    private UserDAO userDAO = new UserDAO();
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        
        if ("login".equals(action)) {
            login(request, response);
        } else if ("register".equals(action)) {
            register(request, response);
        } else if ("logout".equals(action)) {
            logout(request, response);
        }
    }
    
    private void login(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        
        System.out.println("Login attempt - Email: " + email + ", Password: " + password);
        
        User user = userDAO.authenticate(email, password);
        
        if (user != null) {
            System.out.println("User authenticated: " + user.getEmail() + ", Role: " + user.getRole());
            
            HttpSession session = request.getSession();
            session.setAttribute("user", user);
            session.setAttribute("userId", user.getId());
            session.setAttribute("userRole", user.getRole());
            session.setAttribute("userNom", user.getNom());
            
            // DÉBOGAGE : Afficher les attributs de session
            System.out.println("Session attributes after login:");
            System.out.println("- user: " + session.getAttribute("user"));
            System.out.println("- userId: " + session.getAttribute("userId"));
            System.out.println("- userRole: " + session.getAttribute("userRole"));
            
            String contextPath = request.getContextPath();
            
            if ("admin".equals(user.getRole())) {
                System.out.println("Redirecting admin to: " + contextPath + "/admin/dashboard.jsp");
                response.sendRedirect(contextPath + "/admin/dashboard.jsp");
            } else {
                System.out.println("Redirecting user to: " + contextPath + "/user/dashboard.jsp");
                response.sendRedirect(contextPath + "/user/dashboard.jsp");
            }
        } else {
            System.out.println("Authentication failed for email: " + email);
            
            String errorMsg = "Email ou mot de passe incorrect";
            response.sendRedirect(request.getContextPath() + "/auth/login.jsp?error=" 
                + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
        }
    }
    
    private void register(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String nom = request.getParameter("nom");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirm_password");
        
        if (!password.equals(confirmPassword)) {
            request.setAttribute("error", "Les mots de passe ne correspondent pas");
            request.getRequestDispatcher("/auth/register.jsp").forward(request, response);
            return;
        }
        
        if (userDAO.emailExists(email)) {
            request.setAttribute("error", "Cet email est déjà utilisé");
            request.getRequestDispatcher("/auth/register.jsp").forward(request, response);
            return;
        }
        
        User user = new User(nom, email, password, "user");
        
        if (userDAO.register(user)) {
            request.setAttribute("success", "Compte créé avec succès! Connectez-vous.");
            request.getRequestDispatcher("/auth/login.jsp").forward(request, response);
        } else {
            request.setAttribute("error", "Erreur lors de la création du compte");
            request.getRequestDispatcher("/auth/register.jsp").forward(request, response);
        }
    }
    
    private void logout(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String action = request.getParameter("action");
        
        if ("logout".equals(action)) {
            logout(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
        }
    }
}