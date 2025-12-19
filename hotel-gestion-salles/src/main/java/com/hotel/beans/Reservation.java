package com.hotel.beans;

import java.time.LocalDateTime;

public class Reservation {
    private int id;
    private int userId;
    private int salleId;
    private String nom ;
    private LocalDateTime dateDebut;
    private LocalDateTime dateFin;
    private String statut;
    private String motif;
    private LocalDateTime createdAt;
    
                   
    
    public Reservation() {}
    
        // ...
       public void setStatut(String statut) {
            // Convertir 'en attente' en 'en_attente'
            if ("en attente".equals(statut)) {
                this.statut = "en_attente";
            } else {
                this.statut = statut;
            }
        }
        
        public String getStatut() {
            // Convertir 'en_attente' en 'en attente' pour l'affichage
            if ("en_attente".equals(statut)) {
                return "en attente";
            }
            return statut;
        }
        public void setNom(String nom) {
            // Convertir 'en attente' en 'en_attente'
            if ("en attente".equals(statut)) {
                this.statut = "en_attente";
            } else {
                this.nom = nom;
            }
        }
        
        public String getNom() {
            
            return nom;
        }
    
    // Getters et Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getSalleName() {return nom ; }
    
    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }
    
    public int getSalleId() { return salleId; }
    public void setSalleId(int salleId) { this.salleId = salleId; }
    
    public LocalDateTime getDateDebut() { return dateDebut; }
    public void setDateDebut(LocalDateTime dateDebut) { this.dateDebut = dateDebut; }
    
    public LocalDateTime getDateFin() { return dateFin; }
    public void setDateFin(LocalDateTime dateFin) { this.dateFin = dateFin; }
    
    //public String getStatut() { return statut; }
    //public void setStatut(String statut) { this.statut = statut; }
    
    public String getMotif() { return motif; }
    public void setMotif(String motif) { this.motif = motif; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
 
}