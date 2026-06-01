import pandas as pd
import numpy as np

n_lignes = 100000

date = {
    "client_id": [f"CLT-{i:03d}" for i in range(n_lignes + 1)],
    "Catégorie_client": np.random.choice(["PME", "Grande entreprise", "Particulier"], size=n_lignes + 1, p=[0.5, 0.4, 0.1]),
    "Secteur_activite": np.random.choice(["Technologie", "Sante", "Finance", "Education", "BTP", "Commerce"], size=n_lignes + 1),
    "Capital_initial": np.random.randint(50, 500, n_lignes + 1) * 100000,
    
}
df = pd.DataFrame(date)

# 1. Calibration de l'encours (Toujours inférieur au capital initial)
df["Encours_actuel"] = df["Capital_initial"] * np.random.uniform(0.1, 0.9, n_lignes + 1)
df["Encours_actuel"] = df["Encours_actuel"].round(-3)  # Arrondir à la centaine la plus proche

# 2. Calibration de la provision (Toujours inférieur à l'encours actuel)
df["Provision_actuelle"] = df["Encours_actuel"] * np.random.uniform(0.05, 0.15, n_lignes + 1)
df["Provision_actuelle"] = df["Provision_actuelle"].round(-3)  #

# 3. Calibration des impayés
df["Jours_impayes"] = np.random.choice([0, np.random.randint(30, 60), np.random.randint(61, 90), np.random.randint(91, 365)], size=n_lignes + 1, p=[0.6, 0.2, 0.1, 0.1])

# 4. Calibration de la classe COBAC
def classe_cobac(jours):
    if jours== 0:
        return "COBAC 1: Saine"
    elif jours <= 60:
        return "COBAC 2: Sensible"
    elif jours <= 90:
        return "COBAC 3: Impayée"
    elif jours <= 180:
        return "COBAC 4: Douteuse"
    else:
        return "COBAC 5: Irrecouvrable"

df["Statut_COBAC"] = df["Jours_impayes"].apply(classe_cobac)

# Sauvegarde du DataFrame dans un fichier CSV
df.to_csv("dataset_clients.csv", index=False, sep=",")