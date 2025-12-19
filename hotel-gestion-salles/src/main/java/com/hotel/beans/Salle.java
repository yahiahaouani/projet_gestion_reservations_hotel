package com.hotel.beans;

public class Salle {
    private int id;
    private String nom;
    private String type;           // AJOUTEZ CE CHAMP
    private int capacite;
    private String equipements;
    private String description;
    private double prixHeure;
    private String statut;         // AJOUTEZ CE CHAMP
    private String imageUrl;
    private boolean disponible;
    
    // Constructeurs
    public Salle() {}
    
    public Salle(String nom, int capacite, String equipements, String description, double prixHeure) {
        this.nom = nom;
        this.capacite = capacite;
        this.equipements = equipements;
        this.description = description;
        this.prixHeure = prixHeure;
        this.type = "conference";     // Valeur par défaut
        this.statut = "disponible";   // Valeur par défaut
        this.disponible = true;       // Valeur par défaut
    }
    
    // Getters et Setters pour tous les champs
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    
    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }
    
    public String getType() { return type; }                     // AJOUTEZ
    public void setType(String type) { this.type = type; }       // AJOUTEZ
    
    public int getCapacite() { return capacite; }
    public void setCapacite(int capacite) { this.capacite = capacite; }
    
    public String getEquipements() { return equipements; }
    public void setEquipements(String equipements) { this.equipements = equipements; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public double getPrixHeure() { return prixHeure; }
    public void setPrixHeure(double prixHeure) { this.prixHeure = prixHeure; }
    
    public String getStatut() { return statut; }                 // AJOUTEZ
    public void setStatut(String statut) { this.statut = statut; } // AJOUTEZ
    
    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }
    
    public boolean isDisponible() { return disponible; }
    public void setDisponible(boolean disponible) { this.disponible = disponible; }
}