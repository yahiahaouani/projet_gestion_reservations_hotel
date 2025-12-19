package com.hotel.servlets;

import com.hotel.beans.Reservation;
import com.hotel.beans.User;
import com.hotel.dao.ReservationDAO;
import com.hotel.dao.SalleDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;

@WebServlet("/reservation")
public class ReservationServlet extends HttpServlet {
    private ReservationDAO reservationDAO = new ReservationDAO();
    private SalleDAO salleDAO = new SalleDAO();
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        
        if ("create".equals(action)) {
            createReservation(request, response, session);
        } else if ("cancel".equals(action)) {
            cancelReservation(request, response, session);
        } else if ("adminCancel".equals(action)) {
            adminCancelReservation(request, response, session);
        } else if ("confirm".equals(action)) {
            confirmReservation(request, response, session);
        } else if ("update".equals(action)) {
            updateReservation(request, response, session);
        } else if ("delete".equals(action)) {
            deleteReservation(request, response, session);
        }
    }
    
    private void createReservation(HttpServletRequest request, HttpServletResponse response, 
                                  HttpSession session) throws IOException, ServletException {
        
        User user = (User) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
            return;
        }
        
        try {
            int salleId = Integer.parseInt(request.getParameter("salle_id"));
            String dateDebutStr = request.getParameter("date_debut");
            String dateFinStr = request.getParameter("date_fin");
            String motif = request.getParameter("motif");
            
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm");
            LocalDateTime dateDebut = LocalDateTime.parse(dateDebutStr, formatter);
            LocalDateTime dateFin = LocalDateTime.parse(dateFinStr, formatter);
            
            // Validation des dates
            if (dateDebut.isBefore(LocalDateTime.now())) {
                request.setAttribute("error", "La date de début ne peut pas être dans le passé");
                request.getRequestDispatcher("/user/new-reservation.jsp").forward(request, response);
                return;
            }
            
            if (dateFin.isBefore(dateDebut) || dateFin.isEqual(dateDebut)) {
                request.setAttribute("error", "La date de fin doit être après la date de début");
                request.getRequestDispatcher("/user/new-reservation.jsp").forward(request, response);
                return;
            }
            
            // Vérifier que l'utilisateur n'a pas déjà une réservation à ce créneau
            if (reservationDAO.hasUserConflict(user.getId(), dateDebut, dateFin)) {
                request.setAttribute("error", "Vous avez déjà une réservation à ce créneau horaire");
                request.getRequestDispatcher("/user/new-reservation.jsp").forward(request, response);
                return;
            }
            
            // Vérifier que la salle est disponible
            if (!reservationDAO.isSalleAvailable(salleId, dateDebut, dateFin)) {
                request.setAttribute("error", "La salle n'est pas disponible à ce créneau");
                request.getRequestDispatcher("/user/new-reservation.jsp").forward(request, response);
                return;
            }
            
            // Créer la réservation
            Reservation reservation = new Reservation();
            reservation.setUserId(user.getId());
            reservation.setSalleId(salleId);
            reservation.setDateDebut(dateDebut);
            reservation.setDateFin(dateFin);
            reservation.setMotif(motif);
            reservation.setStatut("en attente");
            
            if (reservationDAO.createReservation(reservation)) {
                response.sendRedirect(request.getContextPath() + "/user/mes-reservations.jsp?success=Réservation créée avec succès. Elle sera confirmée après validation.");
            } else {
                request.setAttribute("error", "Erreur lors de la création de la réservation");
                request.getRequestDispatcher("/user/new-reservation.jsp").forward(request, response);
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Erreur: " + e.getMessage());
            request.getRequestDispatcher("/user/new-reservation.jsp").forward(request, response);
        }
    }
    
    private void updateReservation(HttpServletRequest request, HttpServletResponse response, 
                                  HttpSession session) throws IOException, ServletException {
        
        User user = (User) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
            return;
        }
        
        try {
            int reservationId = Integer.parseInt(request.getParameter("id"));
            int salleId = Integer.parseInt(request.getParameter("salle_id"));
            String dateDebutStr = request.getParameter("date_debut");
            String dateFinStr = request.getParameter("date_fin");
            String motif = request.getParameter("motif");
            
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm");
            LocalDateTime dateDebut = LocalDateTime.parse(dateDebutStr, formatter);
            LocalDateTime dateFin = LocalDateTime.parse(dateFinStr, formatter);
            
            // Validation des dates
            if (dateDebut.isBefore(LocalDateTime.now())) {
                request.setAttribute("error", "La date de début ne peut pas être dans le passé");
                request.getRequestDispatcher("/user/edit-reservation.jsp?id=" + reservationId).forward(request, response);
                return;
            }
            
            if (dateFin.isBefore(dateDebut) || dateFin.isEqual(dateDebut)) {
                request.setAttribute("error", "La date de fin doit être après la date de début");
                request.getRequestDispatcher("/user/edit-reservation.jsp?id=" + reservationId).forward(request, response);
                return;
            }
            
            // Vérifier que l'utilisateur n'a pas déjà une autre réservation à ce créneau
            Reservation existingReservation = reservationDAO.getReservationById(reservationId);
            if (existingReservation != null && existingReservation.getUserId() == user.getId()) {
                List<Reservation> userReservations = reservationDAO.getUserReservations(user.getId());
                for (Reservation res : userReservations) {
                    if (res.getId() != reservationId) {
                        LocalDateTime resStart = res.getDateDebut();
                        LocalDateTime resEnd = res.getDateFin();
                        
                        // Vérifier si les dates se chevauchent
                        if ((dateDebut.isBefore(resEnd) && dateFin.isAfter(resStart))) {
                            request.setAttribute("error", "Vous avez déjà une autre réservation à ce créneau");
                            request.getRequestDispatcher("/user/edit-reservation.jsp?id=" + reservationId).forward(request, response);
                            return;
                        }
                    }
                }
            }
            
            // Vérifier que la salle est disponible
            if (!reservationDAO.isSalleAvailable(salleId, dateDebut, dateFin, reservationId)) {
                request.setAttribute("error", "La salle n'est pas disponible à ce créneau");
                request.getRequestDispatcher("/user/edit-reservation.jsp?id=" + reservationId).forward(request, response);
                return;
            }
            
            // Mettre à jour la réservation
            Reservation reservation = reservationDAO.getReservationById(reservationId);
            if (reservation != null && reservation.getUserId() == user.getId()) {
                reservation.setSalleId(salleId);
                reservation.setDateDebut(dateDebut);
                reservation.setDateFin(dateFin);
                reservation.setMotif(motif);
                
                if (reservationDAO.updateReservation(reservation)) {
                    response.sendRedirect(request.getContextPath() + "/user/mes-reservations.jsp?success=Réservation modifiée avec succès");
                } else {
                    request.setAttribute("error", "Erreur lors de la modification de la réservation");
                    request.getRequestDispatcher("/user/edit-reservation.jsp?id=" + reservationId).forward(request, response);
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/user/mes-reservations.jsp?error=Réservation non trouvée ou accès non autorisé");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Erreur: " + e.getMessage());
            request.getRequestDispatcher("/user/mes-reservations.jsp").forward(request, response);
        }
    }
    
    private void cancelReservation(HttpServletRequest request, HttpServletResponse response, 
                                  HttpSession session) throws IOException {
        
        User user = (User) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
            return;
        }
        
        try {
            int reservationId = Integer.parseInt(request.getParameter("id"));
            Reservation reservation = reservationDAO.getReservationById(reservationId);
            
            // Vérifier que l'utilisateur est autorisé à annuler cette réservation
            if (reservation != null && reservation.getUserId() == user.getId()) {
                if (reservationDAO.adminCancelReservation(reservationId)) {                    // zedet mn andi admin****
                    response.sendRedirect(request.getContextPath() + "/user/mes-reservations.jsp?success=Réservation annulée avec succès");
                } else {
                    response.sendRedirect(request.getContextPath() + "/user/mes-reservations.jsp?error=Impossible d'annuler cette réservation (peut-être trop tard)");
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/user/mes-reservations.jsp?error=Réservation non trouvée ou accès non autorisé");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/user/mes-reservations.jsp?error=Erreur: " + e.getMessage());
        }
    }
    
    private void adminCancelReservation(HttpServletRequest request, HttpServletResponse response, 
                                       HttpSession session) throws IOException {
        
        User user = (User) session.getAttribute("user");
        if (user == null || !"admin".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
            return;
        }
        
        try {
            int reservationId = Integer.parseInt(request.getParameter("id"));
            
            if (reservationDAO.adminCancelReservation(reservationId)) {
                response.sendRedirect(request.getContextPath() + "/admin/reservations.jsp?success=Réservation annulée par l'administrateur");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/reservations.jsp?error=Erreur lors de l'annulation");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/reservations.jsp?error=Erreur: " + e.getMessage());
        }
    }
    
    private void confirmReservation(HttpServletRequest request,
            HttpServletResponse response,
            HttpSession session) throws IOException {

User user = (User) session.getAttribute("user");

// Sécurité admin
if (user == null || !"admin".equals(user.getRole())) {
response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
return;
}

try {
int reservationId = Integer.parseInt(request.getParameter("id"));

boolean updated = reservationDAO.updateReservationStatus(reservationId, "confirmée");

if (updated) {
response.sendRedirect(
request.getContextPath() +
"/admin/reservations.jsp?success=Réservation validée avec succès"
);
} else {
response.sendRedirect(
request.getContextPath() +
"/admin/reservations.jsp?error=Impossible de valider la réservation"
);
}

} catch (Exception e) {
e.printStackTrace();
response.sendRedirect(
request.getContextPath() +
"/admin/reservations.jsp?error=Erreur serveur"
);
}
}

    
    private void deleteReservation(HttpServletRequest request, HttpServletResponse response, 
                                  HttpSession session) throws IOException {
        
        User user = (User) session.getAttribute("user");
        if (user == null || !"admin".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
            return;
        }
        
        try {
            int reservationId = Integer.parseInt(request.getParameter("id"));
            
            if (reservationDAO.deleteReservation(reservationId)) {
                response.sendRedirect(request.getContextPath() + "/admin/reservations.jsp?success=Réservation supprimée avec succès");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/reservations.jsp?error=Erreur lors de la suppression");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/reservations.jsp?error=Erreur: " + e.getMessage());
        }
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        
        if ("new".equals(action)) {
            request.getRequestDispatcher("/user/new-reservation.jsp").forward(request, response);
        } else if ("mes".equals(action)) {
            response.sendRedirect(request.getContextPath() + "/user/mes-reservations.jsp");
        } else if ("details".equals(action)) {
            showReservationDetails(request, response, session);
        } else if ("edit".equals(action)) {
            showEditReservation(request, response, session);
        } else {
            User user = (User) session.getAttribute("user");
            if ("admin".equals(user.getRole())) {
                response.sendRedirect(request.getContextPath() + "/admin/reservations.jsp");
            } else {
                response.sendRedirect(request.getContextPath() + "/user/mes-reservations.jsp");
            }
        }
    }
    
    private void showReservationDetails(HttpServletRequest request, HttpServletResponse response, 
                                       HttpSession session) throws ServletException, IOException {
        
        try {
            int reservationId = Integer.parseInt(request.getParameter("id"));
            Reservation reservation = reservationDAO.getReservationById(reservationId);
            
            if (reservation != null) {
                User user = (User) session.getAttribute("user");
                
                // Vérifier les permissions
                if ("admin".equals(user.getRole()) || reservation.getUserId() == user.getId()) {
                    request.setAttribute("reservation", reservation);
                    request.getRequestDispatcher("/user/reservation-details.jsp").forward(request, response);
                } else {
                    response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/user/mes-reservations.jsp?error=Réservation non trouvée");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/user/mes-reservations.jsp?error=Erreur: " + e.getMessage());
        }
    }
    
    private void showEditReservation(HttpServletRequest request, HttpServletResponse response, 
                                    HttpSession session) throws ServletException, IOException {
        
        try {
            int reservationId = Integer.parseInt(request.getParameter("id"));
            Reservation reservation = reservationDAO.getReservationById(reservationId);
            
            if (reservation != null) {
                User user = (User) session.getAttribute("user");
                
                // Vérifier que l'utilisateur est propriétaire de la réservation
                if (reservation.getUserId() == user.getId() && "en attente".equals(reservation.getStatut())) {
                    request.setAttribute("reservation", reservation);
                    request.getRequestDispatcher("/user/edit-reservation.jsp").forward(request, response);
                } else {
                    response.sendRedirect(request.getContextPath() + "/user/mes-reservations.jsp?error=Modification non autorisée");
                }
            } else {
                response.sendRedirect(request.getContextPath() + "/user/mes-reservations.jsp?error=Réservation non trouvée");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/user/mes-reservations.jsp?error=Erreur: " + e.getMessage());
        }
    }
}