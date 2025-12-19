package com.hotel.servlets;

import com.hotel.beans.Salle;
import com.hotel.dao.SalleDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.io.File;

@WebServlet("/salle")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024, // 1MB
    maxFileSize = 1024 * 1024 * 10,   // 10MB
    maxRequestSize = 1024 * 1024 * 50 // 50MB
)
public class SalleServlet extends HttpServlet {
    private SalleDAO salleDAO = new SalleDAO();
    
    // Répertoire où les images seront sauvegardées
    private static final String UPLOAD_DIRECTORY = "assets/images";
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || !"admin".equals(session.getAttribute("userRole"))) {
            response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        
        if ("add".equals(action)) {
            addSalle(request, response);
        } else if ("update".equals(action)) {
            updateSalle(request, response);
        } else if ("delete".equals(action)) {
            deleteSalle(request, response);
        }
    }
    
    private void addSalle(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        try {
            // Récupérer les paramètres du formulaire
            String nom = request.getParameter("nom");
            String type = request.getParameter("type");
            int capacite = Integer.parseInt(request.getParameter("capacite"));
            double prixHeure = Double.parseDouble(request.getParameter("prix_heure")); // CORRIGÉ
            String statut = request.getParameter("statut");
            String description = request.getParameter("description");
            
            // Récupérer les équipements (checkboxes + texte)
            String[] equipementsArray = request.getParameterValues("equipements");
            String equipementsText = request.getParameter("equipement_perso");
            
            StringBuilder equipements = new StringBuilder();
            if (equipementsArray != null && equipementsArray.length > 0) {
                equipements.append(String.join(", ", equipementsArray));
            }
            if (equipementsText != null && !equipementsText.trim().isEmpty()) {
                if (equipements.length() > 0) {
                    equipements.append(", ");
                }
                equipements.append(equipementsText.trim());
            }
            
            // Gérer l'upload d'image
            String imageUrl = "assets/images/default-salle.jpg"; // Chemin par défaut
            
            Part filePart = request.getPart("image");
            if (filePart != null && filePart.getSize() > 0 && filePart.getSubmittedFileName() != null 
                && !filePart.getSubmittedFileName().isEmpty()) {
                
                // Créer le répertoire s'il n'existe pas
                String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIRECTORY;
                File uploadDir = new File(uploadPath);
                if (!uploadDir.exists()) {
                    uploadDir.mkdirs();
                }
                
                // Générer un nom de fichier unique
                String fileName = System.currentTimeMillis() + "_" + cleanFileName(filePart.getSubmittedFileName());
                
                String filePath = uploadPath + File.separator + fileName;
                filePart.write(filePath);
                imageUrl = UPLOAD_DIRECTORY + "/" + fileName;
            }
            
            // Créer l'objet Salle
            Salle salle = new Salle(nom, capacite, equipements.toString(), description, prixHeure);
            salle.setType(type);
            salle.setStatut(statut);
            salle.setImageUrl(imageUrl);
            salle.setDisponible("disponible".equals(statut));
            
            if (salleDAO.addSalle(salle)) {
                response.sendRedirect(request.getContextPath() + "/admin/salles.jsp?success=Salle ajoutée avec succès");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/add-salle.jsp?error=Erreur lors de l'ajout de la salle");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            String errorMsg = "Erreur: " + e.getMessage();
            response.sendRedirect(request.getContextPath() + "/admin/add-salle.jsp?error=" 
                + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
        }
    }
    
    private void updateSalle(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            String nom = request.getParameter("nom");
            String type = request.getParameter("type");
            int capacite = Integer.parseInt(request.getParameter("capacite"));
            double prixHeure = Double.parseDouble(request.getParameter("prix_heure")); // CORRIGÉ
            String statut = request.getParameter("statut");
            String description = request.getParameter("description");
            
            // Récupérer les équipements
            String[] equipementsArray = request.getParameterValues("equipements");
            String equipementsText = request.getParameter("equipement_perso");
            
            StringBuilder equipements = new StringBuilder();
            if (equipementsArray != null && equipementsArray.length > 0) {
                equipements.append(String.join(", ", equipementsArray));
            }
            if (equipementsText != null && !equipementsText.trim().isEmpty()) {
                if (equipements.length() > 0) {
                    equipements.append(", ");
                }
                equipements.append(equipementsText.trim());
            }
            
            Salle salle = salleDAO.getSalleById(id);
            if (salle != null) {
                salle.setNom(nom);
                salle.setType(type);
                salle.setCapacite(capacite);
                salle.setEquipements(equipements.toString());
                salle.setDescription(description);
                salle.setPrixHeure(prixHeure);
                salle.setStatut(statut);
                salle.setDisponible("disponible".equals(statut));
                
                // Gérer l'upload d'image si nouveau fichier
                Part filePart = request.getPart("image");
                if (filePart != null && filePart.getSize() > 0 && filePart.getSubmittedFileName() != null 
                    && !filePart.getSubmittedFileName().isEmpty()) {
                    
                    // Créer le répertoire s'il n'existe pas
                    String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIRECTORY;
                    File uploadDir = new File(uploadPath);
                    if (!uploadDir.exists()) {
                        uploadDir.mkdirs();
                    }
                    
                    // Générer un nom de fichier unique
                    String fileName = System.currentTimeMillis() + "_" + cleanFileName(filePart.getSubmittedFileName());
                    
                    String filePath = uploadPath + File.separator + fileName;
                    filePart.write(filePath);
                    salle.setImageUrl(UPLOAD_DIRECTORY + "/" + fileName);
                }
                
                if (salleDAO.updateSalle(salle)) {
                    response.sendRedirect(request.getContextPath() + "/admin/salles.jsp?success=Salle modifiée avec succès");
                } else {
                    response.sendRedirect(request.getContextPath() + "/admin/add-salle.jsp?edit=true&id=" + id + "&error=Erreur lors de la modification");
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/salles.jsp?error=Salle non trouvée");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            String errorMsg = "Erreur: " + e.getMessage();
            response.sendRedirect(request.getContextPath() + "/admin/salles.jsp?error=" 
                + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
        }
    }
    
    private void deleteSalle(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            
            if (salleDAO.deleteSalle(id)) {
                response.sendRedirect(request.getContextPath() + "/admin/salles.jsp?success=Salle supprimée avec succès");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/salles.jsp?error=Erreur lors de la suppression");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/salles.jsp?error=Erreur: " + e.getMessage());
        }
    }
    
    // Nettoyer le nom de fichier pour éviter les problèmes
    private String cleanFileName(String fileName) {
        // Remplacer les caractères spéciaux par des underscores
        return fileName.replaceAll("[^a-zA-Z0-9._-]", "_");
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/admin/salles.jsp");
    }
}