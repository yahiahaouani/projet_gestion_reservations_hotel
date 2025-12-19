package com.hotel.dao;

import com.hotel.beans.Salle;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class SalleDAO {
    
    // AJOUTER une salle (CORRIGÉ)
    public boolean addSalle(Salle salle) {
        String sql = "INSERT INTO salles (nom, type, capacite, equipements, description, prix_heure, statut, image_url, disponible) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, salle.getNom());
            ps.setString(2, salle.getType());
            ps.setInt(3, salle.getCapacite());
            ps.setString(4, salle.getEquipements());
            ps.setString(5, salle.getDescription());
            ps.setDouble(6, salle.getPrixHeure());
            ps.setString(7, salle.getStatut());
            ps.setString(8, salle.getImageUrl());
            ps.setBoolean(9, salle.isDisponible());
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // RÉCUPÉRER toutes les salles (CORRIGÉ)
    public List<Salle> getAllSalles() {
        List<Salle> salles = new ArrayList<>();
        String sql = "SELECT * FROM salles ORDER BY nom";
        
        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                salles.add(extractSalleFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return salles;
    }
    
    // RÉCUPÉRER une salle par ID (CORRIGÉ)
    public Salle getSalleById(int id) {
        String sql = "SELECT * FROM salles WHERE id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return extractSalleFromResultSet(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    // METTRE À JOUR une salle (CORRIGÉ)
    public boolean updateSalle(Salle salle) {
        String sql = "UPDATE salles SET nom = ?, type = ?, capacite = ?, equipements = ?, "
                   + "description = ?, prix_heure = ?, statut = ?, image_url = ?, disponible = ? WHERE id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, salle.getNom());
            ps.setString(2, salle.getType());
            ps.setInt(3, salle.getCapacite());
            ps.setString(4, salle.getEquipements());
            ps.setString(5, salle.getDescription());
            ps.setDouble(6, salle.getPrixHeure());
            ps.setString(7, salle.getStatut());
            ps.setString(8, salle.getImageUrl());
            ps.setBoolean(9, salle.isDisponible());
            ps.setInt(10, salle.getId());
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
 // Vérifier la disponibilité d'une salle
    public boolean isSalleAvailable(int salleId, Timestamp start, Timestamp end) {
        String sql = "SELECT COUNT(*) FROM reservations "
                   + "WHERE salle_id = ? AND statut = 'confirmée' "
                   + "AND ((date_debut BETWEEN ? AND ?) OR (date_fin BETWEEN ? AND ?) "
                   + "OR (? BETWEEN date_debut AND date_fin) OR (? BETWEEN date_debut AND date_fin))";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, salleId);
            ps.setTimestamp(2, start);
            ps.setTimestamp(3, end);
            ps.setTimestamp(4, start);
            ps.setTimestamp(5, end);
            ps.setTimestamp(6, start);
            ps.setTimestamp(7, end);
            
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) == 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
 // SUPPRIMER une salle
    public boolean deleteSalle(int id) {
        String sql = "DELETE FROM salles WHERE id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    // EXTRACTION depuis ResultSet (CORRIGÉ)
    private Salle extractSalleFromResultSet(ResultSet rs) throws SQLException {
        Salle salle = new Salle();
        salle.setId(rs.getInt("id"));
        salle.setNom(rs.getString("nom"));
        salle.setType(rs.getString("type"));
        salle.setCapacite(rs.getInt("capacite"));
        salle.setEquipements(rs.getString("equipements"));
        salle.setDescription(rs.getString("description"));
        salle.setPrixHeure(rs.getDouble("prix_heure"));
        salle.setStatut(rs.getString("statut"));
        salle.setImageUrl(rs.getString("image_url"));
        salle.setDisponible(rs.getBoolean("disponible"));
        return salle;
    }
    
    // Les autres méthodes restent inchangées...
}