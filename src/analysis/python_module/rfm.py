import os
import pandas as pd
import matplotlib.pyplot as plt
from sqlalchemy import text
from python_module.db import engine

# Dossier de sortie (même logique que pour les visualisations)
os.makedirs("visualizations", exist_ok=True)


def rfm_analyse(top_vip_pct=0.2, seuil_perdu_jours=365):
    """
    RFM = Recency (jours depuis dernière commande), Frequency (nb commandes), Monetary (CA total).
    Segments :
      - VIP : gros clients (RFM élevé, top %)
      - Réguliers : clients actifs mais pas dans le top
      - À risque : pas commandé depuis longtemps (recency élevée) mais pas forcément 'perdu'
      - Perdus : très ancien (recency >= seuil_perdu_jours) + faible activité/CA
    """

    query = """
        SELECT
            c.customerNumber,
            c.customerName,
            MAX(o.orderDate) AS last_order_date,
            COUNT(DISTINCT o.orderNumber) AS frequency,
            SUM(od.quantityOrdered * od.priceEach) AS monetary
        FROM customers c
        JOIN orders o ON c.customerNumber = o.customerNumber
        JOIN orderdetails od ON o.orderNumber = od.orderNumber
        WHERE o.status = 'Shipped'
        GROUP BY c.customerNumber, c.customerName;
    """

    df = pd.read_sql(text(query), engine)

    if df.empty:
        print("RFM: aucune donnée.")
        return None

    # Recency en jours (par rapport à la dernière date dispo dans la base)
    df["last_order_date"] = pd.to_datetime(df["last_order_date"])
    ref_date = df["last_order_date"].max()
    df["recency"] = (ref_date - df["last_order_date"]).dt.days

    # Scores en quartiles (1..4)
    # Recency: plus faible = mieux => on inverse
    df["R_score"] = pd.qcut(df["recency"], 4, labels=[4, 3, 2, 1]).astype(int)
    df["F_score"] = pd.qcut(df["frequency"].rank(method="first"), 4, labels=[1, 2, 3, 4]).astype(int)
    df["M_score"] = pd.qcut(df["monetary"].rank(method="first"), 4, labels=[1, 2, 3, 4]).astype(int)

    df["RFM_score"] = df["R_score"] + df["F_score"] + df["M_score"]

    # Seuil VIP = top X% par RFM_score
    seuil_vip = df["RFM_score"].quantile(1 - top_vip_pct)

    # Segmentation (simple + compréhensible)
    def segment(row):
        if row["RFM_score"] >= seuil_vip and row["R_score"] >= 3:
            return "VIP"
        if row["recency"] >= seuil_perdu_jours and row["F_score"] <= 2 and row["M_score"] <= 2:
            return "Perdus"
        if row["R_score"] <= 2:
            return "À risque"
        return "Réguliers"

    df["segment"] = df.apply(segment, axis=1)

    # Sauvegarde CSV (utile pour le rapport)
    df.sort_values(["segment", "RFM_score"], ascending=[True, False]).to_csv(
        "visualizations/rfm_clients.csv", index=False
    )

    # Graphique : nb de clients par segment
    counts = df["segment"].value_counts()

    plt.figure(figsize=(8, 5))
    plt.bar(counts.index, counts.values)
    plt.title("RFM - Nombre de clients par segment")
    plt.xlabel("Segment")
    plt.ylabel("Nombre de clients")
    plt.tight_layout()
    plt.savefig("visualizations/rfm_segments.png")
    plt.close()

    print("RFM OK -> visualizations/rfm_clients.csv + visualizations/rfm_segments.png")
    print("Répartition:", counts.to_dict())

    return df


if __name__ == "__main__":
    rfm_analyse()
