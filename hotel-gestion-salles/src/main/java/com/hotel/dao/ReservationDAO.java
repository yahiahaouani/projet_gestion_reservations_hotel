package com.hotel.dao;

import com.hotel.beans.Reservation;
import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class ReservationDAO {
	// 8. CONFIRMER une réservation
	public boolean confirmReservation1(int reservationId) {
	    String sql = "UPDATE reservations SET statut = 'confirmée' WHERE id = ?";

	    try (Connection conn = DatabaseConnection.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {

	        ps.setInt(1, reservationId);
	        return ps.executeUpdate() > 0;
	    } catch (SQLException e) {
	        e.printStackTrace();
	        return false;
	    }
	}
	// 7. ANNULER une réservation (admin)
	public boolean adminCancelReservation(int reservationId) {
	    String sql = "UPDATE reservations SET statut = 'annulée' WHERE id = ?";

	    try (Connection conn = DatabaseConnection.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {

	        ps.setInt(1, reservationId);
	        return ps.executeUpdate() > 0;
	    } catch (SQLException e) {
	        e.printStackTrace();
	        return false;
	    }
	}
	// 10. VÉRIFIER les conflits de réservation pour un utilisateur
	public boolean hasUserConflict(int userId, LocalDateTime start, LocalDateTime end) {
	    String sql = "SELECT COUNT(*) FROM reservations "
	               + "WHERE user_id = ? AND statut IN ('confirmée', 'en_attente') "  // ← Changé ici
	               + "AND ((date_debut BETWEEN ? AND ?) "
	               + "OR (date_fin BETWEEN ? AND ?) "
	               + "OR (? BETWEEN date_debut AND date_fin) "
	               + "OR (? BETWEEN date_debut AND date_fin))";
	    
	    try (Connection conn = DatabaseConnection.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {
	        
	        System.out.println("DEBUG hasUserConflict: user=" + userId + 
	                         ", start=" + start + ", end=" + end);
	        
	        ps.setInt(1, userId);
	        ps.setTimestamp(2, Timestamp.valueOf(start));
	        ps.setTimestamp(3, Timestamp.valueOf(end));
	        ps.setTimestamp(4, Timestamp.valueOf(start));
	        ps.setTimestamp(5, Timestamp.valueOf(end));
	        ps.setTimestamp(6, Timestamp.valueOf(start));
	        ps.setTimestamp(7, Timestamp.valueOf(end));
	        
	        ResultSet rs = ps.executeQuery();
	        if (rs.next()) {
	            int count = rs.getInt(1);
	            System.out.println("DEBUG hasUserConflict: count=" + count);
	            return count > 0;
	        }
	    } catch (SQLException e) {
	        System.err.println("ERREUR hasUserConflict: " + e.getMessage());
	        e.printStackTrace();
	    }
	    return false;
	}
	// 11. VÉRIFIER la disponibilité d'une salle
	public boolean isSalleAvailable(int salleId, LocalDateTime start, LocalDateTime end) {
	    String sql = "SELECT COUNT(*) FROM reservations "
	               + "WHERE salle_id = ? AND statut IN ('confirmée', 'en_attente') "  // ← Changé ici
	               + "AND NOT (date_fin <= ? OR date_debut >= ?)";  // Logique plus simple
	    
	    try (Connection conn = DatabaseConnection.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {
	        
	        System.out.println("DEBUG isSalleAvailable: salle=" + salleId + 
	                         ", start=" + start + ", end=" + end);
	        
	        ps.setInt(1, salleId);
	        ps.setTimestamp(2, Timestamp.valueOf(start));
	        ps.setTimestamp(3, Timestamp.valueOf(end));
	        
	        ResultSet rs = ps.executeQuery();
	        if (rs.next()) {
	            int count = rs.getInt(1);
	            System.out.println("DEBUG isSalleAvailable: count=" + count);
	            return count == 0;  // Disponible si count = 0
	        }
	    } catch (SQLException e) {
	        System.err.println("ERREUR isSalleAvailable: " + e.getMessage());
	        e.printStackTrace();
	    }
	    return false;  // En cas d'erreur, considérer comme non disponible
	}
	// 11. VÉRIFIER la disponibilité d'une salle en excluant une réservation (pour modifications)
	public boolean isSalleAvailable(int salleId, LocalDateTime start, LocalDateTime end, int excludeReservationId) {
	    String sql = "SELECT COUNT(*) FROM reservations "
	               + "WHERE salle_id = ? "
	               + "AND id != ? "  // ← Exclure la réservation actuelle
	               + "AND statut IN ('confirmée', 'en_attente') "  // Vérifier les deux statuts
	               + "AND NOT (date_fin <= ? OR date_debut >= ?)";  // Logique de chevauchement
	    
	    System.out.println("DEBUG isSalleAvailable (avec exclusion):");
	    System.out.println("  salleId: " + salleId);
	    System.out.println("  start: " + start);
	    System.out.println("  end: " + end);
	    System.out.println("  excludeReservationId: " + excludeReservationId);
	    
	    try (Connection conn = DatabaseConnection.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {
	        
	        ps.setInt(1, salleId);
	        ps.setInt(2, excludeReservationId);
	        ps.setTimestamp(3, Timestamp.valueOf(start));
	        ps.setTimestamp(4, Timestamp.valueOf(end));
	        
	        ResultSet rs = ps.executeQuery();
	        if (rs.next()) {
	            int count = rs.getInt(1);
	            System.out.println("  Nombre de conflits trouvés: " + count);
	            return count == 0;  // Disponible si aucun conflit
	        }
	    } catch (SQLException e) {
	        System.err.println("ERREUR SQL dans isSalleAvailable: " + e.getMessage());
	        System.err.println("SQL State: " + e.getSQLState());
	        e.printStackTrace();
	    }
	    return false;
	}
	// 5. METTRE À JOUR une réservation
	public boolean updateReservation(Reservation reservation) {
	    String sql = "UPDATE reservations SET "
	               + "salle_id = ?, "
	               + "date_debut = ?, "
	               + "date_fin = ?, "
	               + "motif = ?, "
	               + "statut = ? "
	               + "WHERE id = ?";
	    
	    System.out.println("=== DÉBUT UPDATE RÉSERVATION ===");
	    System.out.println("ID réservation: " + reservation.getId());
	    System.out.println("User ID: " + reservation.getUserId());
	    System.out.println("Salle ID: " + reservation.getSalleId());
	    System.out.println("Date début: " + reservation.getDateDebut());
	    System.out.println("Date fin: " + reservation.getDateFin());
	    System.out.println("Motif: " + reservation.getMotif());
	    System.out.println("Statut: " + reservation.getStatut());
	    
	    try (Connection conn = DatabaseConnection.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {
	        
	        // Paramètres
	        ps.setInt(1, reservation.getSalleId());
	        ps.setTimestamp(2, Timestamp.valueOf(reservation.getDateDebut()));
	        ps.setTimestamp(3, Timestamp.valueOf(reservation.getDateFin()));
	        ps.setString(4, reservation.getMotif());
	        
	        // CORRECTION CRITIQUE: Convertir le statut pour correspondre à l'ENUM SQL
	        String statut = reservation.getStatut();
	        if (statut != null) {
	            if (statut.equals("en attente")) {
	                statut = "en_attente";
	            } else if (statut.equals("confirmée")) {
	                statut = "confirmée";
	            } else if (statut.equals("annulée")) {
	                statut = "annulée";
	            }
	        } else {
	            statut = "en_attente"; // Valeur par défaut
	        }
	        
	        ps.setString(5, statut);
	        ps.setInt(6, reservation.getId());
	        
	        // Afficher la requête SQL pour débogage
	        System.out.println("SQL préparée: " + ps.toString());
	        
	        // Exécuter la mise à jour
	        int rowsUpdated = ps.executeUpdate();
	        System.out.println("Nombre de lignes mises à jour: " + rowsUpdated);
	        
	        if (rowsUpdated > 0) {
	            System.out.println("✅ SUCCÈS: Réservation mise à jour avec succès");
	            System.out.println("=== FIN UPDATE RÉSERVATION ===");
	            return true;
	        } else {
	            System.out.println("❌ ÉCHEC: Aucune ligne mise à jour - Réservation peut-être non trouvée");
	            System.out.println("=== FIN UPDATE RÉSERVATION ===");
	            return false;
	        }
	        
	    } catch (SQLException e) {
	        System.err.println("❌ ERREUR SQL lors de la mise à jour de la réservation:");
	        System.err.println("   Message: " + e.getMessage());
	        System.err.println("   Code erreur: " + e.getErrorCode());
	        System.err.println("   État SQL: " + e.getSQLState());
	        
	        // Détection des erreurs courantes
	        if (e.getErrorCode() == 1062) { // MySQL duplicate entry
	            System.err.println("   RAISON: Violation de contrainte UNIQUE - Cette salle est déjà réservée à cette date/heure");
	        } else if (e.getErrorCode() == 1452) { // Foreign key constraint
	            System.err.println("   RAISON: Violation de contrainte FOREIGN KEY - La salle ou l'utilisateur n'existe pas");
	        } else if (e.getErrorCode() == 1406) { // Data too long
	            System.err.println("   RAISON: Données trop longues pour un champ");
	        }
	        
	        e.printStackTrace();
	        System.out.println("=== FIN UPDATE RÉSERVATION (avec erreur) ===");
	        return false;
	    }
	}
	public boolean confirmReservation(int reservationId) {
	    return updateReservationStatus(reservationId, "confirmée");
	}

	// 3. RÉCUPÉRER les réservations d'un utilisateur spécifique
	public List<Reservation> getUserReservations(int userId) {
	    List<Reservation> reservations = new ArrayList<>();
	    
	    String sql = "SELECT r.*, "
	               + "u.nom as user_name, "
	               + "u.email as user_email, "
	               + "s.nom as salle_name, "
	               + "s.prix_heure as salle_prix, "
	               + "s.capacite as salle_capacite, "
	               + "s.type as salle_type, "
	               + "s.image_url as salle_image "
	               + "FROM reservations r "
	               + "LEFT JOIN users u ON r.user_id = u.id "
	               + "LEFT JOIN salles s ON r.salle_id = s.id "
	               + "WHERE r.user_id = ? "
	               + "ORDER BY r.date_debut DESC";
	    
	    System.out.println("=== DÉBUT getUserReservations ===");
	    System.out.println("User ID: " + userId);
	    System.out.println("SQL: " + sql);
	    
	    try (Connection conn = DatabaseConnection.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {
	        
	        ps.setInt(1, userId);
	        System.out.println("Paramètre user_id: " + userId);
	        
	        ResultSet rs = ps.executeQuery();
	        System.out.println("Exécution de la requête...");
	        
	        int count = 0;
	        while (rs.next()) {
	            count++;
	            Reservation reservation = extractReservationFromResultSet(rs);
	            reservations.add(reservation);
	            
	            // Log pour débogage
	            System.out.println("Réservation " + count + " trouvée:");
	            System.out.println("  ID: " + reservation.getId());
	            System.out.println("  Salle: " + reservation.getNom());
	            System.out.println("  Début: " + reservation.getDateDebut());
	            System.out.println("  Fin: " + reservation.getDateFin());
	            System.out.println("  Statut: " + reservation.getStatut());
	            System.out.println("  Motif: " + (reservation.getMotif() != null ? 
	                (reservation.getMotif().length() > 50 ? 
	                    reservation.getMotif().substring(0, 50) + "..." : 
	                    reservation.getMotif()) : "null"));
	        }
	        
	        System.out.println("Total réservations trouvées: " + count);
	        
	    } catch (SQLException e) {
	        System.err.println("❌ ERREUR dans getUserReservations:");
	        System.err.println("   Message: " + e.getMessage());
	        System.err.println("   Code: " + e.getErrorCode());
	        System.err.println("   État: " + e.getSQLState());
	        e.printStackTrace();
	    } finally {
	        System.out.println("=== FIN getUserReservations ===");
	    }
	    
	    return reservations;
	}
	// RÉCUPÉRER les réservations par statut
	public List<Reservation> getReservationsByStatus(String statut) {
	    List<Reservation> reservations = new ArrayList<>();
	    
	    // Convertir le statut pour correspondre à l'ENUM de la base de données
	    String statutDB = statut;
	    if ("en attente".equalsIgnoreCase(statut)) {
	        statutDB = "en_attente";
	    }
	    
	    String sql = "SELECT r.*, "
	               + "u.nom as user_nom, "
	               + "u.email as user_email, "
	               + "s.nom as salle_name, "
	               + "s.prix_heure as salle_prix, "
	               + "s.capacite as salle_capacite, "
	               + "s.type as salle_type "
	               + "FROM reservations r "
	               + "LEFT JOIN users u ON r.user_id = u.id "
	               + "LEFT JOIN salles s ON r.salle_id = s.id "
	               + "WHERE r.statut = ? "
	               + "ORDER BY r.date_debut DESC";
	    
	    System.out.println("DEBUG getReservationsByStatus: statut=" + statut + ", statutDB=" + statutDB);
	    System.out.println("SQL: " + sql);
	    
	    try (Connection conn = DatabaseConnection.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {
	        
	        ps.setString(1, statutDB);
	        
	        ResultSet rs = ps.executeQuery();
	        int count = 0;
	        
	        while (rs.next()) {
	            count++;
	            reservations.add(extractReservationFromResultSet(rs));
	        }
	        
	        System.out.println("DEBUG: " + count + " réservation(s) trouvée(s) avec statut: " + statut);
	        
	    } catch (SQLException e) {
	        System.err.println("ERREUR dans getReservationsByStatus: " + e.getMessage());
	        System.err.println("Code erreur: " + e.getErrorCode());
	        System.err.println("État SQL: " + e.getSQLState());
	        e.printStackTrace();
	    }
	    
	    return reservations;
	}
	

	// ✅ METTRE À JOUR LE STATUT D’UNE RÉSERVATION
	public boolean updateReservationStatus(int reservationId, String statut) {

	    // Sécurité : forcer les valeurs autorisées
	    if ("en attente".equals(statut)) statut = "en_attente";

	    String sql = "UPDATE reservations SET statut = ? WHERE id = ?";

	    try (Connection conn = DatabaseConnection.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {

	        ps.setString(1, statut);
	        ps.setInt(2, reservationId);

	        return ps.executeUpdate() > 0;

	    } catch (SQLException e) {
	        System.err.println("❌ ERREUR updateReservationStatus: " + e.getMessage());
	        e.printStackTrace();
	        return false;
	    }
	}


	// RÉCUPÉRER une réservation par son ID
	public Reservation getReservationById(int id) {
	    String sql = "SELECT r.*, u.nom as user_name, u.email as user_email, "
	               + "s.nom as salle_name, s.prix_heure as salle_prix "
	               + "FROM reservations r "
	               + "LEFT JOIN users u ON r.user_id = u.id "
	               + "LEFT JOIN salles s ON r.salle_id = s.id "
	               + "WHERE r.id = ?";

	    try (Connection conn = DatabaseConnection.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {

	        ps.setInt(1, id);
	        ResultSet rs = ps.executeQuery();

	        if (rs.next()) {
	            return extractReservationFromResultSet(rs);
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	    }
	    return null;
	}

	// SUPPRIMER une réservation
	public boolean deleteReservation(int reservationId) {
	    String sql = "DELETE FROM reservations WHERE id = ?";

	    try (Connection conn = DatabaseConnection.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {

	        ps.setInt(1, reservationId);
	        return ps.executeUpdate() > 0;
	    } catch (SQLException e) {
	        e.printStackTrace();
	        return false;
	    }
	}

	public boolean createReservation(Reservation reservation) {
	    String sql = "INSERT INTO reservations (user_id, salle_id, date_debut, date_fin, motif, statut) "
	               + "VALUES (?, ?, ?, ?, ?, ?)";
	    
	    try (Connection conn = DatabaseConnection.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {
	        
	        ps.setInt(1, reservation.getUserId());
	        ps.setInt(2, reservation.getSalleId());
	        ps.setTimestamp(3, Timestamp.valueOf(reservation.getDateDebut()));
	        ps.setTimestamp(4, Timestamp.valueOf(reservation.getDateFin()));
	        ps.setString(5, reservation.getMotif());
	        
	        // CORRECTION ICI : Utiliser 'en_attente' au lieu de 'en attente'
	        ps.setString(6, "en_attente"); // ← Statut par défaut correspondant à votre ENUM
	        
	        int rows = ps.executeUpdate();
	        System.out.println("DEBUG: Rows inserted: " + rows);
	        
	        // Ajoutez ceci pour voir l'erreur SQL
	        return rows > 0;
	        
	    } catch (SQLException e) {
	        System.err.println("ERREUR SQL: " + e.getMessage());
	        System.err.println("Code erreur: " + e.getErrorCode());
	        System.err.println("État SQL: " + e.getSQLState());
	        e.printStackTrace();
	        return false;
	    }
	}

    // 2. RÉCUPÉRER toutes les réservations (pour admin)
    public List<Reservation> getAllReservations() {
        List<Reservation> reservations = new ArrayList<>();
        String sql = "SELECT r.id, r.user_id, r.salle_id, r.date_debut, r.date_fin, r.motif, r.statut, r.created_at "
                   + "FROM reservations r "
                   + "ORDER BY r.date_debut DESC";

        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            while (rs.next()) {
                reservations.add(extractReservationFromResultSet(rs));
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return reservations;
    }

    // Méthode d’extraction inchangée
    private Reservation extractReservationFromResultSet(ResultSet rs) throws SQLException {
        Reservation reservation = new Reservation();

        reservation.setId(rs.getInt("id"));
        reservation.setUserId(rs.getInt("user_id"));
        reservation.setSalleId(rs.getInt("salle_id"));

        Timestamp debutTimestamp = rs.getTimestamp("date_debut");
        Timestamp finTimestamp = rs.getTimestamp("date_fin");
        Timestamp createdAtTimestamp = rs.getTimestamp("created_at");

        if (debutTimestamp != null) reservation.setDateDebut(debutTimestamp.toLocalDateTime());
        if (finTimestamp != null) reservation.setDateFin(finTimestamp.toLocalDateTime());
        if (createdAtTimestamp != null) reservation.setCreatedAt(createdAtTimestamp.toLocalDateTime());

        reservation.setMotif(rs.getString("motif"));
        reservation.setStatut(rs.getString("statut"));

        return reservation;
    }
}
