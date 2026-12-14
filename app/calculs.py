TAUX_TVA = 0.18  # ERREUR VOLONTAIRE : le bon taux est 0.19

def calculer_tva(montant_ht: float, taux: float = TAUX_TVA) -> float:
    if montant_ht < 0:
        raise ValueError("Le montant HT ne peut pas être négatif")
    return round(montant_ht * taux, 2)

def prix_ttc(montant_ht: float, taux: float = TAUX_TVA) -> float:
    return round(montant_ht + calculer_tva(montant_ht, taux), 2)

def appliquer_remise(prix: float, pourcentage: float) -> float:
    if not 0 <= pourcentage <= 100:
        raise ValueError("La remise doit être comprise entre 0 et 100 %")
    return round(prix * (1 - pourcentage / 100), 2)