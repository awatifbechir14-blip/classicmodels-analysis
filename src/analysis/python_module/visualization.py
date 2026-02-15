##### PARTIE 3-VISUALISATIONS PYTHON####
# objectif: récupérer les données de MYSQL et faire des graphiques 
# graphique evolution vente par mois (1)
import pandas as pd
import matplotlib.pyplot as plt
import os
# créer un dosssier pour stocker les graphiques
os.makedirs("visualizations", exist_ok=True)
from sqlalchemy import text
from python_module.db import engine #engine = connexion SQLAlchemy vers la base classicmodels


# évolution des ventes par mois (1)
def ventes_par_mois():
    # requête SQL : ventes totales par mois 
    query = """
        SELECT 
            DATE_FORMAT(orderDate, '%Y-%m') AS mois,
            SUM(quantityOrdered * priceEach) AS total_ventes
        FROM orders
        JOIN orderdetails USING(orderNumber)
        WHERE status = 'Shipped'
        GROUP BY mois
        ORDER BY mois;
    """
# on récupère le résultat SQL directement dans un dataframe pandas
    df = pd.read_sql(text(query), engine)
# graphique :mois en x et total ventes en y 
    plt.figure(figsize=(10,5))
    plt.plot(df["mois"], df["total_ventes"])
    plt.xticks(rotation=45) # (tourner les mois pour les lire)
    plt.title("Évolution des ventes par mois")
    plt.xlabel("Mois")
    plt.ylabel("Total des ventes")
    plt.tight_layout() #ajuster les marges
    plt.savefig("visualizations/ventes_par_mois.png") # export du graph en PNG
    plt.close() # fermer le graph pour éviter les confusions 


# graphique evolution vente par trimestre (1)
def ventes_par_trimestre():
    # idem que pour les mois mais on regroupe par trimestre
    query = """
        SELECT 
            CONCAT(YEAR(orderDate), '-T', QUARTER(orderDate)) AS trimestre,
            SUM(quantityOrdered * priceEach) AS total_ventes
        FROM orders
        JOIN orderdetails USING(orderNumber)
        WHERE status = 'Shipped'
        GROUP BY trimestre
        ORDER BY trimestre;
    """

    df = pd.read_sql(text(query), engine)

    plt.figure(figsize=(10,5))
    plt.plot(df["trimestre"], df["total_ventes"])
    plt.xticks(rotation=45)
    plt.title("Évolution des ventes par trimestre")
    plt.xlabel("Trimestre")
    plt.ylabel("Total des ventes")
    plt.tight_layout()
    plt.savefig("visualizations/ventes_par_trimestre.png")
    plt.close()



# repartition des clients et vente pays (2)
def ventes_par_pays():
    #requête: total des ventes par pays 
    query = """
        SELECT c.country,
               SUM(od.quantityOrdered * od.priceEach) AS total_ventes
        FROM customers c
        JOIN orders o ON c.customerNumber = o.customerNumber
        JOIN orderdetails od ON o.orderNumber = od.orderNumber
        WHERE o.status = 'Shipped'
        GROUP BY c.country
        ORDER BY total_ventes DESC;
    """

    df = pd.read_sql(text(query), engine)

    plt.figure(figsize=(12,6))
    plt.bar(df["country"], df["total_ventes"]) #bart pour les pays 
    plt.xticks(rotation=75) # tourner les noms des pays pour lire
    plt.title("Répartition des ventes par pays")
    plt.xlabel("Pays")
    plt.ylabel("Total des ventes")
    plt.tight_layout()
    print(df.head())
    print(df.shape)
    plt.savefig("visualizations/ventes_par_pays.png")
    plt.close()



# Graphiques ventes par gamme de produits et comparaison entre gammes (3)
def ventes_par_gamme():
    # requête: total des ventes par gamme de produits
    query = """
        SELECT 
            p.productLine AS gamme,
            SUM(od.quantityOrdered * od.priceEach) AS total_ventes
        FROM orders o
        JOIN orderdetails od ON o.orderNumber = od.orderNumber
        JOIN products p ON od.productCode = p.productCode
        WHERE o.status = 'Shipped'
        GROUP BY p.productLine
        ORDER BY total_ventes DESC;
    """

    df = pd.read_sql(text(query), engine)

    print("GAMME DF:")
    print(df.head())
    print(df.shape)

    plt.figure(figsize=(12, 6))
    plt.bar(df["gamme"], df["total_ventes"])
    plt.xticks(rotation=60, ha="right") # tourner les noms
    plt.title("Ventes par gamme de produits")
    plt.xlabel("Gamme")
    plt.ylabel("Total des ventes")
    plt.tight_layout()
    plt.savefig("visualizations/ventes_par_gamme.png")
    plt.close()



# graphique top 10 produits les plus vendus (4)

def top_10_produits():
    query = """
    #  requête: somme des quantités vendues par produit
        SELECT 
            p.productName AS produit,
            SUM(od.quantityOrdered) AS quantite_vendue
        FROM orders o
        JOIN orderdetails od ON o.orderNumber = od.orderNumber
        JOIN products p ON od.productCode = p.productCode
        WHERE o.status = 'Shipped'
        GROUP BY p.productName
        ORDER BY quantite_vendue DESC
        LIMIT 10;
    """

    df = pd.read_sql(text(query), engine)

    # Sécurité : si jamais df est vide (normalement non), on évite de planter
    if df.empty:
        print("Aucune donnée trouvée pour les top produits.")
        return

    plt.figure(figsize=(12, 6))
    plt.barh(df["produit"], df["quantite_vendue"])
    plt.gca().invert_yaxis()  # pour avoir le #1 en haut
    plt.title("Top 10 produits les plus vendus (quantité)")
    plt.xlabel("Quantité vendue")
    plt.ylabel("Produit")
    plt.tight_layout()
    plt.savefig("visualizations/top_10_produits.png")
    plt.close()

#etat des stocks (5)
def analyse_stocks(seuil_faible=200):
    # requête: produits avec leur stoc
    query = """
        SELECT
            productName AS produit,
            quantityInStock AS stock,
            buyPrice AS prix_achat,
            MSRP AS prix_public
        FROM products
        ORDER BY stock ASC;
    """

    df = pd.read_sql(text(query), engine)

    # Produits en rupture (stock = 0) 
    df_rupture = df[df["stock"] == 0].copy()
    # Stock faible
    df_faible = df[(df["stock"] > 0) & (df["stock"] <= seuil_faible)].copy()

    print(f"Produits en rupture : {len(df_rupture)}")
    print(f"Produits stock faible (<= {seuil_faible}) : {len(df_faible)}")

    #  stocks les plus faibles 20 produits
    df_top = df.head(20)

    plt.figure(figsize=(12, 6))
    plt.barh(df_top["produit"], df_top["stock"])
    plt.gca().invert_yaxis()
    plt.title(f"Top 20 produits avec le stock le plus faible (seuil faible = {seuil_faible})")
    plt.xlabel("Quantité en stock")
    plt.ylabel("Produit")
    plt.tight_layout()
    plt.savefig("visualizations/stocks_faibles_top20.png")
    plt.close()

    # Export CSV 
    df_faible.to_csv("visualizations/produits_stock_faible.csv", index=False)
    df_rupture.to_csv("visualizations/produits_en_rupture.csv", index=False)


# répartition du CA par client (6)

def repartition_ca_clients():
    # CA par client
    query = """
        SELECT 
            c.customerName AS client,
            SUM(od.quantityOrdered * od.priceEach) AS chiffre_affaires
        FROM customers c
        JOIN orders o ON c.customerNumber = o.customerNumber
        JOIN orderdetails od ON o.orderNumber = od.orderNumber
        WHERE o.status = 'Shipped'
        GROUP BY c.customerName
        ORDER BY chiffre_affaires DESC;
    """

    df = pd.read_sql(text(query), engine)

    if df.empty:
        print("Aucune donnée client.")
        return

    # Top 10
    top10 = df.head(10)
    autres_ca = df["chiffre_affaires"][10:].sum()

    labels = list(top10["client"]) + ["Autres"]
    valeurs = list(top10["chiffre_affaires"]) + [autres_ca]

    plt.figure(figsize=(10, 8))
    plt.pie(valeurs, labels=labels, autopct="%1.1f%%") # autopct = affiche les %
    plt.title("Répartition du chiffre d'affaires - Top 10 clients vs Autres")
    plt.tight_layout()
    plt.savefig("visualizations/repartition_ca_clients.png")
    plt.show() # afficher le graph à l'écran 

# Exécution séquentielle de toutes les fonctions de visualisation
# Chaque print indique quelle visualisation est en cours
if __name__ == "__main__":
    print("OK: fichier chargé")

    print("RUN: mois")
    ventes_par_mois()

    print("RUN: trimestre")
    ventes_par_trimestre()

    print("RUN: pays")
    ventes_par_pays()

    print("RUN: gamme")
    ventes_par_gamme()

    print("RUN: top 10 produits")
    top_10_produits()

    print("RUN: stocks")
    analyse_stocks()

    print("RUN: CA clients")
    repartition_ca_clients()

    print("FIN")
